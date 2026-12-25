-- ROTTK-2 · engine.lua — pure-Lua strategy engine (no pyro, no globals).
-- UI and tests drive it through the M.* API only. State is a plain table
-- (functions/marks excluded) so save_str/load_str round-trips.

local M = {}
local DEF = nil -- data tables, set by M.new / M.load_str

-- ---------------------------------------------------------------- rng -----
-- 31-bit LCG (LuaJIT/5.1 safe), deterministic from state.seed.
local function rng_next(s)
  local x = (s.rng_state * 1103515245 + 12345) % 2147483648
  s.rng_state = x
  return x
end
local function rnd(s) return rng_next(s) / 2147483648 end   -- [0,1)
local function ri(s, lo, hi) return lo + math.floor(rnd(s) * (hi - lo + 1)) end
local function pick(s, t) return t[ri(s, 1, #t)] end

-- ------------------------------------------------------------- loading ----
local function load_via(readfile, path)
  local src = assert(readfile(path), "cannot read " .. path)
  local chunk = assert(loadstring and loadstring(src) or load(src), "bad lua in " .. path)
  return chunk()
end

local function merge_officers(base, ext)
  local out = {}
  local seen = {}
  for _, o in ipairs(base) do
    assert(not seen[o.id], "duplicate officer id: " .. tostring(o.id))
    seen[o.id] = true
    out[#out + 1] = o
  end
  if ext then
    for _, o in ipairs(ext) do
      assert(not seen[o.id], "duplicate officer id in officers_ext: " .. tostring(o.id))
      seen[o.id] = true
      out[#out + 1] = o
    end
  end
  return out
end

-- readfile: function(path)->string. Returns {cities, scenarios, officers, events, traits, dialogues}.
function M.load_data(readfile, root)
  root = (root or ""):gsub("/$", "")
  local base_off = load_via(readfile, root .. "/data/officers.lua")
  local ok_ext, ext_off = pcall(load_via, readfile, root .. "/data/officers_ext.lua")
  local ok_tr, traits_mod = pcall(load_via, readfile, root .. "/data/traits.lua")
  local ok_dg, dlg_mod = pcall(load_via, readfile, root .. "/data/dialogues.lua")
  local ok_rl, rel_mod = pcall(load_via, readfile, root .. "/data/relations.lua")
  return {
    cities = load_via(readfile, root .. "/data/cities.lua"),
    scenario = load_via(readfile, root .. "/data/scenario189.lua"),
    officers = merge_officers(base_off, ok_ext and ext_off or nil),
    events = (function()
      local ok, t = pcall(load_via, readfile, root .. "/data/events.lua")
      return ok and t or {}
    end)(),
    traits = ok_tr and traits_mod or nil,
    dialogues = ok_dg and dlg_mod or nil,
    relations = ok_rl and rel_mod or nil,
  }
end

-- --------------------------------------------------------------- setup ----
local SEASONS = {"봄", "여름", "가을", "겨울"}
M.SEASONS = SEASONS

local function log(s, text, kind)
  table.insert(s.log, 1, { y = s.year, m = s.month, text = text, kind = kind or "info" })
  if #s.log > 400 then table.remove(s.log) end
end
M.log = log

local function officer_def(s, oid)
  for _, o in ipairs(s.def.officers) do if o.id == oid then return o end end
end

local function off(s, oid)
  for _, o in ipairs(s.officers) do if o.id == oid then return o end end
end
M.off = off

function M.officers_of(s, cid)
  local t = {}
  for _, o in ipairs(s.officers) do
    if o.status == "alive" and o.city == cid and o.fid and not (o.wound and o.wound > 0) then t[#t+1] = o end
  end
  return t
end

function M.best(s, cid, stat)
  local b
  for _, o in ipairs(M.officers_of(s, cid)) do
    if not b or o.def[stat] > b.def[stat] then b = o end
  end
  return b
end

local function rel_key(a, b)
  if a < b then return a .. "|" .. b end
  return b .. "|" .. a
end

local function rel_types_def(s)
  return (s and s.def and s.def.relations and s.def.relations.TYPES) or {}
end

function M.relation_type_label(s, rtype)
  local defs = rel_types_def(s)
  if defs[rtype] then return defs[rtype].label end
  return tostring(rtype)
end

function M.get_relation(s, a, b)
  if not s or not s.relations or not a or not b or a == b then return 0 end
  return s.relations[rel_key(a, b)] or 0
end

function M.add_relation(s, a, b, delta)
  if not s or not a or not b or a == b then return 0 end
  s.relations = s.relations or {}
  local k = rel_key(a, b)
  local v = math.max(-100, math.min(100, (s.relations[k] or 0) + (delta or 0)))
  s.relations[k] = v
  return v
end

function M.set_relation(s, a, b, val)
  if not s or not a or not b or a == b then return 0 end
  s.relations = s.relations or {}
  local k = rel_key(a, b)
  local v = math.max(-100, math.min(100, val or 0))
  s.relations[k] = v
  return v
end

function M.set_relation_type(s, a, b, rtype, note)
  if not s or not a or not b or a == b or not rtype then return end
  s.rel_meta = s.rel_meta or {}
  local k = rel_key(a, b)
  local meta = s.rel_meta[k]
  if not meta then
    meta = { types = {}, dir = {}, note = nil }
    s.rel_meta[k] = meta
  end
  meta.types = meta.types or {}
  meta.types[rtype] = true
  local defs = rel_types_def(s)
  if defs[rtype] and defs[rtype].sym == false then
    meta.dir = meta.dir or {}
    meta.dir[rtype] = { from = a, to = b }
  end
  if note and note ~= "" then meta.note = note end
end

function M.has_relation_type(s, a, b, rtype)
  if not s or not s.rel_meta or not a or not b or a == b then return false end
  local meta = s.rel_meta[rel_key(a, b)]
  return meta and meta.types and meta.types[rtype] == true or false
end

function M.get_relation_info(s, a, b)
  if not s or not a or not b or a == b then
    return { score = 0, label = "보통", types = {}, type_labels = {}, note = nil }
  end
  local k = rel_key(a, b)
  local score = (s.relations and s.relations[k]) or 0
  local meta = s.rel_meta and s.rel_meta[k]
  local types, type_labels = {}, {}
  if meta and meta.types then
    for t, on in pairs(meta.types) do
      if on then
        types[#types + 1] = t
        type_labels[#type_labels + 1] = M.relation_type_label(s, t)
      end
    end
    table.sort(types)
    table.sort(type_labels)
  end
  return {
    score = score,
    label = M.relation_label(score),
    types = types,
    type_labels = type_labels,
    note = meta and meta.note or nil,
    dir = meta and meta.dir or nil,
  }
end

function M.relations_of(s, oid)
  local out = {}
  if not s or not oid then return out end
  local seen = {}
  local prefix1 = oid .. "|"
  local suffix1 = "|" .. oid
  local function add_entry(k)
    if seen[k] then return end
    local other = nil
    if k:sub(1, #prefix1) == prefix1 then
      other = k:sub(#prefix1 + 1)
    elseif k:sub(-#suffix1) == suffix1 then
      other = k:sub(1, #k - #suffix1)
    end
    if not other or other == "" or other == oid then return end
    seen[k] = true
    local info = M.get_relation_info(s, oid, other)
    if info.score ~= 0 or #info.types > 0 then
      local oobj = off(s, other)
      out[#out + 1] = {
        other = other,
        name = (oobj and oobj.def and oobj.def.name) or other,
        fid = oobj and oobj.fid or nil,
        status = oobj and oobj.status or "unknown",
        score = info.score,
        label = info.label,
        types = info.types,
        type_labels = info.type_labels,
        note = info.note,
      }
    end
  end
  if s.relations then
    for k in pairs(s.relations) do add_entry(k) end
  end
  if s.rel_meta then
    for k in pairs(s.rel_meta) do add_entry(k) end
  end
  table.sort(out, function(x, y)
    local ax, ay = math.abs(x.score), math.abs(y.score)
    if ax ~= ay then return ax > ay end
    return x.other < y.other
  end)
  return out
end

function M.relation_label(val)
  if val >= 60 then return "의형제·연모"
  elseif val >= 30 then return "우호"
  elseif val >= 10 then return "경외"
  elseif val <= -50 then return "숙적"
  elseif val <= -20 then return "라이벌"
  else return "보통" end
end

function M.relation_loyalty_mod(s, o, ruler_id)
  if not s or not o or not ruler_id or o.id == ruler_id then return 0 end
  local info = M.get_relation_info(s, o.id, ruler_id)
  local mod = 0
  if info.score >= 70 then mod = mod + 2
  elseif info.score >= 35 then mod = mod + 1
  elseif info.score <= -50 then mod = mod - 3
  elseif info.score <= -25 then mod = mod - 1 end
  local defs = rel_types_def(s)
  for _, t in ipairs(info.types) do
    if defs[t] and defs[t].loyal then mod = mod + math.floor(defs[t].loyal * 0.5) end
  end
  return mod
end

function M.relation_defect_mod(s, o, ruler_id)
  if not s or not o or not ruler_id or o.id == ruler_id then return 0 end
  local info = M.get_relation_info(s, o.id, ruler_id)
  local mod = 0
  if info.score >= 75 then mod = mod - 0.15
  elseif info.score >= 40 then mod = mod - 0.06
  elseif info.score <= -50 then mod = mod + 0.14
  elseif info.score <= -25 then mod = mod + 0.05 end
  local defs = rel_types_def(s)
  for _, t in ipairs(info.types) do
    if defs[t] and defs[t].defect then mod = mod + defs[t].defect end
  end
  if o.city then
    for _, ally in ipairs(M.officers_of(s, o.city)) do
      if ally.id ~= o.id and M.has_relation_type(s, o.id, ally.id, "nemesis") then
        mod = mod + 0.08
      end
    end
  end
  return mod
end

local SUCCESSION_LABEL = {
  primogeniture = "장자 상속",
  brother       = "형제 상속",
  clan          = "일족 상속",
}
M.SUCCESSION_LABEL = SUCCESSION_LABEL

function M.succession_law_label(law)
  return SUCCESSION_LABEL[law or "primogeniture"] or "장자 상속"
end

local function rel_dir_from(s, a, b, rtype)
  if not s or not s.rel_meta then return nil end
  local meta = s.rel_meta[rel_key(a, b)]
  local d = meta and meta.dir and meta.dir[rtype]
  return d and d.from or nil
end

local function is_child_of(s, parent_id, o)
  if not o then return false end
  if o.adopted_of == parent_id then return true end
  if M.has_relation_type(s, parent_id, o.id, "parent_child") then
    local from = rel_dir_from(s, parent_id, o.id, "parent_child")
    return from == nil or from == parent_id
  end
  return false
end

function M.officer_age(s, o)
  if not o or not o.def or not o.def.born or o.def.born <= 0 then return 30 end
  return math.max(0, (s.year or 189) - o.def.born)
end

-- MC2: Ranked succession candidates for faction `fid` under its succession law.
function M.succession_candidates(s, fid)
  local f = s and s.factions and s.factions[fid]
  if not f or f.dead then return {} end
  local ruler_id = f.ruler
  local law = f.succession or "primogeniture"
  local cands = {}
  local function push(o, rank, score)
    cands[#cands + 1] = { id = o.id, officer = o, rank = rank, score = score }
  end
  for _, o in ipairs(s.officers) do
    if o.status == "alive" and o.fid == fid and o.id ~= ruler_id then
      local age = M.officer_age(s, o)
      local ability = ((o.def and o.def.ldr) or 50) + ((o.def and o.def.chr) or 50)
      local rel_r = ruler_id and M.get_relation(s, ruler_id, o.id) or 0
      local is_child = ruler_id and is_child_of(s, ruler_id, o)
      local is_sib = ruler_id and M.has_relation_type(s, ruler_id, o.id, "sibling")
      local is_kin = ruler_id and M.has_relation_type(s, ruler_id, o.id, "kin")
      local rank, score = 4, ability + rel_r * 0.2
      if law == "primogeniture" then
        if is_child then rank = 1; score = age * 10 + (o.adopted_of and -5 or 0) + rel_r * 0.1
        elseif is_sib then rank = 2; score = age * 10 + rel_r * 0.1
        elseif is_kin then rank = 3; score = ability + rel_r * 0.2 end
      elseif law == "brother" then
        if is_sib then rank = 1; score = age * 10 + rel_r * 0.1
        elseif is_child then rank = 2; score = age * 10 + rel_r * 0.1
        elseif is_kin then rank = 3; score = ability + rel_r * 0.2 end
      else -- clan
        if is_child or is_sib or is_kin then
          rank = 1; score = ability + rel_r * 0.3
        end
      end
      push(o, rank, score)
    end
  end
  table.sort(cands, function(a, b)
    if a.rank ~= b.rank then return a.rank < b.rank end
    if a.score ~= b.score then return a.score > b.score end
    return a.id < b.id
  end)
  return cands
end

local function pick_regent(s, fid, ruler_id)
  local best, best_sc = nil, -999
  for _, o in ipairs(s.officers) do
    if o.status == "alive" and o.fid == fid and o.id ~= ruler_id then
      local pol = (o.def and o.def.pol) or 40
      local intl = (o.def and o.def.int) or 40
      local rel = ruler_id and M.get_relation(s, ruler_id, o.id) or 0
      local sc = pol + intl + rel * 0.6 + (o.loyal or 50) * 0.4
      if sc > best_sc then best_sc = sc; best = o end
    end
  end
  return best
end

-- MC2: Handle ruler death -> succession -> regency -> rival dispute / civil split risk.
function M.resolve_succession(s, fid)
  local f = s and s.factions and s.factions[fid]
  if not f or f.dead then return nil end
  local old_ruler = f.ruler
  local cands = M.succession_candidates(s, fid)
  local heir_obj = nil
  if f.heir then
    local h = off(s, f.heir)
    if h and h.status == "alive" and h.fid == fid and h.id ~= old_ruler then
      heir_obj = h
    end
  end
  if not heir_obj and #cands > 0 then
    heir_obj = cands[1].officer
  end
  if not heir_obj then
    log(s, string.format("[세습] %s세력, 후계자 없음 — 세력 혼란", f.name), "warn")
    f.heir = nil; f.regent = nil
    return nil
  end

  local new_id = heir_obj.id
  f.ruler = new_id
  f.heir = nil
  f.regent = nil
  heir_obj.loyal = 100
  local law_name = M.succession_law_label(f.succession)
  log(s, string.format("[세습] %s세력 새 군주 %s 즉위 (%s)", f.name, heir_obj.def.name, law_name), "event")

  -- Regency if new ruler is young (<18) or badly wounded
  local age = M.officer_age(s, heir_obj)
  if age < 18 or (heir_obj.wound and heir_obj.wound > 0) then
    local reg = pick_regent(s, fid, new_id)
    if reg then
      f.regent = reg.id
      log(s, string.format("[섭정] %s, %s의 섭정으로 취임", reg.def.name, heir_obj.def.name), "event")
    end
  end

  -- Succession dispute check against top rival candidate
  local dispute = nil
  for _, c in ipairs(cands) do
    local rv = c.officer
    if rv.id ~= new_id and rv.status == "alive" and rv.fid == fid then
      local r_info = M.get_relation_info(s, new_id, rv.id)
      local rv_amb = (rv.traits and rv.traits.ambition) or 6
      local hostile = (r_info.score <= -15) or M.has_relation_type(s, new_id, rv.id, "rival") or M.has_relation_type(s, new_id, rv.id, "nemesis")
      if hostile and rv_amb >= 8 then
        rv.loyal = math.max(10, (rv.loyal or 60) - 20)
        rv.resent = math.min(100, (rv.resent or 0) + 25)
        f.popularity = math.max(-20, (f.popularity or 50) - 10)
        f.legitimacy = math.max(10, (f.legitimacy or 60) - 6)
        dispute = { rival = rv.id, severe = false }
        local my_cities = M.cities_of(s, fid)
        if rv_amb >= 10 and #my_cities >= 2 then
          -- Severe dispute: rival defects to another faction or sparks unrest
          local other_fid = nil
          for fid2, f2 in pairs(s.factions) do
            if fid2 ~= fid and not f2.dead then other_fid = fid2; break end
          end
          if other_fid then
            rv.fid = other_fid; rv.city = s.factions[other_fid].cap; rv.loyal = 60; rv.post = nil
            dispute.severe = true
            log(s, string.format("[후계 분쟁] %s, %s 즉위에 반발해 %s로 망명!", rv.def.name, heir_obj.def.name, s.factions[other_fid].name), "warn")
          else
            log(s, string.format("[후계 분쟁] %s, %s 즉위에 불복!", rv.def.name, heir_obj.def.name), "warn")
          end
        else
          log(s, string.format("[후계 분쟁] %s, %s 즉위에 반발 (충성-20, 반발+25)", rv.def.name, heir_obj.def.name), "warn")
        end
        break
      end
    end
  end

  return { ruler = new_id, regent = f.regent, dispute = dispute }
end

-- MC5: Intrigue / Scheme chance estimator (pure, Lua 5.1 safe)
function M.plot_chance(s, actor_id, target_id, kind)
  local a = off(s, actor_id)
  local t = off(s, target_id)
  if not a or not t or a.status ~= "alive" or t.status ~= "alive" or a.id == t.id then
    return 0, 1
  end
  local a_cun = (a.traits and a.traits.cunning) or 6
  local t_cau = (t.traits and t.traits.caution) or 6
  local a_int = (a.def and a.def.int) or 50
  local t_ldr = (t.def and t.def.ldr) or 50
  local rel = M.get_relation(s, a.id, t.id)
  local hook_bonus = (s.hooks and s.hooks[a.id .. "|" .. t.id]) and 0.18 or 0
  if kind == "assassinate" then
    local base = 0.28 + (a_cun - t_cau) * 0.045 + (a_int - t_ldr) * 0.004 + hook_bonus
    if rel <= -40 then base = base + 0.05 end
    local succ = math.max(0.08, math.min(0.88, base))
    local detect = math.max(0.10, math.min(0.85, 0.45 + (t_cau - a_cun) * 0.04 - hook_bonus * 0.5))
    return succ, detect
  elseif kind == "blackmail" then
    local succ = math.max(0.15, math.min(0.92, 0.42 + (a_cun - t_cau) * 0.04 + (a_int - 50) * 0.003))
    local detect = math.max(0.08, math.min(0.75, 0.30 + (t_cau - a_cun) * 0.035))
    return succ, detect
  elseif kind == "bribe" then
    local loyal_pen = ((t.loyal or 70) - 50) * 0.007
    local succ = math.max(0.10, math.min(0.90, 0.46 + (a_cun - 6) * 0.03 - loyal_pen + hook_bonus + (rel / 250)))
    local detect = math.max(0.08, math.min(0.70, 0.28 + (t_cau - a_cun) * 0.03))
    return succ, detect
  end
  return 0, 1
end

-- MC7: Court offices (관직) and political factions (파벌)
local COURT_OFFICES = {
  ["군사"]   = { key = "gun_sa",  label = "군사",   battle = 0.04, income = 0.02, leg = 0, pop = 0, loyal = 0 },
  ["장사"]   = { key = "jang_sa", label = "장사",   battle = 0.00, income = 0.10, leg = 0, pop = 1, loyal = 0 },
  ["태부"]   = { key = "tae_bu",  label = "태부",   battle = 0.00, income = 0.02, leg = 1, pop = 1, loyal = 1 },
  ["대장군"] = { key = "general", label = "대장군", battle = 0.05, income = 0.00, leg = 0, pop = 0, loyal = 0 },
  ["승상"]   = { key = "premier", label = "승상",   battle = 0.00, income = 0.08, leg = 1, pop = 0, loyal = 0 },
}
local COURT_OFFICE_ALIAS = {
  gun_sa  = "군사",
  jang_sa = "장사",
  tae_bu  = "태부",
  general = "대장군",
  premier = "승상",
}
M.COURT_OFFICES = COURT_OFFICES

local COURT_FACTIONS = {
  war         = { label = "주전파", opp = "peace" },
  peace       = { label = "주화파", opp = "war" },
  pro_cao     = { label = "친조파", opp = "restore_han" },
  restore_han = { label = "복한파", opp = "pro_cao" },
}
M.COURT_FACTIONS = COURT_FACTIONS

local function ensure_court_factions(f)
  if not f then return nil end
  if not f.court_factions then
    f.court_factions = {
      war         = { clout = 25, mood = 55 },
      peace       = { clout = 25, mood = 55 },
      pro_cao     = { clout = (f.id == "cao") and 40 or 20, mood = 50 },
      restore_han = { clout = (f.id == "han" or f.id == "shu") and 40 or 25, mood = 55 },
    }
  end
  return f.court_factions
end

function M.officer_court_faction(o)
  if not o then return "war" end
  local tr = o.traits or {}
  if (tr.valour or 6) >= 9 then return "war"
  elseif (tr.caution or 6) >= 10 then return "peace"
  elseif (tr.benevolence or 6) >= 9 then return "restore_han"
  else return "pro_cao" end
end

function M.court_modifiers(s, fid)
  local mods = { income_mult = 1.0, battle_mult = 1.0, leg_drift = 0, pop_drift = 0, loyal_drift = 0, holders = {} }
  if not s or not fid then return mods end
  for _, o in ipairs(s.officers) do
    if o.status == "alive" and o.fid == fid and o.post then
      local key = COURT_OFFICE_ALIAS[o.post] or o.post
      local def = COURT_OFFICES[key]
      if def then
        mods.income_mult = mods.income_mult + (def.income or 0)
        mods.battle_mult = mods.battle_mult + (def.battle or 0)
        mods.leg_drift   = mods.leg_drift + (def.leg or 0)
        mods.pop_drift   = mods.pop_drift + (def.pop or 0)
        mods.loyal_drift = mods.loyal_drift + (def.loyal or 0)
        mods.holders[def.label] = o.id
      end
    end
  end
  mods.income_mult = math.min(1.30, mods.income_mult)
  mods.battle_mult = math.min(1.18, mods.battle_mult)
  return mods
end

function M.check_faction_demand(s, fid)
  local f = s and s.factions and s.factions[fid]
  if not f or f.dead then return nil end
  local cf = ensure_court_factions(f)
  for k, st in pairs(cf) do
    if (st.clout or 0) >= 30 and (st.mood or 50) <= 45 then
      return { key = k, label = COURT_FACTIONS[k].label, clout = st.clout, mood = st.mood }
    end
  end
  return nil
end

local BUILDING_COST = { market = 250, hospital = 220, barracks = 280, shrine = 300, civil = 260 }
local BUILDING_LABEL = { market = "시장", hospital = "병원", barracks = "병영", shrine = "제례각", civil = "토목" }
M.BUILDING_COST = BUILDING_COST
M.BUILDING_LABEL = BUILDING_LABEL

-- EU4-style city development level (1..10)
function M.city_dev_level(c)
  if not c then return 1 end
  local bcnt = 0
  if type(c.buildings) == "table" then
    for _, v in pairs(c.buildings) do if v then bcnt = bcnt + 1 end end
  end
  local score = ((c.farm or 0) + (c.trade or 0) + (c.defi or 0)) / 30 + bcnt * 0.6
  local lvl = math.floor(score)
  if lvl < 1 then return 1 elseif lvl > 10 then return 10 end
  return lvl
end

-- CK-style relation cooperation multiplier among stationed allies in a city
local function city_relation_mult(s, cid, focal_id)
  if not s or not cid or not focal_id then return 1.0 end
  local defs = rel_types_def(s)
  local bonus = 0
  for _, o in ipairs(M.officers_of(s, cid)) do
    if o.id ~= focal_id then
      local info = M.get_relation_info(s, focal_id, o.id)
      local rel = info.score
      if rel >= 60 then bonus = bonus + 0.04
      elseif rel >= 30 then bonus = bonus + 0.02
      elseif rel <= -40 then bonus = bonus - 0.03 end
      for _, t in ipairs(info.types) do
        if defs[t] and defs[t].battle then
          bonus = bonus + defs[t].battle * 0.5
        end
      end
    end
  end
  if bonus > 0.16 then bonus = 0.16 elseif bonus < -0.10 then bonus = -0.10 end
  return 1.0 + bonus
end
M.city_relation_mult = city_relation_mult

function M.new(data, scenario_id, opts)
  opts = opts or {}
  local sc = data.scenario
  assert(scenario_id == nil or scenario_id == sc.id, "unknown scenario " .. tostring(scenario_id))

  DEF = data
  local s = {
    version = 2,
    seed = opts.seed or 0x1234567,
    rng_state = opts.seed or 0x1234567,
    year = sc.year, month = sc.month, turn = 1,
    historic = opts.historic or 1,       -- 0自由 1準歴史 2歴史
    player_fid = opts.player or sc.player_default,
    def = data,
    factions = {}, cities = {}, officers = {},
    log = {}, fired_events = {}, fired_scenes = {},
    event_queue = {}, hooks = {},
    pending_dialogue = nil, relations = {}, rel_meta = {}, action_points = {},
  }

  for cid, owner in pairs(sc.cities) do
    local d = data.cities[cid]
    s.cities[cid] = {
      id = cid, fid = owner,
      farm = d.farm, trade = d.trade, defi = d.defi,
      troops = sc.troops[cid] or 3000,
      morale = 80, used = false,
      dev_pts = 20,
      buildings = { market = false, hospital = false, barracks = false, shrine = false },
    }
  end
  -- symmetrize adjacency
  for cid, d in pairs(data.cities) do
    for _, n in ipairs(d.adj) do
      local adj2 = data.cities[n].adj
      local seen = false
      for _, b in ipairs(adj2) do if b == cid then seen = true break end end
      if not seen then adj2[#adj2+1] = cid end
    end
  end

  for fid, f in pairs(sc.factions) do
    local has_emperor = (sc.cities.luoyang == fid)
    s.factions[fid] = {
      id = fid, name = f.name, ruler = f.ruler, color = f.color,
      ai = f.ai, gold = sc.gold[fid] or 2000, cap = f.capital,
      legitimacy = has_emperor and 85 or 60,
      popularity = 50,
      plot_cd = 0,
      succession = "primogeniture",
      heir = nil,
      regent = nil,
      civil_war_risk = 0,
      court_factions = {
        war         = { clout = 25, mood = 55 },
        peace       = { clout = 25, mood = 55 },
        pro_cao     = { clout = (fid == "cao") and 40 or 20, mood = 50 },
        restore_han = { clout = (fid == "han" or fid == "shu") and 40 or 25, mood = 55 },
      },
      wars = {}, allies = {}, wear = 0,
    }
  end

  local tmod = data.traits
  for _, o in ipairs(data.officers) do
    local home = sc.officers[o.id]
    local tr = (tmod and tmod.generate) and tmod.generate(o, s.seed) or nil
    s.officers[#s.officers+1] = {
      id = o.id, fid = home and sc.cities[home] or nil, city = home,
      loyal = home and 88 or 60, resent = 0, status = "alive",
      traits = tr,
      def = o,
    }
  end
  -- officers whose home city id doesn't exist -> wanderers
  for _, o in ipairs(s.officers) do
    if o.city and not s.cities[o.city] then o.city = nil; o.fid = nil; o.loyal = 60 end
  end

  -- Seed iconic CK-style starting relationships from data/relations.lua
  if data.relations and data.relations.SEEDS then
    for _, sd in ipairs(data.relations.SEEDS) do
      if off(s, sd.a) and off(s, sd.b) then
        if sd.val and M.get_relation(s, sd.a, sd.b) == 0 then
          M.set_relation(s, sd.a, sd.b, sd.val)
        end
        if sd.type then
          M.set_relation_type(s, sd.a, sd.b, sd.type, sd.note)
        end
      end
    end
  else
    M.add_relation(s, "liubei", "guanyu", 85)
    M.add_relation(s, "liubei", "zhangfei", 85)
    M.add_relation(s, "guanyu", "zhangfei", 80)
    M.add_relation(s, "caocao", "liubei", -25)
    M.add_relation(s, "zhugeliang", "simayi", -45)
    M.add_relation(s, "zhouyu", "zhugeliang", -20)
    M.add_relation(s, "sunce", "zhouyu", 80)
    M.add_relation(s, "lubu", "dongzhuo", -30)
  end
  -- Emergent deterministic trait-based intra-faction friendships & rivalries
  for _, o1 in ipairs(s.officers) do
    if o1.fid and o1.traits then
      for _, o2 in ipairs(s.officers) do
        if o2.fid == o1.fid and o1.id < o2.id and o2.traits and M.get_relation(s, o1.id, o2.id) == 0 then
          local t1, t2 = o1.traits, o2.traits
          if (t1.benevolence or 6) >= 9 and (t2.benevolence or 6) >= 9 then
            M.add_relation(s, o1.id, o2.id, 35)
          elseif (t1.ambition or 6) >= 10 and (t2.ambition or 6) >= 10 and (t1.caution or 6) <= 6 then
            M.add_relation(s, o1.id, o2.id, -32)
          end
        end
      end
    end
  end

  log(s, string.format("%s 시나리오 시작 · 플레이어 세력: %s", sc.title, s.factions[s.player_fid] and s.factions[s.player_fid].name or "?"), "event")
  return s
end

-- officers reference defs; strip for serialization
local function detach(s)
  for _, o in ipairs(s.officers) do o.did = o.def.id; o.def = nil end
end
local function reattach(s)
  for _, o in ipairs(s.officers) do o.def = officer_def(s, o.did) end
end
M.detach, M.reattach = detach, reattach

-- ------------------------------------------------------------ helpers -----
function M.cities_of(s, fid)
  local t = {}
  for cid, c in pairs(s.cities) do if c.fid == fid then t[#t+1] = c end end
  return t
end

function M.faction_of(s, cid) local c = s.cities[cid]; return c.fid and s.factions[c.fid] end

function M.troops_of_fid(s, fid)
  local n = 0
  for _, c in ipairs(M.cities_of(s, fid)) do n = n + c.troops end
  return n
end

function M.at_war(s, a, b)
  local fa = s.factions[a]
  return fa and fa.wars[b] or false
end

function M.can_see(s, fid, ocid)
  local c = s.cities[ocid]
  if c.fid == fid then return true end
  for _, n in ipairs(M.cities_of(s, fid)) do
    for _, a in ipairs(DEF.cities[n.id].adj) do if a == ocid then return true end end
  end
  return false
end

-- ------------------------------------------------------------- actions ----
local function err(msg) return { ok = false, msg = msg } end
local function ok(msg) return { ok = true, msg = msg } end
M.ok, M.err = ok, err

local function take_city(s, cid, from_fid, to_fid)
  local c = s.cities[cid]
  c.fid = to_fid
  for _, o in ipairs(s.officers) do
    if o.status == "alive" and o.fid == from_fid and o.city == cid then
      o.orig_fid = from_fid
      o.city = nil; o.status = "captive"; o.captor = to_fid; o.loyal = 45
    end
  end
  c.morale = math.max(20, c.morale - 25)
  c.defi = math.max(20, (c.defi or 40) - 12)   -- siege damages fortifications
end

-- battle experience: veterans improve slightly through fighting
local function gain_xp(s, oid, stat, p)
  if not oid then return end
  local o = off(s, oid)
  if o and o.status == "alive" and rnd(s) < (p or 0.35) then
    o.def[stat] = math.min(100, o.def[stat] + 1)
  end
end
M.take_city = take_city

local function wipe_faction(s, fid)
  local f = s.factions[fid]
  for _, o in ipairs(s.officers) do
    if o.status == "alive" and o.fid == fid then o.fid = nil; o.city = nil; o.loyal = math.min(o.loyal, 70) end
  end
  for _, other in pairs(s.factions) do other.wars[fid] = nil; other.allies[fid] = nil end
  log(s, f.name .. " 멸망", "event")
  f.dead = true
end

-- duel / capture helpers used by battle; defined here so battle stays readable
local function capture_check(s, loser_cmd)
  if not loser_cmd then return nil end
  if rnd(s) < 0.35 then return loser_cmd end
  return nil
end

local function settle_captive(s, capt_fid, oid)
  local o = off(s, oid)
  if not o or o.status ~= "alive" then return end
  if o.fid and not o.orig_fid then o.orig_fid = o.fid end
  o.status = "captive"; o.captor = capt_fid; o.city = nil; o.loyal = 40 + ri(s, 0, 10)
end

-- fate of a defeated commander not taken captive: death or wounds (battle luck)
local function settle_fate(s, oid, res, deadly)
  local o = oid and off(s, oid)
  if not o or o.status ~= "alive" then return end
  local p_death = deadly and 0.20 or 0.10
  local p_wound = deadly and 0.30 or 0.24
  local r = rnd(s)
  if r < p_death then
    o.status = "dead"
    if res then res.slain = oid end
    log(s, string.format("%s 전사", o.def.name), "warn")
  elseif r < p_death + p_wound then
    o.wound = ri(s, 3, 6)
    if res then res.wounded = oid end
    log(s, string.format("%s 중상 (%d턴)", o.def.name, o.wound), "warn")
  end
end

-- append fate outcome to a battle message (luck visible to player)
local function fate_note(s, res)
  local t = ""
  if res.slain then
    local o = off(s, res.slain)
    if o then t = t .. "／" .. o.def.name .. "전사" end
  end
  if res.wounded then
    local o = off(s, res.wounded)
    if o then t = t .. "／" .. o.def.name .. "중상" end
  end
  if res.captured then
    local o = off(s, res.captured)
    if o then t = t .. "／" .. o.def.name .. "포로" end
  end
  return t
end

-- Battle: attacker from fid at city `from` attacks `to`. lead = officer id.
-- Returns result table; mutates state. RNG affects outcome (dice 0.85..1.20).
function M.battle(s, from, to, lead)
  local A, B = s.cities[from], s.cities[to]
  if not A or not B or A.troops < 1000 then return err("병력이 부족합니다") end
  if B.fid == A.fid then return err("아군 영토 공격") end
  local fa, fb = s.factions[A.fid], s.factions[B.fid]
  if lead then
    local o = off(s, lead)
    if not o or o.city ~= from then return err("그 장수는 출병 도시에 없습니다") end
  end

  local ldr_obj = lead and off(s, lead) or nil
  local ldr = ldr_obj and ldr_obj.def or nil
  local gen = M.best(s, to, "ldr"); local genw = M.best(s, to, "war")
  local dstat = gen and ((gen.def.ldr * 0.55 + gen.def.war * 0.45)) or 45
  if genw and genw.def.war > gen.def.war then dstat = (dstat + genw.def.war) / 2 end

  local season = SEASONS[math.floor((s.month - 1) / 3) + 1]
  -- M7/v0.9.3 trait & CK relation modifiers
  local atk_tr = ldr_obj and ldr_obj.traits
  local def_tr = gen and gen.traits
  local valour_mult = atk_tr and (1 + ((atk_tr.valour or 6) - 6) * 0.015) or 1.0
  local cunning_def_mult = def_tr and (1 + ((def_tr.cunning or 6) - 6) * 0.012) or 1.0
  local atk_rel_mult = lead and city_relation_mult(s, from, lead) or 1.0
  local def_rel_mult = gen and city_relation_mult(s, to, gen.id) or 1.0
  local atk_court_mult = M.court_modifiers(s, A.fid).battle_mult
  local def_court_mult = M.court_modifiers(s, B.fid).battle_mult
  local a_str = A.troops * (0.55 + ((ldr and (ldr.war*0.5+ldr.ldr*0.5)) or dstat)/125)
                * (0.8 + A.morale/250) * (0.85 + rnd(s)*0.35) * valour_mult * atk_rel_mult * atk_court_mult
  local d_str = B.troops * (0.50 + dstat/135)
                * (1 + B.defi/75 + B.morale/300) * (0.85 + rnd(s)*0.35) * cunning_def_mult * def_rel_mult * def_court_mult
  if season == "겨울" then a_str = a_str * 0.92 end
  if season == "여름" then a_str = a_str * 0.95 end

  local res = { from = from, to = to, atk_fid = A.fid, def_fid = B.fid, lead = lead, duel = nil }
  local atk_win = a_str > d_str

  -- duel flavor: both sides have 90+ warriors
  local aw = ldr and ldr.war or 0
  local dw = genw and genw.def.war or 0
  if aw >= 90 and dw >= 90 and rnd(s) < 0.35 then
    local aw2 = aw + rnd(s)*14
    local dw2 = dw + rnd(s)*14
    res.duel = { a = lead, b = genw.id, a_won = aw2 > dw2 }
    local da, db = off(s, lead), off(s, genw.id)
    log(s, string.format("일기토: %s vs %s — %s 승리", da and da.def.name or "?", genw.def.name,
        res.duel.a_won and (da and da.def.name or "?") or genw.def.name), "war")
    if res.duel.a_won then d_str = d_str * 0.7 else a_str = a_str * 0.7 end
    atk_win = a_str > d_str
    -- the losing duellist pays a price (fate roll: death or wounds)
    local dl = res.duel.a_won and res.duel.b or res.duel.a
    settle_fate(s, dl, res, true)
    gain_xp(s, res.duel.a_won and lead or genw.id, "war", 0.9)
  end

  if atk_win then
    local lose_a = math.floor(A.troops * (0.12 + B.troops/A.troops*0.30))
    local lose_b = B.troops
    A.troops = math.max(500, A.troops - lose_a)
    B.troops = ri(s, 300, 900)                    -- remnants survive
    local def_fid = B.fid                      -- take_city mutates B.fid; capture first
    gain_xp(s, lead, "ldr", 0.40)
    take_city(s, to, def_fid, A.fid)
    local def = s.factions[def_fid]
    if #M.cities_of(s, def_fid) == 0 then wipe_faction(s, def_fid) end
    local cap = capture_check(s, (gen or genw) and (gen or genw).id)
    if cap then settle_captive(s, A.fid, cap); res.captured = cap
    else settle_fate(s, (gen or genw) and (gen or genw).id, res, false) end
    res.msg = string.format("%s 함락 (%s 수비대 격파)%s", DEF.cities[to].name, fa.name, fate_note(s, res))
    log(s, string.format("%s, %s를 공격 → %s 점령", fa.name, DEF.cities[from].name, DEF.cities[to].name), "war")
  else
    local lose_a = math.floor(A.troops * (0.45 + rnd(s)*0.30))
    local lose_b = math.floor(B.troops * (0.10 + A.troops/B.troops*0.18))
    A.troops = math.max(200, A.troops - lose_a)
    B.troops = math.max(200, B.troops - lose_b)
    local cap = capture_check(s, lead)
    if cap then settle_captive(s, B.fid, cap); res.captured = cap
    else settle_fate(s, lead, res, false) end
    B.morale = math.min(100, B.morale + 5)
    gain_xp(s, gen and gen.id, "ldr", 0.40)   -- successful defenders learn too
    log(s, string.format("%s의 %s가 %s 수비대를 격퇴", fb.name, DEF.cities[to].name, fa.name), "war")
    res.msg = "격퇴당함" .. fate_note(s, res)
  end
  -- war state on
  fa.wars[B.fid] = true; fb.wars[A.fid] = true
  fa.wear = fa.wear + 1; fb.wear = fb.wear + 1
  res.winner = atk_win and A.fid or B.fid
  return ok(res.msg or ""), res
end

-- player/AI command dispatcher. cmd = {type=..., ...}
function M.command(s, cmd)
  local fid = cmd.fid or s.player_fid
  local f = s.factions[fid]
  if not f or f.dead then return err("faction gone") end
  local t = cmd.type

  if t == "attack" then
    local from, to = cmd.from, cmd.to
    local c = s.cities[from]
    if not c or c.fid ~= fid then return err("출병 도시가 내 영토가 아닙니다") end
    if c.used and fid == s.player_fid then return err("이 도시는 이번 턴에 이미 행동했습니다") end
    c.used = true
    s.factions[c.fid].wars[s.cities[to].fid] = true
    return select(1, M.battle(s, from, to, cmd.lead))

  elseif t == "recruit" then
    local c = s.cities[cmd.city]
    if not c or c.fid ~= fid then return err("내 영토 아님") end
    if c.used and fid == s.player_fid then return err("도시는 이미 행동함") end
    if f.gold < 250 then return err("금 부족(250)") end
    local o = cmd.officer and off(s, cmd.officer)
    local chr = o and o.def.chr or 50
    local add = 300 + chr*4 + ri(s, 0, 120)
    local cap = DEF.cities[cmd.city].pop * 500
    c.troops = math.min(cap, c.troops + add)
    f.gold = f.gold - 250; c.used = true
    return ok(string.format("징병 +%d (%s)", add, DEF.cities[cmd.city].name))

  elseif t == "devfarm" or t == "devtrade" or t == "fortify" then
    local c = s.cities[cmd.city]
    if not c or c.fid ~= fid then return err("내 영토 아님") end
    if c.used and fid == s.player_fid then return err("도시는 이미 행동함") end
    if f.gold < 150 then return err("금 부족(150)") end
    local o = cmd.officer and off(s, cmd.officer)
    local statv = o and ((t == "devfarm" and o.def.pol) or (t == "devtrade" and o.def.int) or (o.def.ldr)) or 45
    local key = t == "devfarm" and "farm" or t == "devtrade" and "trade" or "defi"
    local gain = (4 + statv/22) * (1.15 - c[key]/130)
    c[key] = math.min(100, c[key] + gain)
    f.gold = f.gold - 150; c.used = true
    if o then o.loyal = math.min(100, o.loyal + 1) end
    return ok(string.format("%s %s +%.1f (현재%d)", DEF.cities[cmd.city].name,
      t == "devfarm" and "농업" or t == "devtrade" and "상업" or "축성", gain, math.floor(c[key])))

  elseif t == "move" then
    local a, b = s.cities[cmd.from], s.cities[cmd.to]
    if not a or not b or a.fid ~= fid or b.fid ~= fid then return err("이동은 내 영토 사이에서만 가능") end
    local n = math.min(a.troops - 500, cmd.troops or 0)
    if n < 0 then return err("병력 부족") end
    a.troops = a.troops - n; b.troops = b.troops + n
    return ok("병력 이동 " .. n)

  elseif t == "moveoff" then
    local o = off(s, cmd.officer)
    local a, b = s.cities[cmd.from], s.cities[cmd.to]
    if not o or o.status ~= "alive" or o.fid ~= fid then return err("아군 장수가 아니면 이동할 수 없음") end
    if not a or not b or a.fid ~= fid or b.fid ~= fid then return err("내 영토 사이만") end
    o.city = cmd.to
    return ok("재배치")

  elseif t == "diplomacy" then
    local target = s.factions[cmd.target]
    if not target or target.dead then return err("상대 세력 없음") end
    if cmd.action == "truce" then
      local score = target.wear * 12 + (M.troops_of_fid(s, fid) > M.troops_of_fid(s, cmd.target) and 30 or 0) + ri(s, 0, 40)
      if score >= 45 then
        f.wars[cmd.target] = nil; target.wars[fid] = nil; target.wear = 0
        log(s, string.format("%s와 %s 휴전", f.name, target.name), "diplo")
        return ok("휴전 성립")
      end
      return err("휴전 거절")
    elseif cmd.action == "ally" then
      if f.wear + ri(s, 0, 60) < 70 and M.troops_of_fid(s, fid) < M.troops_of_fid(s, cmd.target)*1.5 then
        f.allies[cmd.target] = true; target.allies[fid] = true
        log(s, string.format("%s와 %s 동맹", f.name, target.name), "diplo")
        return ok("동맹 성립")
      end
      return err("동맹 거절")
    elseif cmd.action == "declare" then
      f.wars[cmd.target] = true; target.wars[fid] = true
      log(s, string.format("%s, %s에 선전포고", f.name, target.name), "diplo")
      return ok("선전포고")
    end
    return err("unknown diplomacy")

  elseif t == "set_succession" then
    local law = cmd.law
    if not SUCCESSION_LABEL[law] then return err("알 수 없는 상속법: " .. tostring(law)) end
    f.succession = law
    local leg_d = (law == "primogeniture") and 3 or ((law == "clan") and -2 or 0)
    f.legitimacy = math.max(10, math.min(100, (f.legitimacy or 60) + leg_d))
    log(s, string.format("[세습] %s세력 상속법 변경: %s", f.name, SUCCESSION_LABEL[law]), "event")
    return ok("상속법 변경: " .. SUCCESSION_LABEL[law])

  elseif t == "set_heir" then
    local o = off(s, cmd.officer)
    if not o or o.status ~= "alive" or o.fid ~= fid or o.id == f.ruler then
      return err("후계자로 지정할 수 없는 장수입니다")
    end
    local prev_heir = f.heir and off(s, f.heir)
    f.heir = o.id
    o.loyal = math.min(100, (o.loyal or 60) + 12)
    o.resent = math.max(0, (o.resent or 0) - 20)
    if prev_heir and prev_heir.id ~= o.id then
      prev_heir.loyal = math.max(10, (prev_heir.loyal or 60) - 12)
      prev_heir.resent = math.min(100, (prev_heir.resent or 0) + 15)
      M.add_relation(s, prev_heir.id, o.id, -18)
      M.set_relation_type(s, prev_heir.id, o.id, "rival", "후계자 교체 갈등")
    end
    log(s, string.format("[세습] %s세력 후계자 지정: %s", f.name, o.def.name), "event")
    return ok("후계자 지정: " .. o.def.name)

  elseif t == "activity" then
    -- MC6: Activities — feast(연회) / hunt(사냥) / wedding(혼례)
    local kind = cmd.kind or "feast"
    local ruler = f.ruler and off(s, f.ruler)
    if (f.activity_cd or 0) > 0 then
      return err(string.format("활동 쿨다운 중 (%d턴 남음)", f.activity_cd))
    end
    local costs = { feast = 250, hunt = 200, wedding = 400 }
    local labels = { feast = "연회", hunt = "사냥", wedding = "혼례" }
    local cost = costs[kind]
    if not cost then return err("알 수 없는 활동: " .. tostring(kind)) end
    if f.gold < cost then return err(string.format("금 부족(%d)", cost)) end
    f.gold = f.gold - cost
    f.activity_cd = 1
    local my_cities = M.cities_of(s, fid)
    local risk_msg = ""
    if kind == "feast" then
      if ruler then M.add_stress(s, ruler, -22, "연회") end
      f.popularity = math.min(100, (f.popularity or 50) + 3)
      for _, c in ipairs(my_cities) do c.morale = math.min(100, (c.morale or 60) + 4) end
      for _, o in ipairs(s.officers) do
        if o.status == "alive" and o.fid == fid then o.loyal = math.min(100, (o.loyal or 60) + 4) end
      end
      local r = rnd(s)
      if r < 0.22 and not s.pending_dialogue then
        local evs = (s.def and s.def.events) or (DEF and DEF.events) or {}
        local pool = { "ck_act_hongmen_feast", "ck_act_dong_feast", "ck_act_cao_feast" }
        local eid = pick(s, pool)
        for _, ev in ipairs(evs) do
          if ev.id == eid then M.open_event(s, ev); break end
        end
        risk_msg = " (연회 이벤트 발생!)"
      elseif r < 0.35 then
        if ruler then M.add_stress(s, ruler, 8, "주연 소란") end
        risk_msg = " (술 사고: 스트레스 +8)"
      end
    elseif kind == "hunt" then
      if ruler then M.add_stress(s, ruler, -18, "사냥") end
      f.popularity = math.min(100, (f.popularity or 50) + 2)
      for _, c in ipairs(my_cities) do c.morale = math.min(100, (c.morale or 60) + 5) end
      if ruler and rnd(s) < 0.18 then
        ruler.wound = math.max(ruler.wound or 0, 1)
        risk_msg = " (사냥 중 경상 1턴)"
      end
    elseif kind == "wedding" then
      if ruler then M.add_stress(s, ruler, -25, "혼례") end
      f.legitimacy = math.min(100, (f.legitimacy or 60) + 6)
      f.popularity = math.min(100, (f.popularity or 50) + 6)
      local partner = cmd.partner and off(s, cmd.partner)
      if ruler and partner and partner.status == "alive" and partner.id ~= ruler.id then
        M.set_relation_type(s, ruler.id, partner.id, "spouse", "혼례")
        M.add_relation(s, ruler.id, partner.id, 40)
        risk_msg = " (" .. partner.def.name .. "와(과) 혼례 체결)"
      end
    end
    local msg = string.format("%s 개최 완료%s", labels[kind], risk_msg)
    log(s, "[활동] " .. f.name .. " — " .. msg, "event")
    return ok(msg)

  elseif t == "plot" then
    -- MC5: Intrigue commands — assassinate / blackmail / bribe
    local kind = cmd.kind or "assassinate"
    local actor_id = cmd.actor or f.ruler
    local actor = actor_id and off(s, actor_id)
    local target = cmd.target and off(s, cmd.target)
    if not actor or actor.status ~= "alive" then return err("실행할 장수가 없습니다") end
    if not target or target.status ~= "alive" or target.id == actor.id then
      return err("유효한 표적이 아닙니다")
    end
    s.hooks = s.hooks or {}
    local succ_p, detect_p = M.plot_chance(s, actor.id, target.id, kind)
    local hk = actor.id .. "|" .. target.id

    if kind == "assassinate" then
      if f.gold < 250 then return err("금 부족(250)") end
      f.gold = f.gold - 250
      local won = (rnd(s) < succ_p)
      local caught = (rnd(s) < detect_p)
      if won then
        local tfid = target.fid
        local was_ruler = tfid and s.factions[tfid] and (s.factions[tfid].ruler == target.id)
        target.status = "dead"; target.city = nil
        s.hooks[hk] = nil
        log(s, string.format("[암투] %s 암살 성공 (발각=%s)", target.def.name, caught and "예" or "아니오"), "event")
        if was_ruler then M.resolve_succession(s, tfid) end
        if caught then
          M.add_relation(s, actor.id, target.id, -50)
          M.set_relation_type(s, actor.id, target.id, "nemesis", "암살 발각")
          f.legitimacy = math.max(10, (f.legitimacy or 60) - 8)
          f.popularity = math.max(-20, (f.popularity or 50) - 10)
          if tfid and s.factions[tfid] and s.factions[tfid].ruler then
            M.add_relation(s, actor.id, s.factions[tfid].ruler, -45)
            M.set_relation_type(s, actor.id, s.factions[tfid].ruler, "nemesis", "군주/신하 암살")
          end
        end
        return ok(string.format("%s 암살 성공%s", target.def.name, caught and " (정체 발각!)" or " (완전 은밀)"))
      else
        if caught then
          M.add_relation(s, actor.id, target.id, -50)
          M.set_relation_type(s, actor.id, target.id, "nemesis", "암살 미수 발각")
          f.popularity = math.max(-20, (f.popularity or 50) - 6)
          if target.fid == fid and actor.id ~= f.ruler then
            actor.status = "dead"; actor.city = nil
            log(s, string.format("[암투] %s 암살 미수 발각 — 처형!", actor.def.name), "warn")
            return err(string.format("암살 실패 및 발각 — %s 처형", actor.def.name))
          end
          log(s, string.format("[암투] %s 암살 미수 — 관계 급락", target.def.name), "warn")
          return err("암살 실패 및 발각 — 관계 급락")
        end
        return err("암살 실패 (발각되지 않음)")
      end

    elseif kind == "blackmail" then
      if f.gold < 120 then return err("금 부족(120)") end
      f.gold = f.gold - 120
      if rnd(s) < succ_p then
        s.hooks[hk] = true
        M.add_relation(s, actor.id, target.id, -12)
        if target.fid == fid then
          target.loyal = math.min(100, (target.loyal or 60) + 12)
        end
        log(s, string.format("[암투] %s, %s의 약점을 확보!", actor.def.name, target.def.name), "event")
        return ok(string.format("%s의 약점 확보 완료", target.def.name))
      else
        if rnd(s) < detect_p then
          M.add_relation(s, actor.id, target.id, -25)
          return err("협박 실패 및 발각 — 관계 하락")
        end
        return err("약점 파악 실패")
      end

    elseif kind == "bribe" then
      if f.gold < 300 then return err("금 부족(300)") end
      if target.fid == fid then return err("이미 아군 장수입니다") end
      f.gold = f.gold - 300
      if rnd(s) < succ_p then
        local tfid = target.fid
        local is_ruler = tfid and s.factions[tfid] and (s.factions[tfid].ruler == target.id)
        if is_ruler then
          f.gold = f.gold + 150
          M.add_relation(s, actor.id, target.id, 10)
          return ok("군주 매수 불가 — 회유로 관계 +10")
        end
        target.loyal = math.max(10, (target.loyal or 60) - 20)
        if target.loyal <= 45 or s.hooks[hk] then
          target.fid = fid; target.city = f.cap; target.loyal = 65; target.post = nil
          s.hooks[hk] = nil
          log(s, string.format("[암투] %s, 매수에 응해 %s로 이탈!", target.def.name, f.name), "event")
          return ok(string.format("매수·이탈 성공! %s 합류", target.def.name))
        end
        log(s, string.format("[암투] %s 매수 공작 — 충성도 -20", target.def.name), "event")
        return ok(string.format("%s 충성도 하락 (-20, 현재 %d)", target.def.name, target.loyal))
      else
        if rnd(s) < detect_p then
          M.add_relation(s, actor.id, target.id, -20)
          return err("매수 발각 — 관계 하락")
        end
        return err("매수 거절")
      end
    end
    return err("알 수 없는 암투: " .. tostring(kind))

  elseif t == "adopt" then
    local p = off(s, cmd.parent)
    local ch = off(s, cmd.child)
    if not p or not ch or p.status ~= "alive" or ch.status ~= "alive" or p.id == ch.id then
      return err("입양 대상이 유효하지 않습니다")
    end
    ch.adopted_of = p.id
    M.set_relation_type(s, p.id, ch.id, "parent_child", "양부자")
    M.add_relation(s, p.id, ch.id, 30)
    log(s, string.format("[세습] %s, %s를 양자로 들임", p.def.name, ch.def.name), "event")
    return ok(string.format("%s 입양 완료", ch.def.name))

  elseif t == "reward" then
    local o = off(s, cmd.officer)
    if not o or o.fid ~= fid then return err("아군 장수 아님") end
    if f.gold < 300 then return err("금 부족(300)") end
    f.gold = f.gold - 300; o.loyal = math.min(100, o.loyal + 18)
    o.resent = math.max(0, (o.resent or 0) - 8)
    f.popularity = math.min(100, (f.popularity or 50) + 1)
    return ok("포상 — 충성+18")

  elseif t == "appoint" then
    -- M13/MC7: Faction post appointment with court office modifiers (군사/장사/태부/대장군/승상)
    local o = off(s, cmd.officer)
    if not o or o.status ~= "alive" or o.fid ~= fid then return err("아군 장수가 아닙니다") end
    if f.gold < 100 then return err("금 부족(100)") end
    local raw_post = cmd.post or (((o.def and o.def.war or 0) >= (o.def and o.def.int or 0)) and "대장군" or "승상")
    local post = COURT_OFFICE_ALIAS[raw_post] or raw_post
    f.gold = f.gold - 100
    o.post = post
    o.loyal = math.min(100, o.loyal + 10)
    o.resent = math.max(0, (o.resent or 0) - 25)
    f.popularity = math.min(100, (f.popularity or 50) + 2)
    -- Boost the officer's aligned court faction mood slightly
    local cf = ensure_court_factions(f)
    local o_fk = M.officer_court_faction(o)
    if cf and cf[o_fk] then
      cf[o_fk].mood = math.min(100, (cf[o_fk].mood or 50) + 6)
    end
    local upset = 0
    for _, rv in ipairs(s.officers) do
      if rv.status == "alive" and rv.fid == fid and rv.id ~= o.id and rv.id ~= f.ruler and not rv.post then
        local r_amb = (rv.traits and rv.traits.ambition) or 6
        if r_amb >= 8 then
          rv.resent = math.min(100, (rv.resent or 0) + 12)
          upset = upset + 1
        end
      end
    end
    log(s, string.format("[파벌] %s, %s 임명 (반발 %d명)", o.def.name, post, upset), "event")
    return ok(string.format("%s 임명 완료 (충성+10, 타 야심가 반발 %d명)", post, upset))

  elseif t == "faction_demand" then
    -- MC7: Accept or reject a court faction's demand
    local fk = cmd.faction_key
    local dec = cmd.decision or "accept"
    local cf = ensure_court_factions(f)
    local fdef = COURT_FACTIONS[fk]
    if not fdef or not cf or not cf[fk] then
      return err("알 수 없는 파벌: " .. tostring(fk))
    end
    local st = cf[fk]
    local opp = cf[fdef.opp]
    if dec == "accept" then
      st.mood = math.min(100, (st.mood or 50) + 20)
      if opp then opp.mood = math.max(0, (opp.mood or 50) - 10) end
      f.popularity = math.min(100, (f.popularity or 50) + 3)
      f.civil_war_risk = math.max(0, (f.civil_war_risk or 0) - 10)
      if fk == "war" then
        for _, c in ipairs(M.cities_of(s, fid)) do c.morale = math.min(100, (c.morale or 60) + 5) end
      elseif fk == "peace" then
        f.wear = math.max(0, (f.wear or 0) - 1)
      elseif fk == "restore_han" then
        f.legitimacy = math.min(100, (f.legitimacy or 60) + 4)
      elseif fk == "pro_cao" then
        f.gold = f.gold + 150
      end
      log(s, string.format("[조정] %s 요구 수용 (만족 %d)", fdef.label, st.mood), "event")
      return ok(string.format("%s 요구 수용 (만족 %d)", fdef.label, st.mood))
    else
      st.mood = math.max(0, (st.mood or 50) - 22)
      f.popularity = math.max(-20, (f.popularity or 50) - 6)
      f.legitimacy = math.max(10, (f.legitimacy or 60) - 4)
      local risk_add = (st.mood <= 15) and 25 or 10
      f.civil_war_risk = math.min(100, (f.civil_war_risk or 0) + risk_add)
      local extra = ""
      if st.mood <= 15 then
        for _, o in ipairs(s.officers) do
          if o.status == "alive" and o.fid == fid and o.id ~= f.ruler and M.officer_court_faction(o) == fk then
            o.resent = math.min(100, (o.resent or 0) + 15)
            o.loyal = math.max(10, (o.loyal or 60) - 6)
          end
        end
        extra = " · 내전 위험 급상승!"
      end
      log(s, string.format("[조정] %s 요구 거부 — 명망 하락 (내전위험 %d%%)%s", fdef.label, f.civil_war_risk, extra), "warn")
      return ok(string.format("%s 요구 거부 (내전위험 %d%%)%s", fdef.label, f.civil_war_risk, extra))
    end

  elseif t == "delegate" then
    -- M10: ROTK-3 style domestic delegation with officer trait & dialogue response
    local c = s.cities[cmd.city]
    if not c or c.fid ~= fid then return err("내 영토 아님") end
    if c.used and fid == s.player_fid then return err("도시는 이미 행동함") end
    local o = cmd.officer and off(s, cmd.officer)
    if not o or o.fid ~= fid or o.status ~= "alive" then return err("담당 장수를 선택하세요") end
    local task = cmd.task or "farm"
    local dmod = s.def and s.def.dialogues
    local season_cur = SEASONS[math.floor((s.month - 1) / 3) + 1]
    local speech = dmod and dmod.pick_line and dmod.pick_line(o.id, task, function() return rnd(s) end, o.traits, { season = season_cur, at_war = (f.wars and next(f.wars) ~= nil) }) or nil
    local tr = o.traits or {}
    local rel_mult = city_relation_mult(s, cmd.city, o.id)
    local res_tbl
    if task == "farm" then
      if f.gold < 150 then return err("금 부족(150)") end
      local gain = (4 + (o.def.pol or 45) / 20 + (tr.benevolence or 6) * 0.25) * (1.15 - c.farm / 130) * rel_mult
      c.farm = math.min(100, c.farm + gain)
      f.gold = f.gold - 150; c.used = true; o.loyal = math.min(100, o.loyal + 2)
      res_tbl = ok(string.format("%s 농업 위임 → +%.1f (현재 %d)", o.def.name, gain, math.floor(c.farm)))
    elseif task == "trade" then
      if f.gold < 150 then return err("금 부족(150)") end
      local gain = (4 + (o.def.int or 45) / 20 + (tr.cunning or 6) * 0.25) * (1.15 - c.trade / 130) * rel_mult
      c.trade = math.min(100, c.trade + gain)
      f.gold = f.gold - 150; c.used = true; o.loyal = math.min(100, o.loyal + 2)
      res_tbl = ok(string.format("%s 상업 위임 → +%.1f (현재 %d)", o.def.name, gain, math.floor(c.trade)))
    elseif task == "fortify" then
      if f.gold < 150 then return err("금 부족(150)") end
      local gain = (4 + (o.def.ldr or 45) / 20 + (tr.caution or 6) * 0.25) * (1.15 - c.defi / 130) * rel_mult
      c.defi = math.min(100, c.defi + gain)
      f.gold = f.gold - 150; c.used = true; o.loyal = math.min(100, o.loyal + 2)
      res_tbl = ok(string.format("%s 치안/축성 위임 → +%.1f (현재 %d)", o.def.name, gain, math.floor(c.defi)))
    elseif task == "recruit" then
      if f.gold < 250 then return err("금 부족(250)") end
      local b_mult = (c.buildings and c.buildings.barracks) and 1.15 or 1.0
      local leg_mult = 0.85 + ((f.legitimacy or 60) / 100) * 0.30
      local add = math.floor((300 + (o.def.chr or 50) * 4 + (tr.valour or 6) * 18 + ri(s, 0, 120)) * b_mult * leg_mult)
      local cap = DEF.cities[cmd.city].pop * 500
      c.troops = math.min(cap, c.troops + add)
      f.gold = f.gold - 250; c.used = true
      res_tbl = ok(string.format("%s 병영 위임 → 징병 +%d", o.def.name, add))
    elseif task == "search" then
      c.used = true
      local pool = {}
      for _, cand in ipairs(s.officers) do
        if cand.status == "alive" and not cand.fid then pool[#pool + 1] = cand end
      end
      local chance = 0.22 + (o.def.chr or 50) / 300 + ((f.legitimacy or 60) / 400) + ((tr.romantic or 6) * 0.01)
      if #pool > 0 and rnd(s) < chance then
        local found = pick(s, pool)
        found.fid = fid; found.city = cmd.city; found.loyal = 68
        log(s, string.format("%s, %s를 등용!", o.def.name, found.def.name), "event")
        res_tbl = ok(string.format("인재 수색 성공! %s 등용", found.def.name))
      else
        res_tbl = ok(string.format("%s 인재 수색 완료 (발견 없음)", o.def.name))
      end
    else
      return err("알 수 없는 위임 업무: " .. tostring(task))
    end
    res_tbl.speech = speech
    res_tbl.officer = o.id
    if speech then
      log(s, string.format("%s: \"%s\"", o.def.name, speech), "info")
    end
    return res_tbl

  elseif t == "build" then
    -- M11: EU4/Victoria-style city building tree
    local c = s.cities[cmd.city]
    if not c or c.fid ~= fid then return err("내 영토 아님") end
    local bkey = cmd.building
    local cost = BUILDING_COST[bkey]
    if not cost then return err("알 수 없는 건물: " .. tostring(bkey)) end
    c.buildings = c.buildings or {}
    if c.buildings[bkey] then return err(BUILDING_LABEL[bkey] .. " 이미 건설됨") end
    if f.gold < cost then return err(string.format("금 부족(%d)", cost)) end
    if (c.dev_pts or 0) < 10 then return err("개발 포인트 부족(10)") end
    f.gold = f.gold - cost
    c.dev_pts = c.dev_pts - 10
    c.buildings[bkey] = true
    if bkey == "shrine" then
      f.legitimacy = math.min(100, (f.legitimacy or 60) + 4)
    elseif bkey == "civil" then
      c.farm = math.min(100, c.farm + 6)
      c.trade = math.min(100, c.trade + 6)
      c.defi = math.min(100, c.defi + 6)
    end
    log(s, string.format("%s에 %s 건설", DEF.cities[cmd.city].name, BUILDING_LABEL[bkey]), "event")
    return ok(BUILDING_LABEL[bkey] .. " 건설 완료")

  elseif t == "fate" then   -- captive fate: recruit / release / execute
    local o = off(s, cmd.officer)
    if not o or o.status ~= "captive" or o.captor ~= fid then return err("포로가 아님") end
    if cmd.fate == "recruit" then
      local ruler = off(s, f.ruler)
      local ben = (ruler and ruler.traits and ruler.traits.benevolence) or 6
      local rel = ruler and M.get_relation(s, ruler.id, o.id) or 0
      local leg = f.legitimacy or 60
      local chance = (ruler and ruler.def.chr or 60)/120 + (ben - 6)*0.03 + (leg - 60)*0.004 + (rel / 250) + 0.12
      if rnd(s) < chance then
        o.status = "alive"; o.fid = fid; o.captor = nil; o.loyal = 62; o.city = f.cap
        if ruler then M.add_relation(s, ruler.id, o.id, 15) end
        local line = (ben >= 9) and "주공의 인덕에 감복하여 칼을 바치겠습니다!" or "승패는 병가지상사이니 이제 주공을 따르겠소."
        log(s, string.format("%s 등용 — \"%s\"", o.def.name, line), "event")
        local r = ok("등용 성공 — " .. line)
        r.persuade_line = line
        return r
      end
      -- M11/v0.9.4: High ambition may die; high cunning may escape captivity on rejection
      local oa = (o.traits and o.traits.ambition) or 6
      local oc = (o.traits and o.traits.cunning) or 6
      if oa >= 10 and rnd(s) < 0.25 then
        o.status = "dead"; o.captor = nil
        log(s, o.def.name .. ", 절개를 지켜 자결", "warn")
        return err("등용 거절 — 자결")
      elseif oc >= 8 and rnd(s) < 0.30 then
        o.status = "alive"; o.captor = nil
        local home_f = o.orig_fid and s.factions[o.orig_fid]
        if home_f and not home_f.dead then
          o.fid = o.orig_fid; o.city = home_f.cap; o.loyal = 65
        else
          o.fid = nil; o.city = nil; o.loyal = 55
        end
        o.orig_fid = nil
        log(s, o.def.name .. ", 감시망을 뚫고 탈주!", "warn")
        return err("등용 거절 — 탈주")
      end
      local rej = err("등용 거절 — \"내 뜻은 꺾을 수 없소!\"")
      rej.persuade_line = "내 뜻은 꺾을 수 없소!"
      return rej
    elseif cmd.fate == "release" then
      o.status = "alive"; o.fid = o.orig_fid; o.orig_fid = nil; o.captor = nil; o.city = nil; o.loyal = 55
      if o.fid then -- send home
        local fc = s.factions[o.fid]
        o.city = fc and fc.cap
        if not (o.city and s.cities[o.city] and s.cities[o.city].fid == o.fid) then o.city = nil end
      end
      return ok("송환")
    elseif cmd.fate == "execute" then
      o.status = "dead"; o.captor = nil
      log(s, o.def.name .. " 처형 — 타 세력 충성 하락", "event")
      local ruler_id = f.ruler
      -- MC1: executing an officer angers their sworn brothers, kin, friends, and spouse
      for _, rel in ipairs(M.relations_of(s, o.id)) do
        local kin_or_bond = false
        for _, rt in ipairs(rel.types) do
          if rt == "sworn_brother" or rt == "parent_child" or rt == "sibling" or rt == "spouse" or rt == "friend" then
            kin_or_bond = true; break
          end
        end
        if kin_or_bond and ruler_id and rel.other ~= ruler_id then
          local drop = (rel.score >= 75) and -45 or -25
          M.add_relation(s, ruler_id, rel.other, drop)
          if drop <= -45 then M.set_relation_type(s, ruler_id, rel.other, "nemesis", "처형의 원한") end
        end
      end
      for _, x in ipairs(s.officers) do
        if x.status == "alive" and x.fid ~= fid and x.fid then x.loyal = x.loyal + 2 end
      end
      for _, x in ipairs(s.officers) do
        if x.status == "alive" and x.fid == fid then x.loyal = math.max(30, x.loyal - 3) end
      end
      return ok("처형")
    end
    return err("unknown fate")
  end
  return err("unknown command: " .. tostring(t))
end

-- --------------------------------------------------------------- AI -------
local AI_PROFILE = {
  aggressive = { a=1.25, d=0.8, expand=0.75 },
  warlord    = { a=1.10, d=0.9, expand=0.7 },
  noble      = { a=0.95, d=1.1, expand=0.8 },
  passive    = { a=0.65, d=1.3, expand=0.9 },
  idle       = { a=0.45, d=1.2, expand=1.0 },
  han_court  = { a=0.60, d=1.5, expand=1.0 },
}

local function ai_one(s, fid)
  local f = s.factions[fid]
  if f.dead then return end
  local prof = AI_PROFILE[f.ai] or AI_PROFILE.warlord
  local mine = M.cities_of(s, fid)
  if #mine == 0 then return end

  -- development & recruitment
  table.sort(mine, function(a, b) return a.troops < b.troops end)
  for i, c in ipairs(mine) do
    if f.gold > 1200 then
      local want_farm = c.farm < c.trade and "devfarm" or "devtrade"
      if rnd(s) < prof.expand then
        M.command(s, { type = rnd(s) < 0.5 and want_farm or "fortify", city = c.id,
                       officer = (M.best(s, c.id, "pol") or {id=nil}).id, fid = fid })
      else
        M.command(s, { type = "recruit", city = c.id, officer = (M.best(s, c.id, "chr") or {}).id, fid = fid })
      end
    end
  end
  -- border defense & offense
  for _, c in ipairs(mine) do
    local foes = {}
    for _, n in ipairs(DEF.cities[c.id].adj) do
      local nc = s.cities[n]
      if nc.fid and nc.fid ~= fid and (not f.allies[nc.fid]) then
        foes[#foes+1] = { c = nc, id = n, fid2 = nc.fid }
      end
    end
    if c.troops > 8000 and rnd(s) < 0.6 then  -- reinforce weakest own border
      local weakest
      for _, n in ipairs(DEF.cities[c.id].adj) do
        local nc = s.cities[n]
        if nc.fid == fid and (#foes > 0) and (not weakest or nc.troops < weakest.troops) then weakest = nc end
      end
      if weakest and c.troops >= weakest.troops * 1.8 and c.troops - weakest.troops > 6000 then
        M.command(s, { type = "move", from = c.id, to = weakest.id, troops = c.troops - 6000, fid = fid })
      end
    end
    if #foes > 0 and not f.allies[fid] then
      table.sort(foes, function(x, y) return x.c.troops + x.c.defi*180 < y.c.troops + y.c.defi*180 end)
      local tgt = foes[1]
      local enemy_super = 0
      for _, oc in ipairs(M.cities_of(s, tgt.fid2)) do enemy_super = math.max(enemy_super, oc.troops) end
      local at_war = f.wars[tgt.fid2]
      local threshold = at_war and 1.25 or (1.55 / prof.a)
      if c.troops > tgt.c.troops * threshold and c.troops >= 8000 and rnd(s) < prof.a and c.troops >= enemy_super*0.8 then
        local lead = M.best(s, c.id, "war") or M.best(s, c.id, "ldr")
        M.command(s, { type = "attack", from = c.id, to = tgt.id, lead = lead and lead.id, fid = fid })
      end
    end
  end
  -- M11 AI: invest dev points in buildings when rich
  for _, c in ipairs(mine) do
    if f.gold > 1400 and (c.dev_pts or 0) >= 10 and c.buildings then
      for _, bkey in ipairs({ "market", "barracks", "hospital", "shrine" }) do
        if not c.buildings[bkey] and f.gold >= BUILDING_COST[bkey] + 600 then
          M.command(s, { type = "build", city = c.id, building = bkey, fid = fid })
          break
        end
      end
    end
  end
  -- M11 AI: handle captives
  for _, o in ipairs(s.officers) do
    if o.status == "captive" and o.captor == fid then
      M.command(s, { type = "fate", officer = o.id, fate = (rnd(s) < 0.75) and "recruit" or "release", fid = fid })
    end
  end
  -- loyalty rescue
  for _, o in ipairs(s.officers) do
    if o.status == "alive" and o.fid == fid and o.loyal < 45 and f.gold >= 300 then
      M.command(s, { type = "reward", officer = o.id, fid = fid })
    end
  end
  -- truce when multi-front
  local fronts = 0
  for w in pairs(f.wars) do if not s.factions[w].dead then fronts = fronts + 1 end end
  if fronts >= 2 and f.wear > 3 then
    for w in pairs(f.wars) do
      if rnd(s) < 0.4 then M.command(s, { type = "diplomacy", action = "truce", target = w, fid = fid }) end
      break
    end
  end
end

-- ---------------------------------------------------------- turn tick -----
local function season_of(month) return SEASONS[math.floor((month - 1) / 3) + 1] end

local function economy(s)
  for fid, f in pairs(s.factions) do
    if not f.dead then
      local inc, upk = 0, 0
      local has_shrine = false
      for _, c in ipairs(M.cities_of(s, fid)) do
        local d = DEF.cities[c.id]
        local m = season_of(s.month)
        local mult = m == "가을" and 1.15 or m == "겨울" and 0.85 or 1.0
        local blds = c.buildings or {}
        local mkt_bonus = blds.market and 35 or 0
        local civ_bonus = blds.civil and 1 or 0
        inc = inc + (c.farm*2.6 + c.trade*3.0 + d.pop*0.4) * mult * (0.9 + c.morale/300) + mkt_bonus
        upk = upk + c.troops * 0.006
        c.morale = math.min(100, c.morale + 1 + (blds.hospital and 2 or 0) + (blds.shrine and 1 or 0))
        c.dev_pts = math.min(200, (c.dev_pts or 0) + 4 + civ_bonus)
        if blds.shrine then has_shrine = true end
      end
      -- M11 legitimacy drift + MC7 court office modifiers
      local cmods = M.court_modifiers(s, fid)
      local emp_bonus = (s.cities.luoyang and s.cities.luoyang.fid == fid) and 1 or 0
      f.legitimacy = math.max(10, math.min(100, (f.legitimacy or 60) + emp_bonus + (has_shrine and 1 or 0) + cmods.leg_drift))
      -- M13 popularity drift & opposition plot event when popularity <= 0
      local my_cities = M.cities_of(s, fid)
      local morale_sum = 0
      for _, c in ipairs(my_cities) do morale_sum = morale_sum + (c.morale or 60) end
      local avg_morale = (#my_cities > 0) and (morale_sum / #my_cities) or 60
      local pop_drift = cmods.pop_drift
      if avg_morale >= 80 or has_shrine then pop_drift = pop_drift + 1 end
      if avg_morale < 40 then pop_drift = pop_drift - 2 end
      if (f.wear or 0) >= 4 then pop_drift = pop_drift - 1 end
      f.popularity = math.max(-20, math.min(100, (f.popularity or 50) + pop_drift))
      f.gold = math.floor(f.gold + inc * cmods.income_mult - upk)
      if f.gold < 0 then
        for _, c in ipairs(my_cities) do
          c.troops = math.floor(c.troops * 0.92)
        end
        f.gold = 0
        f.popularity = math.max(-20, (f.popularity or 50) - 8)
        log(s, f.name .. "세력, 녹을 못 주어 병사가 이탈", "warn")
      end
      if (f.activity_cd or 0) > 0 then f.activity_cd = f.activity_cd - 1 end
      if (f.plot_cd or 0) > 0 then
        f.plot_cd = f.plot_cd - 1
      elseif (f.popularity or 50) <= 0 then
        f.plot_cd = 2
        f.legitimacy = math.max(10, (f.legitimacy or 60) - 3)
        local target_o = nil
        for _, o in ipairs(s.officers) do
          if o.status == "alive" and o.fid == fid and o.id ~= f.ruler then
            local oa = (o.traits and o.traits.ambition) or 6
            if not target_o or oa > ((target_o.traits and target_o.traits.ambition) or 6) then
              target_o = o
            end
          end
        end
        if target_o then
          target_o.loyal = math.max(10, target_o.loyal - 6)
          target_o.resent = math.min(100, (target_o.resent or 0) + 10)
          log(s, string.format("[음모] %s세력 인기 추락 — %s 등 반대파 준동(충성-6)", f.name, target_o.def.name), "warn")
        else
          log(s, string.format("[음모] %s세력 인기 추락 — 반대파 유언비어 확산", f.name), "warn")
        end
      end
      -- MC2: ambitious & disloyal regent erodes legitimacy and popularity
      if f.regent then
        local reg = off(s, f.regent)
        if not reg or reg.status ~= "alive" or reg.fid ~= fid then
          f.regent = nil
        else
          local r_amb = (reg.traits and reg.traits.ambition) or 6
          if r_amb >= 10 and (reg.loyal or 60) < 65 then
            f.legitimacy = math.max(10, (f.legitimacy or 60) - 2)
            f.popularity = math.max(-20, (f.popularity or 50) - 2)
            log(s, string.format("[섭정] %s, 권세를 전횡하여 정통성 하락", reg.def.name), "warn")
          end
          local ruler_o = f.ruler and off(s, f.ruler)
          if ruler_o and M.officer_age(s, ruler_o) >= 18 and not (ruler_o.wound and ruler_o.wound > 0) then
            f.regent = nil
            log(s, string.format("[섭정] %s 친정 개시 (%s 섭정 종료)", ruler_o.def.name, reg.def.name), "event")
          end
        end
      end
      -- MC4: gentle stress decay when stable, stress rise during crisis
      local r_obj = f.ruler and off(s, f.ruler)
      if r_obj and r_obj.status == "alive" then
        if (f.popularity or 50) <= 0 then
          M.add_stress(s, r_obj, 5, "국정 불안")
        elseif (r_obj.stress or 0) > 0 and not (f.wars and next(f.wars) ~= nil) then
          r_obj.stress = math.max(0, (r_obj.stress or 0) - 2)
        end
      end
      for _, c in ipairs(my_cities) do c.used = false end
    end
  end
end

local function loyalty_tick(s)
  for _, o in ipairs(s.officers) do
    if o.status == "alive" and o.fid then
      local f = s.factions[o.fid]
      local ruler = f and off(s, f.ruler)
      local ruler_ben = (ruler and ruler.traits and ruler.traits.benevolence) or 6
      local ruler_amb = (ruler and ruler.traits and ruler.traits.ambition) or 6
      local o_amb = (o.traits and o.traits.ambition) or 6
      local o_cau = (o.traits and o.traits.caution) or 6
      local drift = ri(s, -2, 1) + (ruler and math.floor((ruler.def.chr - 60)/25) or 0)
      -- M7 trait effect: ambitious vassal under high-ambition/low-benevolence ruler drifts down
      if ruler_amb >= 10 and ruler_ben <= 5 and o_amb >= 8 then
        drift = drift - 1
      elseif ruler_ben >= 10 then
        drift = drift + 1
      end
      if s.player_fid == o.fid then drift = drift + 1 end
      -- MC1: relation-based loyalty drift with ruler
      if ruler then
        drift = drift + M.relation_loyalty_mod(s, o, ruler.id)
      end
      if f then
        drift = drift + (M.court_modifiers(s, o.fid).loyal_drift or 0)
      end
      o.loyal = math.max(10, math.min(100, o.loyal + drift))
      -- M13 faction resentment: unposted ambitious officers grow resentful
      if o.id ~= f.ruler and not o.post and o_amb >= 8 then
        o.resent = math.min(100, (o.resent or 0) + (((f.popularity or 50) < 50) and 2 or 1))
      end
      -- M7 trait effect + MC1 relation defection modifier
      local defect_p = 0.30 - ((o_cau - 6) * 0.03) + (ruler and M.relation_defect_mod(s, o, ruler.id) or 0)
      if defect_p < 0.04 then defect_p = 0.04 elseif defect_p > 0.75 then defect_p = 0.75 end
      local resent_defect = ((o.resent or 0) >= 60 and o_amb >= 8 and o.id ~= f.ruler)
      if (o.loyal <= 35 and rnd(s) < defect_p) or (resent_defect and rnd(s) < 0.35) then
        local best_fid
        for fid2, f2 in pairs(s.factions) do
          if fid2 ~= o.fid and not f2.dead and (not best_fid or f2.gold > s.factions[best_fid].gold) then best_fid = fid2 end
        end
        if best_fid then
          if resent_defect then
            log(s, string.format("[파벌] %s, 관직 반발로 %s에 망명", o.def.name, s.factions[best_fid].name), "warn")
          else
            log(s, string.format("%s, %s로 이탈", o.def.name, s.factions[best_fid].name), "warn")
          end
          o.fid = best_fid; o.city = s.factions[best_fid].cap; o.loyal = 60; o.resent = 0; o.post = nil
        end
      end
    end
  end
end

local function deaths_tick(s)
  for _, o in ipairs(s.officers) do
    if o.wound and o.wound > 0 then
      o.wound = o.wound - 1
      if o.wound == 0 then log(s, o.def.name .. ", 부상 회복", "info") end
    end
  end
  for _, o in ipairs(s.officers) do
    if o.status == "alive" then
      local d = o.def
      if d.died and d.died > 0 and s.year >= d.died then
        o.status = "dead"; o.city = nil
        log(s, string.format("%s 병사 (향년 %d세)", d.name, s.year - (d.born or s.year)), "event")
        if o.fid and s.factions[o.fid] and s.factions[o.fid].ruler == o.id then
          M.resolve_succession(s, o.fid)
        end
      elseif (d.born or 0) > 0 and s.year - d.born > 68 and rnd(s) < 0.06 then
        o.status = "dead"; o.city = nil
        log(s, string.format("%s, 노환으로 별세", d.name), "event")
        if o.fid and s.factions[o.fid] and s.factions[o.fid].ruler == o.id then
          M.resolve_succession(s, o.fid)
        end
      end
    elseif o.status == "captive" then
      if rnd(s) < 0.03 then o.status = "dead"; log(s, o.def.name .. ", 옥사", "warn") end
    end
  end
end

local function wanderer_tick(s)
  if rnd(s) > 0.10 then return end
  local pool = {}
  for _, o in ipairs(s.officers) do
    if o.status == "alive" and not o.fid then pool[#pool+1] = o end
  end
  if #pool == 0 then return end
  local o = pick(s, pool)
  local cands = {}
  for fid, f in pairs(s.factions) do
    if not f.dead then cands[#cands+1] = fid end
  end
  if #cands == 0 then return end
  local fid = pick(s, cands)
  o.fid = fid; o.city = s.factions[fid].cap; o.loyal = 65
  log(s, string.format("유랑 객장 %s, %s에 출사", o.def.name, s.factions[fid].name), "event")
end

local function find_event_by_id(s, eid)
  local evs = (s and s.def and s.def.events) or (DEF and DEF.events) or {}
  for _, ev in ipairs(evs) do
    if ev.id == eid then return ev end
  end
  return nil
end

-- MC3: Evaluate CK3-style option requirement -> (ok, reason)
function M.eval_requirement(s, req, actor)
  if not req then return true, nil end
  local reasons = {}
  local f = s and s.factions and s.factions[s.player_fid]
  if not actor and f and f.ruler then actor = off(s, f.ruler) end
  if req.min_gold and f and (f.gold or 0) < req.min_gold then
    reasons[#reasons + 1] = string.format("금 %d 이상", req.min_gold)
  end
  if req.min_legitimacy and f and (f.legitimacy or 60) < req.min_legitimacy then
    reasons[#reasons + 1] = string.format("정통성 %d 이상", req.min_legitimacy)
  end
  if req.min_popularity and f and (f.popularity or 50) < req.min_popularity then
    reasons[#reasons + 1] = string.format("인기 %d 이상", req.min_popularity)
  end
  if req.min_trait then
    local mt = req.min_trait
    local target = (mt.officer and off(s, mt.officer)) or actor
    local tr = target and target.traits
    local cur = tr and (tonumber(tr[mt.axis]) or 0) or 0
    if cur < (tonumber(mt.val) or 0) then
      local lbl = (s.def and s.def.traits and s.def.traits.LABELS and s.def.traits.LABELS[mt.axis]) or mt.axis
      reasons[#reasons + 1] = string.format("%s %d 이상", lbl, mt.val)
    end
  end
  if req.relation then
    local r = req.relation
    local sc = M.get_relation(s, r.a, r.b)
    if r.min and sc < r.min then reasons[#reasons + 1] = string.format("관계 %+d 이상", r.min) end
    if r.max and sc > r.max then reasons[#reasons + 1] = string.format("관계 %+d 이하", r.max) end
  end
  if req.fn and not req.fn(s, M, actor) then
    reasons[#reasons + 1] = req.reason or "조건 미달"
  end
  if #reasons > 0 then
    return false, req.reason or table.concat(reasons, ", ")
  end
  return true, nil
end

-- MC3: Evaluate CK3-style trigger table or function
function M.eval_trigger(s, trig, ctx)
  if trig == nil then return true end
  if type(trig) == "function" then return trig(s, M, ctx) and true or false end
  if type(trig) ~= "table" then return true end
  if trig.min_year and s.year < trig.min_year then return false end
  if trig.max_year and s.year > trig.max_year then return false end
  if trig.player_fid and s.player_fid ~= trig.player_fid then return false end
  if trig.alive then
    for _, oid in ipairs(trig.alive) do
      local o = off(s, oid)
      if not o or o.status ~= "alive" then return false end
    end
  end
  if trig.min_trait then
    local mt = trig.min_trait
    local o = mt.officer and off(s, mt.officer) or (s.factions[s.player_fid] and off(s, s.factions[s.player_fid].ruler))
    local cur = (o and o.traits and tonumber(o.traits[mt.axis])) or 0
    if cur < (tonumber(mt.val) or 0) then return false end
  end
  if trig.relation then
    local r = trig.relation
    local sc = M.get_relation(s, r.a, r.b)
    if r.min and sc < r.min then return false end
    if r.max and sc > r.max then return false end
  end
  if trig.fn and not trig.fn(s, M, ctx) then return false end
  return true
end

local function apply_event_effect_table(s, eff)
  if type(eff) ~= "table" then return end
  local f = s.factions[s.player_fid]
  if f and not f.dead then
    if eff.gold then f.gold = math.max(0, f.gold + eff.gold) end
    if eff.legitimacy then f.legitimacy = math.max(10, math.min(100, (f.legitimacy or 60) + eff.legitimacy)) end
    if eff.popularity then f.popularity = math.max(-20, math.min(100, (f.popularity or 50) + eff.popularity)) end
    if eff.heir then
      local ho = off(s, eff.heir)
      if ho and ho.status == "alive" and ho.fid == s.player_fid then f.heir = eff.heir end
    end
    local cities = M.cities_of(s, s.player_fid)
    local c = cities[1]
    if c then
      if eff.troops then c.troops = math.max(100, c.troops + eff.troops) end
      if eff.morale then c.morale = math.max(10, math.min(100, c.morale + eff.morale)) end
      if eff.farm then c.farm = math.max(1, math.min(100, c.farm + eff.farm)) end
      if eff.trade then c.trade = math.max(1, math.min(100, c.trade + eff.trade)) end
      if eff.defi then c.defi = math.max(1, math.min(100, c.defi + eff.defi)) end
    end
    if eff.loyal then
      for _, o in ipairs(s.officers) do
        if o.status == "alive" and o.fid == s.player_fid then
          o.loyal = math.max(10, math.min(100, o.loyal + eff.loyal))
        end
      end
    end
    local ruler = f.ruler and off(s, f.ruler)
    if ruler and ruler.traits then
      for _, ax in ipairs({ "ambition", "valour", "cunning", "benevolence", "romantic", "caution" }) do
        if eff[ax] then
          ruler.traits[ax] = math.max(1, math.min(12, (ruler.traits[ax] or 6) + eff[ax]))
        end
      end
    end
  end
  if eff.relations then
    for _, rel in ipairs(eff.relations) do
      if rel.a and rel.b then
        if rel.delta then M.add_relation(s, rel.a, rel.b, rel.delta) end
        if rel.type then M.set_relation_type(s, rel.a, rel.b, rel.type, rel.note) end
      end
    end
  end
end

-- MC3: Open a CK3 event in the existing pending_dialogue modal
function M.open_event(s, ev, ctx)
  if not s or not ev then return nil end
  if ev.immediate then ev.immediate(s, M, ctx) end
  local lines = ev.lines
  if not lines or #lines == 0 then
    lines = { { who = (ev.who and ev.who[1]) or nil, mood = "solemn", text = ev.text or ev.title or "" } }
  end
  local choices = nil
  if ev.options and #ev.options > 0 then
    choices = {}
    for i, opt in ipairs(ev.options) do
      choices[i] = {
        text = opt.text,
        requirement = opt.requirement,
        cond = opt.cond,
        tags = opt.tags,
        effect = opt.effect,
        next = opt.next,
        next_delay = opt.next_delay,
      }
    end
  end
  s.pending_dialogue = {
    id = ev.id,
    event_id = ev.id,
    is_event = true,
    category = ev.category or "event",
    title = ev.title or "이벤트",
    year = ev.year or s.year,
    who = ev.who or {},
    lines = lines,
    choices = choices,
    effects = ev.effect,
    line_idx = 1,
    choice_idx = 1,
  }
  return s.pending_dialogue
end

function M.events_apply(s)
  local evs = (s.def and s.def.events) or (DEF and DEF.events) or {}
  local fired = s.fired_events
  s.event_queue = s.event_queue or {}

  -- Process queued delayed follow-up events first
  if not s.pending_dialogue and #s.event_queue > 0 then
    for i = 1, #s.event_queue do
      local q = s.event_queue[i]
      if (q.due_turn or 0) <= (s.turn or 1) then
        table.remove(s.event_queue, i)
        local qev = find_event_by_id(s, q.id)
        if qev then
          fired[qev.id] = true
          M.open_event(s, qev, q.ctx)
          break
        end
      end
    end
  end

  local interactive_cands = {}
  for _, ev in ipairs(evs) do
    local once = (ev.once ~= false)
    local can_repeat = not once or not fired[ev.id]
    if can_repeat and not ev.chain_only then
      if ev.options and #ev.options > 0 then
        -- MC3 interactive event with trigger/mtth/weight
        if not s.pending_dialogue and M.eval_trigger(s, ev.trigger) and (not ev.cond or ev.cond(s, M)) then
          local mtth_m = (type(ev.mtth) == "table" and ev.mtth.months) or (type(ev.mtth) == "number" and ev.mtth) or nil
          local pass_mtth = true
          if mtth_m and mtth_m > 0 then
            local p = 1.0 - (0.5 ^ (3.0 / mtth_m))
            pass_mtth = (rnd(s) < p)
          end
          if pass_mtth then
            local w = (type(ev.weight) == "function") and ev.weight(s, M) or (ev.weight or 100)
            if w > 0 then
              interactive_cands[#interactive_cands + 1] = { ev = ev, w = w }
            end
          end
        end
      else
        -- Legacy historical event (100% backward compatible)
        if ev.year and s.year * 12 + s.month >= ev.year * 12 + (ev.month or 1) then
          local hist_level = ev.hist or 1
          if s.historic >= hist_level then
            local go = true
            if s.historic == 1 and rnd(s) < 0.35 then go = false end
            if go and M.eval_trigger(s, ev.trigger) and (not ev.cond or ev.cond(s, M)) then
              fired[ev.id] = true
              if ev.immediate then ev.immediate(s, M) end
              if ev.effect then ev.effect(s, M) end
              if ev.text then log(s, "[사]" .. ev.text, "event") end
            end
          end
        end
      end
    end
  end

  if not s.pending_dialogue and #interactive_cands > 0 then
    local sum = 0
    for _, c in ipairs(interactive_cands) do sum = sum + c.w end
    local roll = rnd(s) * sum
    local chosen = interactive_cands[1].ev
    for _, c in ipairs(interactive_cands) do
      roll = roll - c.w
      if roll <= 0 then chosen = c.ev; break end
    end
    fired[chosen.id] = true
    M.open_event(s, chosen)
  end
end

-- M8: Check dialogue scenes once per turn (no duplicate firing per campaign)
function M.check_scenes(s)
  local dmod = s.def and s.def.dialogues
  if not dmod or not dmod.SCENES then return nil end
  s.fired_scenes = s.fired_scenes or {}
  if s.pending_dialogue then return s.pending_dialogue end
  for _, sc in ipairs(dmod.SCENES) do
    if not s.fired_scenes[sc.id] then
      local cond = sc.cond or {}
      local min_y = cond.min_year or sc.year or 184
      local max_y = cond.max_year or 280
      local city_ok = true
      if cond.city_owner and s.cities[cond.city_owner] then
        -- Allow scene if the city has an active owner
        city_ok = (s.cities[cond.city_owner].fid ~= nil)
      end
      if city_ok and s.year >= min_y and s.year <= max_y then
        s.fired_scenes[sc.id] = true
        s.pending_dialogue = {
          id = sc.id,
          title = sc.title,
          year = sc.year or s.year,
          who = sc.who,
          lines = sc.lines,
          choices = sc.choices,
          effects = sc.effects,
          line_idx = 1,
          choice_idx = 1,
        }
        return s.pending_dialogue
      end
    end
  end
  return nil
end

function M.trait_cond_ok(cond, traits)
  if not cond or not cond.min_trait then return true end
  if type(traits) ~= "table" then return false end
  local mt = cond.min_trait
  return (tonumber(traits[mt.axis]) or 0) >= (tonumber(mt.val) or 0)
end

-- MC4: Stress calculation from choice trait tags vs officer 6-axis traits
local STRESS_BREAK_LABEL = {
  debauched   = "방탕",
  melancholic = "우울",
  wrathful    = "폭노",
}
M.STRESS_BREAK_LABEL = STRESS_BREAK_LABEL

function M.stress_delta_for_tags(o, tags)
  if not o or type(tags) ~= "table" or #tags == 0 then return 0 end
  local tr = o.traits or {}
  local delta = 0
  for _, tag in ipairs(tags) do
    local neg = (tag:sub(1, 5) == "anti_")
    local ax = neg and tag:sub(6) or tag
    local v = tonumber(tr[ax]) or 6
    if neg then
      if v >= 9 then delta = delta + (v - 8) * 5 + 10
      elseif v <= 4 then delta = delta - 6 end
    else
      if v <= 4 then delta = delta + (5 - v) * 4 + 8
      elseif v >= 9 then delta = delta - 6 end
    end
  end
  return delta
end

function M.trigger_stress_break(s, o)
  if not s or not o then return nil end
  local tr = o.traits or {}
  local btype
  if (tr.valour or 6) >= 9 or (tr.ambition or 6) >= 10 then
    btype = "wrathful"
  elseif (tr.romantic or 6) >= 9 then
    btype = "debauched"
  else
    btype = "melancholic"
  end
  o.stress_trait = btype
  o.stress = 45
  s.stress_breaks = (s.stress_breaks or 0) + 1
  local blabel = STRESS_BREAK_LABEL[btype] or btype
  local f = o.fid and s.factions[o.fid]
  if btype == "debauched" and f then
    f.gold = math.max(0, (f.gold or 0) - 200)
    f.popularity = math.max(-20, (f.popularity or 50) - 4)
  elseif btype == "melancholic" then
    o.loyal = math.max(10, (o.loyal or 80) - 8)
  elseif btype == "wrathful" then
    o.resent = math.min(100, (o.resent or 0) + 10)
    if f then f.popularity = math.max(-20, (f.popularity or 50) - 4) end
  end
  log(s, string.format("[스트레스 붕괴] %s — %s!", o.def and o.def.name or o.id, blabel), "warn")
  if f and o.fid == s.player_fid and o.id == f.ruler and not s.pending_dialogue then
    local ev_id = "ck_stress_" .. btype
    local evs = (s.def and s.def.events) or (DEF and DEF.events) or {}
    for _, ev in ipairs(evs) do
      if ev.id == ev_id then
        M.open_event(s, ev)
        break
      end
    end
  end
  return btype
end

function M.add_stress(s, oid, delta, reason)
  local o = (type(oid) == "table") and oid or off(s, oid)
  if not o or not delta or delta == 0 then return 0, nil end
  o.stress = math.max(0, math.min(120, (o.stress or 0) + delta))
  if delta > 0 and reason then
    log(s, string.format("[스트레스] %s %+d (%s, 현재 %d)", o.def and o.def.name or o.id, delta, reason, o.stress), "info")
  end
  local broke = nil
  if o.stress >= 100 then
    broke = M.trigger_stress_break(s, o)
  end
  return o.stress, broke
end

function M.apply_dialogue_choice(s, scene, choice_idx)
  if not scene then return true end
  local ch = scene.choices and scene.choices[choice_idx] or nil
  local f = s.factions[s.player_fid]
  local ruler = f and f.ruler and off(s, f.ruler)
  -- MC3: enforce requirement on interactive event choices
  if ch and ch.requirement then
    local ok_req, reason = M.eval_requirement(s, ch.requirement, ruler)
    if not ok_req then return false, reason end
  end
  local eff = ch and ch.effect or scene.effects
  if type(eff) == "function" then
    eff(s, M)
  elseif type(eff) == "table" then
    apply_event_effect_table(s, eff)
  end
  local tag = scene.is_event and "[이벤트]" or "[명장면]"
  log(s, string.format("%s %s", tag, scene.title or "?"), "event")
  -- MC4: apply stress if choice tags conflict with ruler's 6-axis traits
  if ruler and ch and ch.tags then
    local sd = M.stress_delta_for_tags(ruler, ch.tags)
    if sd ~= 0 then
      M.add_stress(s, ruler, sd, scene.title or "선택")
    end
  end
  s.pending_dialogue = nil
  -- MC3: handle follow-up event chaining
  if ch and ch.next then
    local delay = tonumber(ch.next_delay) or 0
    if delay <= 0 then
      local next_ev = find_event_by_id(s, ch.next)
      if next_ev then
        s.fired_events[next_ev.id] = true
        M.open_event(s, next_ev)
      end
    else
      s.event_queue = s.event_queue or {}
      s.event_queue[#s.event_queue + 1] = { id = ch.next, due_turn = (s.turn or 1) + delay }
    end
  end
  return true
end

function M.end_turn(s)
  -- clear player used flags handled in economy; AI acts first for fairness on same tick
  for fid in pairs(s.factions) do
    if fid ~= s.player_fid then ai_one(s, fid) end
  end
  -- advance 3 months
  s.month = s.month + 3
  if s.month > 12 then s.month = 1; s.year = s.year + 1 end
  s.turn = s.turn + 1
  economy(s)
  M.events_apply(s)
  loyalty_tick(s)
  deaths_tick(s)
  wanderer_tick(s)
  M.check_scenes(s)
  -- player win/lose check
  local mine = #M.cities_of(s, s.player_fid)
  local rest = 0
  for fid, f in pairs(s.factions) do if not f.dead and fid ~= s.player_fid then rest = rest + #M.cities_of(s, fid) end end
  if mine == 0 then log(s, "―― 패배: 본거지 함락 ――", "warn")
  elseif rest == 0 then log(s, "―― 천하 통일 ――", "event") end
  return { year = s.year, season = season_of(s.month), month = s.month }
end

-- ---------------------------------------------------------- serialize -----
local function ser(v, ind)
  local tv = type(v)
  if tv == "number" or tv == "boolean" then return tostring(v) end
  if tv == "string" then return string.format("%q", v) end
  if tv ~= "table" then error("cannot serialize " .. tv) end
  ind = ind or ""
  local ni = ind .. "  "
  local parts = {}
  -- array part
  local n = #v
  for i = 1, n do parts[#parts+1] = ni .. ser(v[i], ni) end
  for k, x in pairs(v) do
    if not (type(k) == "number" and k >= 1 and k <= n) then
      local ks
      if type(k) == "string" and k:match("^[%a_][%a%d_]*$") then ks = k
      elseif type(k) == "number" then ks = "[" .. k .. "]"
      else ks = "[" .. string.format("%q", tostring(k)) .. "]" end
      parts[#parts+1] = ni .. ks .. " = " .. ser(x, ni)
    end
  end
  return "{\n" .. table.concat(parts, ",\n") .. "\n" .. ind .. "}"
end

function M.save_str(s)
  detach(s)
  local s2 = { def = nil }
  for k, v in pairs(s) do if k ~= "def" then s2[k] = v end end
  local out = "return " .. ser(s2)
  reattach(s)
  return out
end

function M.load_str(data, str)
  local chunk = assert(loadstring and loadstring(str) or load(str))
  local s = chunk()
  DEF = data
  s.def = data
  s.rng_state = s.seed
  reattach(s)
  return s
end

return M
