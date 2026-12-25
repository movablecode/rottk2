-- tests/test_engine.lua — run with: luajit tests/test_engine.lua (cwd = repo root)
local function readfile(p)
  local f = io.open(p, "rb"); if not f then return nil end
  local s = f:read("a"); f:close(); return s
end
package.path = "?.lua;./?.lua;" .. package.path
local E = require("engine")

local data = E.load_data(readfile, ".")
assert(data.cities and data.scenario and data.officers)
print(string.format("data: %d cities, %d officers, %d events",
  (function() local n=0 for _ in pairs(data.cities) do n=n+1 end return n end)(),
  #data.officers, #data.events))

local s = E.new(data, nil, { seed = 42, historic = 1, player = "cao" })
local function total_cities(st) local n=0 for _ in pairs(st.cities) do n=n+1 end return n end
local n0 = total_cities(s)

-- basic invariants at start
assert(next(E.cities_of(s, "cao")) ~= nil, "player has cities")
local caocao = E.off(s, "caocao"); assert(caocao and caocao.fid == "cao")

-- player commands
local changyi = s.cities.changyi
local r = E.command(s, { type = "devfarm", city = "changyi", officer = "caocao" })
assert(r.ok, "devfarm: " .. r.msg)
local r2 = E.command(s, { type = "devfarm", city = "changyi", officer = "caocao" })
assert(not r2.ok, "double action blocked")
r = E.command(s, { type = "recruit", city = "changyi", officer = "caocao" })
assert(not r.ok and r.msg:find("행동"), "recruit after action blocked")

-- move troops between own cities not needed at start; test attack command wiring on a border
-- (find a cao city adjacent to an enemy)
for _, c in ipairs(E.cities_of(s, "cao")) do
  for _, n in ipairs(data.cities[c.id].adj) do
    if s.cities[n].fid and s.cities[n].fid ~= "cao" then
      local rr = E.command(s, { type = "attack", from = c.id, to = n, lead = nil })
      assert(rr, "attack returns") -- may fail if troops<1000; either is fine
      break
    end
  end
end

-- AI turns
for i = 1, 40 do
  local t = E.end_turn(s)
  assert(t and t.year, "turn tick " .. i)
end
assert(total_cities(s) == n0, "city count conserved")

-- save/load roundtrip
local str = E.save_str(s)
local s2 = E.load_str(data, str)
assert(s2.year == s.year and s2.turn == s2.turn and s2.turn == s.turn)
assert(total_cities(s2) == n0)
local gold1, gold2 = s.factions.cao.gold, s2.factions.cao.gold
assert(gold1 == gold2, "gold preserved")
-- keep playing after load
E.end_turn(s2)
print(string.format("after 40 turns: year=%d turn=%d cao_cities=%d factions_alive=%d",
  s.year, s.turn, #E.cities_of(s, "cao"),
  (function() local n=0 for _,f in pairs(s.factions) do if not f.dead then n=n+1 end end return n end)()))

-- captive fate smoke test on a FRESH state (40-turn sim may wipe the player faction now)
local cap = { id="dummycap", name="TEST", zi="", born=0, died=0, camp="qun",
              ldr=50, war=50, int=50, pol=50, chr=50, hist=false }
local s3 = E.new(data, nil, { player = "cao", historic = 0, seed = 5 })
table.insert(data.officers, cap) -- for save roundtrip parity; s3 already built, no dup officer
local o2 = { id="dummycap", fid="yuan", city="ye", loyal=80, status="alive", def=cap }
table.insert(s3.officers, o2)
o2.status = "captive"; o2.captor = "cao"; o2.orig_fid = "yuan"; o2.city = nil; o2.fid = nil
local fr = E.command(s3, { type = "fate", officer = "dummycap", fate = "release" })
assert(fr.ok, "release: " .. fr.msg)
assert(o2.status == "alive" and o2.fid == "yuan", "released goes home")
table.remove(data.officers)

-- wounds/death system
local ws = E.new(data, nil, { player = "cao", historic = 2, seed = 777 })
local anyw, anyd = false, false
for i = 1, 40 do
  E.end_turn(ws)
  for _, o in ipairs(ws.officers) do
    if o.wound and o.wound > 0 then anyw = true end
    if o.status == "dead" then anyd = true end
  end
end
assert(anyw or anyd, "wounds or deaths should occur in 40 war-torn turns")
-- wounded officer excluded from best/officers_of
local wid = nil
for _, o in ipairs(ws.officers) do if o.wound and o.wound > 0 and o.city then wid = o.id end end
if wid then
  local wo = E.off(ws, wid)
  local found = false
  for _, o in ipairs(E.officers_of(ws, wo.city)) do if o.id == wid then found = true end end
  assert(not found, "wounded must be excluded from officers_of")
end
print(string.format("wounds=%s deaths=%s", tostring(anyw), tostring(anyd)))

-- invariant: 0 cities <=> faction dead (wipe bug regression)
local xp_before = {}
for _, o in ipairs(data.officers) do xp_before[o.id] = { ldr = o.ldr, war = o.war } end
local inv = E.new(data, nil, { player = "cao", historic = 2, seed = 4242 })
for i = 1, 40 do E.end_turn(inv) end
local xp_up = 0
for _, o in ipairs(data.officers) do
  local b = xp_before[o.id]
  if b and (o.ldr > b.ldr or o.war > b.war) then xp_up = xp_up + 1 end
end
assert(xp_up > 0, "battle experience should raise at least one stat in 40 war turns")
print("xp gains: " .. xp_up .. " officers")
for fid, f in pairs(inv.factions) do
  local n = #E.cities_of(inv, fid)
  assert((n == 0) == (f.dead == true), "wipe invariant broken: " .. fid .. " cities=" .. n .. " dead=" .. tostring(f.dead))
end
-- direct wipe check: last city taken must kill the faction
local ws2 = E.new(data, nil, { seed = 999, historic = 0, player = "han" })
for cid, c in pairs(ws2.cities) do if c.fid == "cao" and cid ~= "changyi" then c.fid = "han" end end
ws2.cities.xiapi.fid = "yuan"; ws2.cities.xiapi.troops = 50000
ws2.cities.changyi.troops = 500
E.battle(ws2, "xiapi", "changyi", nil)
assert(ws2.factions.cao.dead == true, "last city taken must wipe faction")
print("wipe invariant OK")

-- officer roster integrity (v0.8.0: 500+ unique officers)
assert(#data.officers >= 500, "expected >= 500 officers, got " .. #data.officers)
local seen_oid = {}
local function is_hangul_name(s)
  if type(s) ~= "string" or #s == 0 then return false end
  local i = 1
  while i <= #s do
    local b = s:byte(i)
    if b >= 234 and b <= 237 and i + 2 <= #s then
      local b2, b3 = s:byte(i + 1), s:byte(i + 2)
      local cp = (b - 224) * 4096 + (b2 - 128) * 64 + (b3 - 128)
      if cp < 0xAC00 or cp > 0xD7A3 then return false end
      i = i + 3
    else
      return false
    end
  end
  return true
end
for _, o in ipairs(data.officers) do
  assert(not seen_oid[o.id], "duplicate officer id: " .. tostring(o.id))
  seen_oid[o.id] = true
  assert(is_hangul_name(o.name), "officer name must be non-empty Hangul: " .. tostring(o.id) .. "=" .. tostring(o.name))
  assert(type(o.born) == "number" and (189 - o.born) >= 14 and (189 - o.born) <= 65,
    "189 CE age out of 14..65: " .. tostring(o.id) .. " born=" .. tostring(o.born))
  assert(type(o.died) == "number" and o.died >= o.born + 16,
    "died before adulthood: " .. tostring(o.id) .. " " .. tostring(o.born) .. ".." .. tostring(o.died))
  for _, k in ipairs({ "ldr", "war", "int", "pol", "chr" }) do
    local v = o[k]
    assert(type(v) == "number" and v >= 1 and v <= 100, "stat out of 1..100: " .. tostring(o.id) .. "." .. k .. "=" .. tostring(v))
  end
end
for oid, cid in pairs(data.scenario.officers) do
  assert(data.cities[cid], "invalid scenario home city for " .. tostring(oid) .. ": " .. tostring(cid))
end
print("roster integrity OK (" .. #data.officers .. " officers)")

-- M7: 6-axis traits fixed anchors + range + seed determinism
assert(data.traits and data.dialogues, "traits and dialogues modules loaded")
local ts1 = E.new(data, nil, { seed = 20261225, player = "cao" })
local ts2 = E.new(data, nil, { seed = 20261225, player = "cao" })
local caocao_t = E.off(ts1, "caocao").traits
local xushu_t  = E.off(ts1, "xushu").traits
local zf_t     = E.off(ts1, "zhangfei").traits
assert(caocao_t and caocao_t.ambition >= 10, "caocao ambition >= 10, got " .. tostring(caocao_t and caocao_t.ambition))
assert(xushu_t and xushu_t.caution >= 10, "xushu caution >= 10, got " .. tostring(xushu_t and xushu_t.caution))
assert(zf_t and zf_t.valour >= 11 and zf_t.caution <= 3, "zhangfei valour high / caution low")
for i = 1, #ts1.officers do
  local a, b = ts1.officers[i].traits, ts2.officers[i].traits
  for _, ax in ipairs(data.traits.AXES) do
    assert(a[ax] >= 1 and a[ax] <= 12, "trait out of 1..12: " .. ts1.officers[i].id .. "." .. ax)
    assert(a[ax] == b[ax], "seed determinism broken: " .. ts1.officers[i].id .. "." .. ax)
  end
end
print("M7 traits & determinism OK")

-- M8/v0.9.3: >=90 famous scenes, >=40 famous characters with >=10 lines each, no duplicate scene firing
assert(#data.dialogues.SCENES >= 90, "expected >= 90 scenes, got " .. #data.dialogues.SCENES)
local famous_char_cnt = 0
for cid, cmap in pairs(data.dialogues.CHAR_LINES) do
  famous_char_cnt = famous_char_cnt + 1
  local cnt = 0
  for _, arr in pairs(cmap) do cnt = cnt + #arr end
  assert(cnt >= 10, "expected >= 10 lines for " .. cid .. ", got " .. cnt)
end
assert(famous_char_cnt >= 40, "expected >= 40 famous officers, got " .. famous_char_cnt)
local sc_a = E.check_scenes(ts1)
assert(sc_a and sc_a.id, "check_scenes returned a scene")
E.apply_dialogue_choice(ts1, sc_a, 1)
assert(ts1.fired_scenes[sc_a.id] == true, "scene marked fired")
local sc_b = E.check_scenes(ts1)
assert(not sc_b or sc_b.id ~= sc_a.id, "scene must not repeat in same campaign")
print(string.format("M8 dialogues & scenes OK (%d scenes, %d chars)", #data.dialogues.SCENES, famous_char_cnt))

-- M10: ROTK-3 style domestic delegation
local del_r = E.command(ts1, { type = "delegate", city = "changyi", task = "farm", officer = "caocao", fid = "cao" })
assert(del_r.ok, "delegate farm failed: " .. tostring(del_r.msg))
print("M10 delegation OK")

-- M11: Buildings, legitimacy, and CK-style relations
assert(E.get_relation(ts1, "liubei", "guanyu") >= 80, "sworn brothers relation")
assert(ts1.factions.cao.legitimacy == 60, "cao starting legitimacy 60")
local ly_fid = ts1.cities.luoyang and ts1.cities.luoyang.fid
assert(ly_fid and ts1.factions[ly_fid].legitimacy == 85, "luoyang holder legitimacy 85")
local br = E.command(ts1, { type = "build", city = "changyi", building = "market", fid = "cao" })
assert(br.ok and ts1.cities.changyi.buildings.market == true, "build market failed: " .. tostring(br.msg))
local br2 = E.command(ts1, { type = "build", city = "changyi", building = "civil", fid = "cao" })
assert(br2.ok and ts1.cities.changyi.buildings.civil == true, "build civil failed: " .. tostring(br2.msg))
assert(E.city_dev_level(ts1.cities.changyi) >= 1, "city_dev_level >= 1")
assert(E.city_relation_mult(ts1, "changyi", "caocao") >= 0.94, "city_relation_mult sane")
-- v0.9.4: audit all 92 scenes have valid schema & year bounds
local seen_sc = {}
for _, sc in ipairs(data.dialogues.SCENES) do
  assert(sc.id and not seen_sc[sc.id], "dup/missing scene id: " .. tostring(sc.id))
  seen_sc[sc.id] = true
  assert(sc.title and #sc.title > 0, "missing title: " .. sc.id)
  assert(type(sc.lines) == "table" and #sc.lines >= 1, "missing lines: " .. sc.id)
  assert(type(sc.year) == "number" and sc.year >= 184 and sc.year <= 280, "bad year: " .. sc.id)
end
print("M11 grand strategy OK")

-- M13: v0.9.5 chained dialogues, trait branches, popularity & faction resentment, captive/unassigned lines
local chain3, trait_ch = 0, 0
for _, sc in ipairs(data.dialogues.SCENES) do
  if sc.lines and #sc.lines >= 3 then chain3 = chain3 + 1 end
  for _, ch in ipairs(sc.choices or {}) do
    if ch.cond and ch.cond.min_trait then trait_ch = trait_ch + 1 end
  end
end
assert(chain3 >= 18, "expected >=18 3+ turn chained scenes, got " .. chain3)
assert(trait_ch >= 2, "expected >=2 trait-branched choices, got " .. trait_ch)
assert(E.trait_cond_ok({ min_trait = { axis = "cunning", val = 8 } }, { cunning = 9 }) == true, "trait_cond_ok true")
assert(E.trait_cond_ok({ min_trait = { axis = "cunning", val = 8 } }, { cunning = 5 }) == false, "trait_cond_ok false")
assert(data.dialogues.CAPTIVE_LINES and #data.dialogues.CAPTIVE_LINES >= 4, "captive lines pool")
assert(data.dialogues.UNASSIGNED_LINES and #data.dialogues.UNASSIGNED_LINES >= 4, "unassigned lines pool")
assert(data.dialogues.WAR_LINES and #data.dialogues.WAR_LINES >= 6, "war lines expanded")
local cap_ln = data.dialogues.pick_line(nil, "idle", function() return 0.5 end, nil, { state = "captive" })
assert(type(cap_ln) == "string" and #cap_ln > 0, "pick_line captive")
local una_ln = data.dialogues.pick_line(nil, "idle", function() return 0.5 end, nil, { state = "unassigned" })
assert(type(una_ln) == "string" and #una_ln > 0, "pick_line unassigned")

-- Popularity & opposition plot trigger
assert(ts1.factions.cao.popularity == 50, "starting popularity 50")
ts1.factions.cao.popularity = 0
ts1.factions.cao.plot_cd = 0
local leg_before = ts1.factions.cao.legitimacy
E.end_turn(ts1)
assert(ts1.factions.cao.legitimacy <= leg_before or ts1.factions.cao.plot_cd >= 1, "opposition plot fired")

-- Faction post appointment & resentment
local app_off = nil
for _, o in ipairs(ts1.officers) do
  if o.status == "alive" and o.fid == "cao" and o.id ~= ts1.factions.cao.ruler then
    app_off = o; break
  end
end
assert(app_off, "need cao officer for appoint")
ts1.factions.cao.gold = math.max(ts1.factions.cao.gold, 500)
local apr = E.command(ts1, { type = "appoint", officer = app_off.id, fid = "cao" })
assert(apr.ok and app_off.post ~= nil, "appoint failed: " .. tostring(apr.msg))
print("M13 popularity/factions/chains OK (chain3=" .. chain3 .. ", trait_ch=" .. trait_ch .. ")")

-- MC1: Officer relation graph (data/relations.lua, typed edges, modifiers, save/load, execution retaliation)
assert(data.relations and data.relations.TYPES and data.relations.SEEDS, "data/relations.lua loaded")
assert(#data.relations.SEEDS >= 40, "expected >= 40 relation seeds, got " .. #data.relations.SEEDS)
local mc1_s = E.new(data, nil, { seed = 1001, player = "cao" })
for i, sd in ipairs(data.relations.SEEDS) do
  assert(E.off(mc1_s, sd.a), "missing officer a in seed #" .. i .. ": " .. tostring(sd.a))
  assert(E.off(mc1_s, sd.b), "missing officer b in seed #" .. i .. ": " .. tostring(sd.b))
  assert(data.relations.TYPES[sd.type], "unknown relation type in seed #" .. i .. ": " .. tostring(sd.type))
end
assert(E.has_relation_type(mc1_s, "liubei", "guanyu", "sworn_brother"), "liubei-guanyu sworn_brother")
assert(E.has_relation_type(mc1_s, "caopi", "caozhi", "rival"), "caopi-caozhi rival")
assert(E.has_relation_type(mc1_s, "yuantan", "yuanshang", "nemesis"), "yuantan-yuanshang nemesis")
assert(E.get_relation(mc1_s, "yuantan", "yuanshang") <= -50, "yuantan-yuanshang score <= -50")
assert(E.has_relation_type(mc1_s, "sunce", "sunquan", "sibling"), "sunce-sunquan sibling")
local lb_rels = E.relations_of(mc1_s, "liubei")
assert(#lb_rels >= 5, "liubei has >=5 relations, got " .. #lb_rels)
assert(math.abs(lb_rels[1].score) >= math.abs(lb_rels[#lb_rels].score), "relations_of sorted by |score| desc")
-- loyalty & defection modifiers
assert(E.relation_loyalty_mod(mc1_s, E.off(mc1_s, "guanyu"), "liubei") > 0, "sworn brother loyalty bonus")
assert(E.relation_defect_mod(mc1_s, E.off(mc1_s, "guanyu"), "liubei") < 0, "sworn brother defect resistance")
-- save/load preserves rel_meta
local mc1_str = E.save_str(mc1_s)
local mc1_s2 = E.load_str(data, mc1_str)
assert(E.has_relation_type(mc1_s2, "caopi", "caozhi", "rival"), "rel_meta preserved on save/load")
-- executing captive angers sworn brother
local gy = E.off(mc1_s, "guanyu")
local old_rel = E.get_relation(mc1_s, "caocao", "liubei")
gy.status = "captive"; gy.captor = "cao"; gy.orig_fid = "shu"
local exr = E.command(mc1_s, { type = "fate", officer = "guanyu", fate = "execute", fid = "cao" })
assert(exr.ok, "execute guanyu ok")
assert(E.get_relation(mc1_s, "caocao", "liubei") < old_rel, "executing guanyu lowers caocao-liubei relation")
print(string.format("MC1 relations OK (%d seeds, liubei rels=%d)", #data.relations.SEEDS, #lb_rels))

-- MC2: Family & Succession (laws, heir, adopt, regency, dispute)
local mc2_s = E.new(data, nil, { seed = 2002, player = "yuan" })
local ys = mc2_s.factions.yuan
assert(ys.succession == "primogeniture", "default succession primogeniture")
assert(E.command(mc2_s, { type = "set_succession", law = "clan", fid = "yuan" }).ok, "set_succession clan")
assert(ys.succession == "clan", "law changed to clan")
assert(E.command(mc2_s, { type = "set_succession", law = "primogeniture", fid = "yuan" }).ok, "set_succession primogeniture")
-- Ensure yuantan and yuanshang are alive in yuan faction for succession test
local yt = E.off(mc2_s, "yuantan"); local ysh = E.off(mc2_s, "yuanshang")
yt.fid = "yuan"; yt.status = "alive"; yt.city = ys.cap
yt.traits = yt.traits or {}; yt.traits.ambition = 9
ysh.fid = "yuan"; ysh.status = "alive"; ysh.city = ys.cap
local cands = E.succession_candidates(mc2_s, "yuan")
assert(#cands >= 2, "yuan has >=2 succession candidates")
local shr = E.command(mc2_s, { type = "set_heir", officer = "yuanshang", fid = "yuan" })
assert(shr.ok and ys.heir == "yuanshang", "set_heir yuanshang")
-- Resolve succession: yuanshang becomes ruler, yuantan (nemesis, amb=9) triggers dispute
local succ_res = E.resolve_succession(mc2_s, "yuan")
assert(succ_res and succ_res.ruler == "yuanshang", "yuanshang succeeded as ruler")
assert(succ_res.dispute and succ_res.dispute.rival == "yuantan", "succession dispute triggered by yuantan")
assert(ys.ruler == "yuanshang" and ys.heir == nil, "state updated after succession")
-- Adoption test
local adr = E.command(mc2_s, { type = "adopt", parent = "yuanshang", child = "gaolan", fid = "yuan" })
assert(adr.ok and E.off(mc2_s, "gaolan").adopted_of == "yuanshang", "adopt sets adopted_of")
-- Save/load preserves succession fields
local mc2_str = E.save_str(mc2_s)
local mc2_s2 = E.load_str(data, mc2_str)
assert(mc2_s2.factions.yuan.succession == "primogeniture" and mc2_s2.factions.yuan.ruler == "yuanshang", "MC2 save/load")
print("MC2 succession OK (ruler=" .. tostring(ys.ruler) .. ", dispute=" .. tostring(succ_res.dispute ~= nil) .. ")")

-- MC3: CK3-style event framework (trigger, mtth/weight, requirement, chain, queue)
local mc3_s = E.new(data, nil, { seed = 3003, player = "cao" })
mc3_s.year = 217
mc3_s.factions.cao.gold = 500
local cp = E.off(mc3_s, "caopi"); cp.fid = "cao"; cp.status = "alive"; cp.city = mc3_s.factions.cao.cap
local cz = E.off(mc3_s, "caozhi"); cz.fid = "cao"; cz.status = "alive"; cz.city = mc3_s.factions.cao.cap
local heir_ev = nil
for _, ev in ipairs(data.events) do
  if ev.id == "ck_cao_heir_dispute" then heir_ev = ev; break end
end
assert(heir_ev ~= nil, "ck_cao_heir_dispute exists")
assert(E.eval_trigger(mc3_s, heir_ev.trigger) == true, "heir_ev trigger passes in 217 for cao")
mc3_s.factions.cao.gold = 10
local req_ok, req_reason = E.eval_requirement(mc3_s, heir_ev.options[1].requirement, E.off(mc3_s, "caocao"))
assert(req_ok == false and type(req_reason) == "string" and #req_reason > 0, "requirement fails with reason when gold < 100")
-- Open event & verify failing option is blocked
E.open_event(mc3_s, heir_ev)
assert(mc3_s.pending_dialogue and mc3_s.pending_dialogue.is_event == true, "open_event sets pending_dialogue")
local bad_ok, bad_reason = E.apply_dialogue_choice(mc3_s, mc3_s.pending_dialogue, 1)
assert(bad_ok == false and bad_reason ~= nil, "blocked choice returns false + reason")
-- Give gold and choose option 1 -> chains immediately to ck_cao_heir_aftermath_pi
mc3_s.factions.cao.gold = 500
local good_ok = E.apply_dialogue_choice(mc3_s, mc3_s.pending_dialogue, 1)
assert(good_ok == true, "valid choice succeeds")
assert(mc3_s.factions.cao.heir == "caopi", "choice sets heir=caopi")
assert(mc3_s.pending_dialogue and mc3_s.pending_dialogue.event_id == "ck_cao_heir_aftermath_pi", "chained event opened immediately")
-- Close chained event and verify delayed queue
mc3_s.pending_dialogue = nil
mc3_s.event_queue = { { id = "ck_cao_heir_aftermath_zhi", due_turn = mc3_s.turn } }
E.events_apply(mc3_s)
assert(mc3_s.pending_dialogue and mc3_s.pending_dialogue.event_id == "ck_cao_heir_aftermath_zhi", "queued event fired")
print("MC3 event framework OK (trigger/req/chain/queue)")

-- MC4: Stress accumulation & breakdown
local mc4_s = E.new(data, nil, { seed = 4004, player = "cao" })
local cc4 = E.off(mc4_s, "caocao")
cc4.traits.benevolence = 2
local sd_hi = E.stress_delta_for_tags(cc4, { "benevolence" })
assert(sd_hi > 0, "conflicting tag raises stress, got " .. tostring(sd_hi))
local sd_lo = E.stress_delta_for_tags(cc4, { "ambition" })
assert(sd_lo < 0, "aligned tag relieves stress, got " .. tostring(sd_lo))
local st_val, broke = E.add_stress(mc4_s, cc4, 105, "테스트 과부하")
assert(broke ~= nil and cc4.stress_trait == broke and st_val == 45, "stress >= 100 triggers break & resets to 45")
assert(mc4_s.pending_dialogue and mc4_s.pending_dialogue.category == "stress", "stress break opens stress event")
print("MC4 stress OK (delta=" .. sd_hi .. "/" .. sd_lo .. ", break=" .. tostring(broke) .. ")")

-- MC5: Intrigue (assassinate, blackmail hook, bribe/defection)
local mc5_s = E.new(data, nil, { seed = 5005, player = "cao" })
mc5_s.factions.cao.gold = 2000
local sp_ok, sp_det = E.plot_chance(mc5_s, "caocao", "yuanshao", "assassinate")
assert(sp_ok > 0 and sp_ok < 1 and sp_det > 0 and sp_det < 1, "plot_chance bounded")
local bm_target = E.off(mc5_s, "yuanshao")
local bm_ok = false
for i = 1, 15 do
  mc5_s.factions.cao.gold = 2000
  local r = E.command(mc5_s, { type = "plot", kind = "blackmail", actor = "caocao", target = "yuanshao", fid = "cao" })
  if r.ok then bm_ok = true; break end
end
assert(bm_ok and mc5_s.hooks["caocao|yuanshao"] == true, "blackmail hook acquired")
local br_t = E.off(mc5_s, "xuyou")
br_t.fid = "yuan"; br_t.status = "alive"; br_t.city = mc5_s.factions.yuan.cap; br_t.loyal = 45
local br_ok = false
for i = 1, 15 do
  mc5_s.factions.cao.gold = 2000
  local r = E.command(mc5_s, { type = "plot", kind = "bribe", actor = "caocao", target = "xuyou", fid = "cao" })
  if r.ok and br_t.fid == "cao" then br_ok = true; break end
end
assert(br_ok, "bribe caused officer defection")
print(string.format("MC5 intrigue OK (chance=%.2f/%.2f, hook=true, defected=true)", sp_ok, sp_det))

-- MC6: Activities (feast, hunt, wedding + feast event chains)
local mc6_s = E.new(data, nil, { seed = 6006, player = "cao" })
mc6_s.factions.cao.gold = 2000
local cc6 = E.off(mc6_s, "caocao")
cc6.stress = 50
local fr = E.command(mc6_s, { type = "activity", kind = "feast", fid = "cao" })
assert(fr.ok, "feast activity ok: " .. tostring(fr.msg))
assert(cc6.stress < 50, "feast lowered stress")
-- Cooldown blocks immediate second activity
local fr2 = E.command(mc6_s, { type = "activity", kind = "hunt", fid = "cao" })
assert(not fr2.ok, "activity cooldown enforced")
mc6_s.factions.cao.activity_cd = 0
local wr = E.command(mc6_s, { type = "activity", kind = "wedding", partner = "zhenluo", fid = "cao" })
assert(wr.ok and E.has_relation_type(mc6_s, "caocao", "zhenluo", "spouse"), "wedding sets spouse relation")
local has_feast_evs = 0
for _, ev in ipairs(data.events) do
  if ev.category == "activity" then has_feast_evs = has_feast_evs + 1 end
end
assert(has_feast_evs >= 3, "expected >=3 activity events")
print(string.format("MC6 activities OK (stress=%d, activity_events=%d)", cc6.stress, has_feast_evs))

-- MC7: Court offices (군사/장사/태부) modifiers & faction demands (accept/reject -> civil war risk)
local mc7_s = E.new(data, nil, { seed = 7007, player = "cao" })
mc7_s.factions.cao.gold = 2000
local cao_offs = {}
for _, o in ipairs(mc7_s.officers) do
  if o.status == "alive" and o.fid == "cao" and o.id ~= mc7_s.factions.cao.ruler then
    cao_offs[#cao_offs + 1] = o
  end
end
assert(#cao_offs >= 3, "need >=3 cao officers for court offices")
assert(E.command(mc7_s, { type = "appoint", officer = cao_offs[1].id, post = "gun_sa", fid = "cao" }).ok, "appoint 군사")
assert(E.command(mc7_s, { type = "appoint", officer = cao_offs[2].id, post = "jang_sa", fid = "cao" }).ok, "appoint 장사")
assert(E.command(mc7_s, { type = "appoint", officer = cao_offs[3].id, post = "tae_bu", fid = "cao" }).ok, "appoint 태부")
local cmods = E.court_modifiers(mc7_s, "cao")
assert(cmods.income_mult > 1.10 and cmods.battle_mult > 1.03 and cmods.leg_drift >= 1 and cmods.loyal_drift >= 1, "court office modifiers active")
-- Faction demand accept & reject
local leg_before7 = mc7_s.factions.cao.legitimacy
assert(E.command(mc7_s, { type = "faction_demand", faction_key = "restore_han", decision = "accept", fid = "cao" }).ok, "accept restore_han")
assert(mc7_s.factions.cao.legitimacy >= leg_before7, "accept restore_han boosts legitimacy")
mc7_s.factions.cao.court_factions.war.mood = 30
assert(E.check_faction_demand(mc7_s, "cao") ~= nil or mc7_s.factions.cao.court_factions.war.clout >= 25, "demand check")
local rej = E.command(mc7_s, { type = "faction_demand", faction_key = "war", decision = "reject", fid = "cao" })
assert(rej.ok and mc7_s.factions.cao.civil_war_risk > 0, "reject raises civil war risk")
print(string.format("MC7 court/factions OK (inc=%.2f, bat=%.2f, risk=%d%%)", cmods.income_mult, cmods.battle_mult, mc7_s.factions.cao.civil_war_risk))

-- MC8: Narrative expansion (SCENES >= 112, CHAR_LINES victory/defeat/wander/dying)
assert(#data.dialogues.SCENES >= 112, "MC8 expected >= 112 scenes, got " .. #data.dialogues.SCENES)
local mc8_req = { "caocao", "liubei", "sunquan", "yuanshu", "lubu", "diaochan", "fazheng", "pangtong", "dengzhi", "zhouyu", "lusu", "luxun", "taishici", "xiahoudun", "caoren", "sunce" }
for _, cid in ipairs(mc8_req) do
  local cl = data.dialogues.CHAR_LINES[cid]
  assert(cl, "MC8 missing CHAR_LINES for " .. cid)
  for _, ctx in ipairs({ "victory", "defeat", "wander", "dying" }) do
    assert(cl[ctx] and #cl[ctx] >= 2, "MC8 expected >=2 " .. ctx .. " lines for " .. cid)
  end
end
print(string.format("MC8 narrative OK (%d scenes, %d chars checked)", #data.dialogues.SCENES, #mc8_req))

print("ALL TESTS PASS")
