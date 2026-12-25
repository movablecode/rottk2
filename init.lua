-- init.lua — ROTTK-2 Workarea UI shell (pyro lazy plugin).
-- UI only; all rules live in engine.lua (pure Lua, LuaJIT-safe).
-- Runs as a pyro main-VM plugin (vm:"main") and as a plain chunk in tests
-- (mock `pyro` global, then loadfile + setfenv).

local ok_engine, engine = pcall(require, "engine")
if not ok_engine then engine = nil end

local M = {}

local FACTION_ORDER = { "han", "dong", "gongsun", "yuan", "tao", "cao",
                        "yuanshu", "sun", "liubiao", "liuyan", "shixie" }
local HIST_NAMES = { [0] = "자유", "준역사", "역사" }
local SAVE_NAME = "rottk2-save.lua"

-- UI state -----------------------------------------------------------------
local G = {
  tab = nil, s = nil, data = nil,
  cols = 150, rows = 44,
  mode = "start",          -- start | play | attack | diplo | inspect | quit_confirm | map | msg
  prev_mode = "play",
  sel = 1, sel_list = {},  -- selected index / visible city list (ids)
  det_offs = {},           -- officers currently shown in city detail panel
  inspect_oid = nil,       -- officer id when mode == "inspect"
  inspect_tab = "stat",    -- "stat" | "rel" (MC1 relation tab)
  atk_from = nil, atk_list = {}, atk_sel = 1,
  dip_list = {}, dip_sel = 1,
  msg = "",
  historic = 1, faction_ix = 6, -- default cao
  mouse_map = {},          -- row -> action {kind,...} for click handling
  mouse_col = {},
}
M.G = G

local function data()
  if not G.data then
    local base_off = require("data.officers")
    local ok_ext, ext_off = pcall(require, "data.officers_ext")
    local officers, seen = {}, {}
    for _, o in ipairs(base_off) do
      assert(not seen[o.id], "duplicate officer id: " .. tostring(o.id))
      seen[o.id] = true
      officers[#officers + 1] = o
    end
    if ok_ext and type(ext_off) == "table" then
      for _, o in ipairs(ext_off) do
        assert(not seen[o.id], "duplicate officer id in officers_ext: " .. tostring(o.id))
        seen[o.id] = true
        officers[#officers + 1] = o
      end
    end
    G.data = {
      cities = require("data.cities"),
      scenario = require("data.scenario189"),
      officers = officers,
      events = (function() local ok, t = pcall(require, "data.events"); return ok and t or {} end)(),
      traits = (function() local ok, t = pcall(require, "data.traits"); return ok and t or nil end)(),
      dialogues = (function() local ok, t = pcall(require, "data.dialogues"); return ok and t or nil end)(),
      relations = (function() local ok, t = pcall(require, "data.relations"); return ok and t or nil end)(),
    }
  end
  return G.data
end

-- ANSI helpers ---------------------------------------------------------------
local function rgb(r, g, b) return "\27[38;2;" .. r .. ";" .. g .. ";" .. b .. "m" end
local function rgb_bg(r, g, b) return "\27[48;2;" .. r .. ";" .. g .. ";" .. b .. "m" end
local RESET, BOLD = "\27[0m", "\27[1m"
M.rgb, M.rgb_bg = rgb, rgb_bg

local DIM = rgb(130, 130, 130)
local WHITE = rgb(220, 220, 215)
local GOLD = rgb(220, 190, 90)
local WARN = rgb(230, 110, 90)
local OKC = rgb(110, 210, 130)

local faction_color = {
  han = {190, 190, 190}, dong = {150, 80, 160}, gongsun = {90, 160, 220},
  yuan = {80, 200, 200}, tao = {120, 200, 120}, cao = {90, 120, 240},
  yuanshu = {60, 220, 160}, sun = {240, 110, 110}, liubiao = {110, 240, 240},
  liuyan = {240, 160, 80}, shixie = {200, 130, 200},
}
local function fc(fid) local c = faction_color[fid] or {120,120,120}; return rgb(c[1], c[2], c[3]) end
M.fc = fc

-- utf8 display width (CJK = 2 cells) ----------------------------------------
local function wcell(cp1)
  if cp1 >= 0x1100 and (
    (cp1 <= 0x115F) or (cp1 >= 0x2E80 and cp1 <= 0xA4CF and cp1 ~= 0x303F) or
    (cp1 >= 0xAC00 and cp1 <= 0xD7A3) or (cp1 >= 0xF900 and cp1 <= 0xFAFF) or
    (cp1 >= 0xFE30 and cp1 <= 0xFE6F) or (cp1 >= 0xFF00 and cp1 <= 0xFF60) or
    (cp1 >= 0xFFE0 and cp1 <= 0xFFE6) or (cp1 >= 0x3000 and cp1 <= 0x303E))
  then return 2 end
  return 1
end
local function dwidth(s)
  local i, w = 1, 0
  while i <= #s do
    local b = s:byte(i)
    local n = b < 0x80 and 1 or (b < 0xE0 and 2 or (b < 0xF0 and 3 or 4))
    local cp
    if n == 1 then cp = b
    elseif n == 2 then cp = (b - 0xC0) * 0x40 + (s:byte(i+1) - 0x80)
    elseif n == 3 then cp = ((b - 0xE0) * 0x40 + (s:byte(i+1) - 0x80)) * 0x40 + (s:byte(i+2) - 0x80)
    else cp = 4 end
    w = w + wcell(cp)
    i = i + n
  end
  return w
end
local function pad(s, w, right)
  local d = w - dwidth(s)
  if d <= 0 then return s end
  if right then return s .. string.rep(" ", d) end
  return string.rep(" ", d) .. s
end
local function clip(s, w)
  local out, i, cw = "", 1, 0
  while i <= #s do
    local b = s:byte(i)
    local n = b < 0x80 and 1 or (b < 0xE0 and 2 or (b < 0xF0 and 3 or 4))
    local ch = s:sub(i, i + n - 1)
    local cp
    if n == 1 then cp = b
    elseif n == 2 then cp = (b - 0xC0) * 0x40 + (s:byte(i+1) - 0x80)
    elseif n == 3 then cp = ((b - 0xE0) * 0x40 + (s:byte(i+1) - 0x80)) * 0x40 + (s:byte(i+2) - 0x80)
    else cp = 4 end
    local cw1 = wcell(cp)
    if cw + cw1 > w then break end
    out = out .. ch; cw = cw + cw1; i = i + n
  end
  return out
end
M.dwidth, M.pad, M.clip = dwidth, pad, clip

-- layout constants -----------------------------------------------------------
local LIST_X, LIST_W = 1, 52
local DET_X, DET_W = 55, 44
local CMD_X = 101

-- drawing --------------------------------------------------------------------
local function strip(s) return (s:gsub("\27%[[0-9;]*m", "")) end

local LINES = {}
local function put(y, x, s) -- 1-based placement into a row table
  LINES[y] = LINES[y] or {}
  LINES[y][#LINES[y]+1] = { x = x, s = s }
end
M.put = put

local function render_row(y)
  local parts = LINES[y]
  if not parts then return nil end
  table.sort(parts, function(a, b) return a.x < b.x end)
  local out, cx = "", 1
  for _, p in ipairs(parts) do
    if p.x > cx then out = out .. string.rep(" ", p.x - cx) end
    out = out .. p.s
    cx = p.x + dwidth(strip(p.s))
  end
  return out
end

local LOGKIND = { war = WARN, event = GOLD, diplo = OKC, warn = WARN, info = WHITE }

local function draw_common_head()
  local s = G.s
  local pf = s.factions[s.player_fid]
  local leg = pf and pf.legitimacy or 60
  local pop = pf and pf.popularity or 50
  put(1, 1, BOLD .. fc(s.player_fid) .. "V ROTTK  " .. RESET .. fc(s.player_fid) .. pf.name .. "세력" .. RESET)
  put(1, 25, DIM .. string.format("장수%d", #s.officers) .. RESET)
  put(1, 35, GOLD .. string.format("정통%d 인기%d", leg, pop) .. RESET)
  put(2, 1, GOLD .. string.format("%d년 %s", s.year, engine.SEASONS[math.floor((s.month - 1) / 3) + 1]) .. RESET
      .. "  " .. WHITE .. "금" .. pf.gold .. RESET)
  put(2, 34, WHITE .. "도시" .. #engine.cities_of(s, s.player_fid) .. RESET)
  put(2, 48, DIM .. "종료: Q" .. RESET)
end

local function city_list_ids()
  local ids = {}
  for _, c in ipairs(engine.cities_of(G.s, G.s.player_fid)) do ids[#ids+1] = c.id end
  table.sort(ids)
  return ids
end

-- strategic map (M2) ----------------------------------------------------------
local function map_xy(c)
  return math.floor(c.x * 140 / 1280) + 4, math.floor(c.y * 32 / 800) + 6
end

local function map_all_ids()
  local ids = {}
  for cid in pairs(data().cities) do ids[#ids+1] = cid end
  table.sort(ids)
  return ids
end

local function fchex(fid)
  local c = faction_color[fid] or { 110, 105, 95 }
  return string.format("#%02x%02x%02x", c[1], c[2], c[3])
end

-- shared map frame geometry (used by both draw_map_px and on_mouse)
local function map_frame_geom(pw, ph, cols, rows)
  local CW, CH = pw / cols, ph / rows
  local hh = math.max(28, CH * 1.45)
  local fh = math.max(46, CH * 2.25)
  local fx = CW * 1.0
  local fy_top = hh + 6
  local fw = pw - CW * 2.0
  local fh_map = ph - hh - fh - 12
  local pad_x = math.max(36, fw * 0.06)
  local pad_y = math.max(28, fh_map * 0.09)
  return CW, CH, hh, fh, fx, fy_top, fw, fh_map, pad_x, pad_y
end

local function city_radius(d)
  return 8 + (d.pop or 50) * 0.12
end

-- convex hull (Andrew's monotone chain) for faction territory polygons
local function convex_hull(pts)
  if #pts < 3 then return pts end
  table.sort(pts, function(a, b)
    if a.x == b.x then return a.y < b.y end
    return a.x < b.x
  end)
  local function cross(o, a, b)
    return (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x)
  end
  local lower = {}
  for i = 1, #pts do
    local p = pts[i]
    while #lower >= 2 and cross(lower[#lower - 1], lower[#lower], p) <= 0 do
      lower[#lower] = nil
    end
    lower[#lower + 1] = p
  end
  local upper = {}
  for i = #pts, 1, -1 do
    local p = pts[i]
    while #upper >= 2 and cross(upper[#upper - 1], upper[#upper], p) <= 0 do
      upper[#upper] = nil
    end
    upper[#upper + 1] = p
  end
  lower[#lower] = nil
  upper[#upper] = nil
  local out = {}
  for i = 1, #lower do out[#out + 1] = lower[i] end
  for i = 1, #upper do out[#out + 1] = upper[i] end
  return out
end

-- tofu guard: never send Hangul (U+AC00..U+D7A3, U+1100..U+11FF) to px.text
-- because Pyro's built-in pixel font renders Hangul as □ (tofu).
-- All Hangul UI strings MUST be rendered on the terminal cell layer.
local function has_hangul(s)
  if type(s) ~= "string" then return false end
  local i, len = 1, #s
  while i <= len do
    local b = s:byte(i)
    if b < 0x80 then
      i = i + 1
    elseif b < 0xE0 then
      i = i + 2
    elseif b < 0xF0 and i + 2 <= len then
      local b2, b3 = s:byte(i + 1), s:byte(i + 2)
      local cp = (b - 0xE0) * 4096 + (b2 - 0x80) * 64 + (b3 - 0x80)
      if (cp >= 0xAC00 and cp <= 0xD7A3) or (cp >= 0x1100 and cp <= 0x11FF) then
        return true
      end
      i = i + 3
    elseif b < 0xF0 then
      i = len + 1
    else
      i = i + 4
    end
  end
  return false
end
M.has_hangul = has_hangul

local function px_text_ascii(px, x, y, s, size, color)
  if not px or type(px.text) ~= "function" then return false end
  if has_hangul(s) then return false end
  return pcall(px.text, x, y, s, size, color)
end

-- pixel-layer strategic map (M-PIXEL-A): KOEI-style colored territories,
-- rich terrain landmass, detailed rivers, mountain ranges, castle cities,
-- capital pennants, and roads. Header/footer/city Hangul labels render on
-- the terminal cell layer so there is zero tofu (v0.8.3).
local function draw_map_px()
  if not G.tab then return false end
  local okpx, px = pcall(pyro.term.px, G.tab)
  if not okpx or not px then return false end
  local s = G.s
  local ok = pcall(function()
    px.clear()
    local pw, ph = px.size()
    G.last_pw, G.last_ph = pw, ph
    local CW, CH, hh, fh, fx, fy_top, fw, fh_map, pad_x, pad_y =
      map_frame_geom(pw, ph, G.cols, G.rows)
    local function sx(x_norm) return fx + fw * x_norm end
    local function sy(y_norm) return fy_top + fh_map * y_norm end
    local function cx(c)
      return fx + pad_x + (c.x / 1280.0) * (fw - pad_x * 2)
    end
    local function cy(c)
      return fy_top + pad_y + (c.y / 800.0) * (fh_map - pad_y * 2)
    end

    -- 1. Map frame border & vignette side bands (leave header/footer cells clear!)
    pcall(px.fill_round_rect, 0, fy_top, fx + fw * 0.06, fh_map, 0, "#0e0f13aa")
    pcall(px.fill_round_rect, fx + fw * 0.94, fy_top, pw - (fx + fw * 0.94), fh_map, 0, "#0e0f13aa")

    -- 2. KOEI-style colored landmass terrain blocks
    -- Outer sea / eastern ocean
    px.fill_rect(fx, fy_top, fw, fh_map, "#1a3b5c")
    pcall(px.fill_polygon, {
      sx(0.00), sy(0.00), sx(0.90), sy(0.00), sx(0.86), sy(0.16),
      sx(0.92), sy(0.32), sx(0.87), sy(0.46), sx(0.94), sy(0.62),
      sx(0.88), sy(0.82), sx(0.80), sy(1.00), sx(0.00), sy(1.00),
    }, "#2b4a2e") -- lush continental base green
    -- Lighter coastal shelf along eastern shore
    pcall(px.polyline, {
      sx(0.90), sy(0.00), sx(0.86), sy(0.16), sx(0.92), sy(0.32),
      sx(0.87), sy(0.46), sx(0.94), sy(0.62), sx(0.88), sy(0.82),
      sx(0.80), sy(1.00),
    }, "#3b76a088", 5)
    -- Northwest highland plateau (warm ochre brown)
    pcall(px.fill_polygon, {
      sx(0.02), sy(0.04), sx(0.32), sy(0.04), sx(0.42), sy(0.22),
      sx(0.36), sy(0.42), sx(0.14), sy(0.46), sx(0.02), sy(0.34),
    }, "#524129")
    -- North & central fertile plains (golden olive green)
    pcall(px.fill_polygon, {
      sx(0.36), sy(0.08), sx(0.80), sy(0.06), sx(0.86), sy(0.30),
      sx(0.74), sy(0.48), sx(0.38), sy(0.44),
    }, "#3c5a2f")
    -- Southwest Shu/Yi mountains (deep olive brown)
    pcall(px.fill_polygon, {
      sx(0.04), sy(0.48), sx(0.34), sy(0.46), sx(0.42), sy(0.76),
      sx(0.26), sy(0.94), sx(0.04), sy(0.86),
    }, "#4a3b26")
    -- South & Jiangdong emerald lowlands
    pcall(px.fill_polygon, {
      sx(0.40), sy(0.48), sx(0.88), sy(0.46), sx(0.90), sy(0.78),
      sx(0.68), sy(0.94), sx(0.38), sy(0.88),
    }, "#265238")

    -- 3. Faction territory fills (translucent convex hull + soft city aura)
    local CD = data().cities
    local by_fid = {}
    for _, cid in ipairs(map_all_ids()) do
      local c = s.cities[cid]
      local d = CD[cid]
      if c and c.fid and d then
        by_fid[c.fid] = by_fid[c.fid] or {}
        by_fid[c.fid][#by_fid[c.fid] + 1] = { x = cx(d), y = cy(d) }
      end
    end
    local fids = {}
    for fid in pairs(by_fid) do fids[#fids + 1] = fid end
    table.sort(fids)
    for _, fid in ipairs(fids) do
      local pts = by_fid[fid]
      local hex = fchex(fid)
      -- soft per-city territory aura circles (guarantees 1-2 city factions show strong color)
      for i = 1, #pts do
        pcall(px.fill_circle, pts[i].x, pts[i].y, 44, hex .. "38")
      end
      -- expanded convex hull polygon for multi-city empires
      if #pts >= 3 then
        local hull = convex_hull(pts)
        local mcx, mcy = 0, 0
        for i = 1, #hull do mcx = mcx + hull[i].x; mcy = mcy + hull[i].y end
        mcx, mcy = mcx / #hull, mcy / #hull
        local poly = {}
        local pad = 34
        for i = 1, #hull do
          local dx, dy = hull[i].x - mcx, hull[i].y - mcy
          local len = math.sqrt(dx * dx + dy * dy)
          if len < 1 then len = 1 end
          poly[#poly + 1] = hull[i].x + (dx / len) * pad
          poly[#poly + 1] = hull[i].y + (dy / len) * pad
        end
        pcall(px.fill_polygon, poly, hex .. "42")
        pcall(px.polyline, poly, hex .. "aa", 2, true)
      end
    end

    -- 4. Major rivers: Yellow River (15 seg) & Yangtze River (15 seg) + Han tributary
    local yellow = {
      sx(0.06), sy(0.24), sx(0.12), sy(0.20), sx(0.19), sy(0.25), sx(0.25), sy(0.29),
      sx(0.31), sy(0.23), sx(0.36), sy(0.17), sx(0.42), sy(0.19), sx(0.46), sy(0.27),
      sx(0.50), sy(0.35), sx(0.57), sy(0.36), sx(0.64), sy(0.33), sx(0.71), sy(0.29),
      sx(0.77), sy(0.26), sx(0.83), sy(0.23), sx(0.89), sy(0.20), sx(0.95), sy(0.19),
    }
    pcall(px.polyline, yellow, "#3d6ea8cc", 4)
    pcall(px.polyline, yellow, "#7cb4f066", 1.5)

    local yangtze = {
      sx(0.06), sy(0.64), sx(0.12), sy(0.66), sx(0.18), sy(0.62), sx(0.24), sy(0.59),
      sx(0.31), sy(0.63), sx(0.37), sy(0.66), sx(0.43), sy(0.62), sx(0.49), sy(0.58),
      sx(0.56), sy(0.61), sx(0.62), sy(0.59), sx(0.69), sy(0.55), sx(0.75), sy(0.54),
      sx(0.81), sy(0.56), sx(0.87), sy(0.55), sx(0.93), sy(0.57), sx(0.99), sy(0.56),
    }
    pcall(px.polyline, yangtze, "#3d6ea8cc", 4)
    pcall(px.polyline, yangtze, "#7cb4f066", 1.5)

    local han_river = {
      sx(0.32), sy(0.40), sx(0.38), sy(0.45), sx(0.45), sy(0.49),
      sx(0.51), sy(0.53), sx(0.56), sy(0.60),
    }
    pcall(px.polyline, han_river, "#3d6ea8aa", 2.5)

    -- 5. Stylized mountain ridge clusters (11 ranges)
    local peaks = {
      { 0.10, 0.14 }, { 0.17, 0.12 }, { 0.24, 0.17 }, -- Qilian / NW
      { 0.16, 0.40 }, { 0.28, 0.42 },                 -- Qinling
      { 0.48, 0.12 }, { 0.54, 0.10 },                 -- Taihang
      { 0.14, 0.56 }, { 0.18, 0.74 },                 -- Bashu SW
      { 0.72, 0.74 }, { 0.78, 0.82 },                 -- Wuyi SE
    }
    for i = 1, #peaks do
      local mx, my = sx(peaks[i][1]), sy(peaks[i][2])
      local m1 = { mx - 16, my + 8, mx - 6, my - 10, mx + 2, my + 6, mx + 11, my - 8, mx + 20, my + 8 }
      local m_snow = { mx - 9, my - 4, mx - 6, my - 10, mx - 3, my - 4 }
      pcall(px.polyline, m1, "#6a5844cc", 2)
      pcall(px.polyline, m_snow, "#b8a88c88", 1.5)
    end

    -- 6. Roads (unique adjacency pairs, width 2)
    local seen = {}
    for a, ac in pairs(CD) do
      for _, b in ipairs(ac.adj) do
        local key = a < b and (a .. "|" .. b) or (b .. "|" .. a)
        if not seen[key] and CD[b] then
          seen[key] = true
          pcall(px.polyline, { cx(ac), cy(ac), cx(CD[b]), cy(CD[b]) }, "#c4b080aa", 2)
        end
      end
    end

    -- 7. Outer gold/bronze map frame
    pcall(px.round_rect, fx, fy_top, fw, fh_map, 10, "#b89c58cc", 2)

    -- 8. Cities: larger faction disc + castle-keep round_rect + capital pennant flag
    -- Note: Hangul city labels are drawn on the cell layer in draw_map() (zero tofu).
    for _, cid in ipairs(map_all_ids()) do
      local c = s.cities[cid]
      local d = CD[cid]
      if c then
        local x, y = cx(d), cy(d)
        local r = city_radius(d)
        local hex = c.fid and fchex(c.fid) or "#5a564e"
        -- dark shadow ring
        pcall(px.fill_circle, x, y, r + 2, "#0d0e12cc")
        -- main faction disc
        pcall(px.fill_circle, x, y, r, hex)
        -- inner castle-keep rounded square
        local kw = r * 0.92
        pcall(px.fill_round_rect, x - kw * 0.5, y - kw * 0.5, kw, kw, 2, "#1c1e26aa")
        pcall(px.round_rect, x - kw * 0.5, y - kw * 0.5, kw, kw, 2, "#f4e8c0cc", 1.2)
        -- capital gold ring + triangular pennant flag
        if c.fid then
          local fd = s.factions[c.fid]
          if fd and fd.capital == cid then
            pcall(px.round_rect, x - r - 4, y - r - 4, (r + 4) * 2, (r + 4) * 2, r + 4, "#e8c860", 2)
            local px0, py0 = x, y - r - 4
            pcall(px.polyline, { px0, py0, px0, py0 - 15 }, "#f4dc6c", 2)
            pcall(px.fill_polygon, { px0, py0 - 15, px0 + 13, py0 - 10, px0, py0 - 5 }, "#e8c860")
          end
        end
        -- selected city bright highlight
        if cid == G.map_cur then
          pcall(px.round_rect, x - r - 7, y - r - 7, (r + 7) * 2, (r + 7) * 2, r + 7, "#ffffff", 2.5)
        end
      end
    end

    -- 9. Thin gold divider lines framing header & footer (text is on cell layer)
    px.fill_rect(0, hh, pw, 2, "#b89c58cc")
    local fy = ph - fh
    px.fill_rect(0, fy, pw, 2, "#b89c58cc")
  end)
  return ok
end
M.px_frame = draw_map_px

-- Portrait image loader & cache (M-IMG-B) ------------------------------------
local PORTRAIT_CACHE = {}
local _plugin_dir_cache = nil

local function plugin_dir()
  if _plugin_dir_cache ~= nil then return _plugin_dir_cache end
  local dir = nil
  -- 1. Prefer debug.getinfo source (works in LuaJIT/Lua 5.1 where package.searchpath may be absent)
  if debug and type(debug.getinfo) == "function" then
    local info = debug.getinfo(1, "S")
    local src = info and info.source
    if type(src) == "string" and src:sub(1, 1) == "@" then
      local p = src:sub(2)
      dir = p:match("^(.*)[/\\][^/\\]+$")
    end
  end
  -- 2. Fallback: package.searchpath (Lua 5.2+ / LuaJIT with 5.2 compat)
  if (not dir or dir == "") and package and type(package.searchpath) == "function" then
    local ok, p = pcall(package.searchpath, "data.cities", package.path)
    if ok and type(p) == "string" then
      dir = p:match("^(.*)[/\\]data[/\\]cities%.lua$")
    end
  end
  _plugin_dir_cache = dir or ""
  return _plugin_dir_cache
end

local PORTRAIT_LG_CACHE = {}

local function load_portrait_from(px, cache, subdir, oid, default_w, default_h)
  if not px or not oid then return nil end
  local cached = cache[oid]
  if cached == false then return nil end
  if cached ~= nil then return cached end
  local dir = plugin_dir()
  local rel = subdir .. "/" .. oid .. ".png"
  local candidates = dir ~= "" and { dir .. "/" .. rel, rel } or { rel }
  for _, path in ipairs(candidates) do
    if type(px.load_image) == "function" then
      local ok, handle, nw, nh = pcall(px.load_image, path)
      if ok and handle then
        local entry = {
          handle = handle,
          w = (type(nw) == "number" and nw > 0) and nw or default_w,
          h = (type(nh) == "number" and nh > 0) and nh or default_h,
        }
        cache[oid] = entry
        return entry
      end
    end
  end
  cache[oid] = false
  return nil
end

local function load_portrait(px, oid)
  return load_portrait_from(px, PORTRAIT_CACHE, "data/portraits", oid, 144, 216)
end

local function load_portrait_lg(px, oid)
  return load_portrait_from(px, PORTRAIT_LG_CACHE, "data/portraits_lg", oid, 288, 432)
end

-- Scene event illustrations (512x384, 16-color): data/illustrations/<scene_id>.png
local ILLUS_CACHE = {}
local function load_illus(px, sid)
  return load_portrait_from(px, ILLUS_CACHE, "data/illustrations", sid, 512, 384)
end

-- Strict 1:1 portrait draw (no scaling -> pyro PxPrim::Image stays Nearest, zero bilinear blur).
-- Centers native (nw, nh) image inside box (x, y, w, h).
local function draw_portrait_card(px, oid, x, y, w, h, alpha, prefer_lg)
  if not px or type(px.image) ~= "function" then return false end
  local entry = nil
  if prefer_lg then
    local lg = load_portrait_lg(px, oid)
    if lg and lg.w <= w and lg.h <= h then
      entry = lg
    end
  end
  if not entry then
    entry = load_portrait(px, oid)
  end
  if not entry then return false end
  local cx = math.floor(x + (w - entry.w) * 0.5)
  local cy = math.floor(y + (h - entry.h) * 0.5)
  -- INVARIANT: always pass native (entry.w, entry.h) for 1:1 nearest-neighbor rendering
  local ok = pcall(px.image, entry.handle, cx, cy, entry.w, entry.h, alpha or 1.0)
  return ok
end
M.load_portrait = load_portrait
M.load_portrait_lg = load_portrait_lg

-- helper: generate concise Korean one-line profile for an officer
local function officer_profile(o, s)
  local d = o.def or {}
  local camp_names = {
    wei = "위", shu = "촉", wu = "오", other = "군웅",
    han = "한", dong = "동탁", yuan = "원소", gongsun = "공손",
  }
  local fid_name = (o.fid and s.factions[o.fid] and s.factions[o.fid].name) or (camp_names[d.camp] or "무소속")
  local ldr, war, intel, pol, chr = d.ldr or 0, d.war or 0, d.int or 0, d.pol or 0, d.chr or 0
  local role
  if war >= 85 and ldr >= 80 then role = "천하의 맹장형"
  elseif intel >= 88 and pol >= 80 then role = "왕좌의 참모·재상형"
  elseif intel >= 85 then role = "뛰어난 책사형"
  elseif ldr >= 85 then role = "군단 지휘관형"
  elseif war >= 80 then role = "선봉 무장형"
  elseif pol >= 80 then role = "내정 행정가형"
  elseif chr >= 85 then role = "덕망 높은 영주형"
  else role = "균형형 무관·문관" end
  local life = ""
  if d.born and d.died then life = string.format(" (%d~%d)", d.born, d.died)
  elseif d.born then life = string.format(" (%d년생)", d.born) end
  return string.format("%s 세력 소속 · %s%s", fid_name, role, life)
end
M.officer_profile = officer_profile

local function find_officer(s, oid)
  if not s or not oid then return nil end
  for _, o in ipairs(s.officers) do
    if o.id == oid then return o end
  end
  return nil
end

local function officer_age_str(d, year)
  if not d or not d.born or d.born <= 0 then return "미상" end
  local age = year - d.born
  if age < 0 or age > 120 then return "미상" end
  return age .. "세"
end

-- shared inspect modal geometry (used by both draw_inspect and draw_inspect_px)
local function inspect_geom(pw, ph, cols, rows)
  local CW, CH = pw / cols, ph / rows
  local pad_x = math.max(24, math.floor(pw * 0.06))
  local pad_y = math.max(24, math.floor(ph * 0.08))
  local bx, by = pad_x, pad_y
  local bw, bh = pw - pad_x * 2, ph - pad_y * 2
  local hh = math.max(36, math.floor(CH * 2.0))
  local inner_y = by + hh + 18
  local inner_h = bh - hh - 62
  local use_lg = (inner_h >= 432 and (bw * 0.42) >= 288)
  local port_w = use_lg and 288 or 144
  local port_h = use_lg and 432 or 216
  local port_x = bx + 24
  local port_y = inner_y + math.floor((inner_h - port_h) * 0.5)
  local fy = by + bh - 32
  local rx = port_x + port_w + 26
  local rw = math.max(140, (bx + bw - 22) - rx)
  local header_row = math.max(1, math.floor(by / CH) + 1)
  local header_col = math.max(1, math.floor((bx + 20) / CW) + 1)
  local info_col = math.max(1, math.floor(rx / CW) + 1)
  local info_row = math.max(header_row + 3, math.floor(inner_y / CH) + 1)
  local footer_row = math.min(rows, math.max(info_row + 12, math.floor(fy / CH) + 1))
  local bar_row0 = info_row + 5
  local row_step = (footer_row - bar_row0 >= 11) and 2 or 1
  local label_w_px = math.ceil(5.5 * CW)
  local val_w_px = math.ceil(5 * CW)
  local bar_x = (info_col - 1) * CW + label_w_px
  local bar_w = math.max(80, (bx + bw - 24) - bar_x - val_w_px)
  local val_col = math.max(info_col + 8, math.floor((bar_x + bar_w + CW * 0.6) / CW) + 1)
  return {
    CW = CW, CH = CH, bx = bx, by = by, bw = bw, bh = bh, hh = hh,
    use_lg = use_lg, port_x = port_x, port_y = port_y, port_w = port_w, port_h = port_h,
    fy = fy, rx = rx, rw = rw,
    header_row = header_row, header_col = header_col,
    info_col = info_col, info_row = info_row, footer_row = footer_row,
    bar_row0 = bar_row0, row_step = row_step,
    bar_x = bar_x, bar_w = bar_w, val_col = val_col,
  }
end

-- pixel-layer officer inspection card (M-INSPECT / v0.8.3)
-- Graphics ONLY on px layer (border, dividers, 1:1 portrait, stat bars);
-- all Hangul text is drawn on the cell layer in draw_inspect() so zero tofu.
local function draw_inspect_px()
  if not G.tab or not G.s or not G.inspect_oid then return false end
  local o = find_officer(G.s, G.inspect_oid)
  if not o then return false end
  local okpx, px = pcall(pyro.term.px, G.tab)
  if not okpx or not px then return false end
  local d = o.def or {}
  local ok = pcall(function()
    px.clear()
    local pw, ph = px.size()
    G.last_pw, G.last_ph = pw, ph
    local g = inspect_geom(pw, ph, G.cols, G.rows)
    local fcol = o.fid and fchex(o.fid) or "#c8ccd8"

    -- Outer gold modal frame (no opaque fill over cell text!)
    pcall(px.round_rect, g.bx, g.by, g.bw, g.bh, 12, "#b89c58cc", 2)
    -- Header divider stripe
    px.fill_rect(g.bx + 2, g.by + g.hh, g.bw - 4, 2, "#b89c58aa")

    -- Large 1:1 portrait on left (288x432 lg when it fits, else 144x216 centered)
    px.fill_rect(g.port_x + 4, g.port_y + 4, g.port_w, g.port_h, "#00000088")
    px.fill_rect(g.port_x - 2, g.port_y - 2, g.port_w + 4, g.port_h + 4, "#b89c58cc")
    px.fill_rect(g.port_x, g.port_y, g.port_w, g.port_h, "#1a1e28")
    if not draw_portrait_card(px, o.id, g.port_x, g.port_y, g.port_w, g.port_h, 1.0, g.use_lg) then
      pcall(px.fill_round_rect, g.port_x, g.port_y, g.port_w, g.port_h, 8, "#262b38")
      pcall(px.round_rect, g.port_x, g.port_y, g.port_w, g.port_h, 8, fcol, 2)
    end

    -- Stat bars aligned vertically to the cell rows drawn by draw_inspect()
    -- MC1: only draw stat bars on the "stat" tab; on "rel" tab draw relation score bars
    if (G.inspect_tab or "stat") ~= "rel" then
      local stats = {
        { val = d.ldr or 0, col = "#5aa0dc" },
        { val = d.war or 0, col = "#f06e6e" },
        { val = d.int or 0, col = "#6ef0c8" },
        { val = d.pol or 0, col = "#e5c07b" },
        { val = d.chr or 0, col = "#d2a8ff" },
      }
      local bar_h = math.max(10, math.min(18, math.floor(g.CH * 0.65)))
      for i = 1, #stats do
        local st = stats[i]
        local row = g.bar_row0 + (i - 1) * g.row_step
        local yy = math.floor((row - 1) * g.CH + (g.CH - bar_h) * 0.5)
        pcall(px.fill_round_rect, g.bar_x, yy, g.bar_w, bar_h, 4, "#252936")
        local fill_w = math.max(4, math.floor(g.bar_w * math.min(100, math.max(0, st.val)) / 100))
        pcall(px.fill_round_rect, g.bar_x, yy, fill_w, bar_h, 4, st.col)
      end
    end

    -- Footer divider line
    px.fill_rect(g.bx + 2, g.fy - 6, g.bw - 4, 1, "#6b5d3f88")
  end)
  return ok
end
M.px_inspect = draw_inspect_px

-- M9: Large-screen dialogue & choice event modal (px frame + 2 portraits, zero px.text Hangul)
local function dialogue_geom(pw, ph, cols, rows)
  local CW, CH = pw / cols, ph / rows
  local pad_x = math.max(18, math.floor(pw * 0.04))
  local pad_y = math.max(14, math.floor(ph * 0.05))
  local bx, by = pad_x, pad_y
  local bw, bh = pw - pad_x * 2, ph - pad_y * 2
  local hh = math.max(24, math.floor(CH * 1.35))
  local box_h = math.max(76, math.floor(CH * 4.2))
  local box_y = by + bh - box_h - 6
  local port_area_y = by + hh + 6
  local port_area_h = math.max(80, box_y - port_area_y - 6)
  local use_lg = (port_area_h >= 432 and bw >= 640)
  local pw_card = use_lg and 288 or 144
  local ph_card = use_lg and 432 or 216
  local show_ports = (port_area_h >= 190 and bw >= 340)
  local left_x = bx + 20
  local right_x = bx + bw - pw_card - 20
  local port_y = port_area_y + math.floor((port_area_h - ph_card) * 0.5)
  local hdr_row = math.max(1, math.floor(by / CH) + 1)
  local hdr_col = math.max(1, math.floor((bx + 16) / CW) + 1)
  local text_row = math.min(rows - 3, math.max(hdr_row + 3, math.floor(box_y / CH) + 1))
  local text_col = math.max(1, math.floor((bx + 16) / CW) + 1)
  return {
    CW = CW, CH = CH, bx = bx, by = by, bw = bw, bh = bh, hh = hh,
    box_y = box_y, box_h = box_h, use_lg = use_lg, show_ports = show_ports,
    pw_card = pw_card, ph_card = ph_card, left_x = left_x, right_x = right_x, port_y = port_y,
    hdr_row = hdr_row, hdr_col = hdr_col, text_row = text_row, text_col = text_col,
  }
end

local function draw_dialogue_px()
  if not G.tab or not G.s or not G.s.pending_dialogue then return false end
  local okpx, px = pcall(pyro.term.px, G.tab)
  if not okpx or not px then return false end
  local dlg = G.s.pending_dialogue
  local ok = pcall(function()
    px.clear()
    local pw, ph = px.size()
    G.last_pw, G.last_ph = pw, ph
    local g = dialogue_geom(pw, ph, G.cols, G.rows)
    -- Double gold frame (no opaque fill over cell text!)
    pcall(px.round_rect, g.bx, g.by, g.bw, g.bh, 12, "#ffd400cc", 2)
    pcall(px.round_rect, g.bx + 3, g.by + 3, g.bw - 6, g.bh - 6, 10, "#b89c58aa", 1.5)
    -- Header divider
    px.fill_rect(g.bx + 4, g.by + g.hh, g.bw - 8, 2, "#b89c58cc")
    -- Dialogue box border
    pcall(px.round_rect, g.bx + 10, g.box_y, g.bw - 20, g.box_h, 8, "#b89c58cc", 1.5)

    -- Scene illustration behind portraits (1:1 native, no scaling -> nearest pixels stay sharp)
    if dlg.id then
      local illus = load_illus(px, dlg.id)
      local area_h = g.box_y - g.port_area_y - 8
      if illus and illus.w <= g.bw - 16 and illus.h <= area_h then
        local ix = math.floor(g.bx + (g.bw - illus.w) * 0.5)
        local iy = g.port_area_y + math.floor((area_h - illus.h) * 0.5)
        pcall(px.image, illus.handle, ix, iy, illus.w, illus.h, 1.0)
      end
    end

    -- Left & right 1:1 portraits (lg when room allows, else 144x216; placeholder box if missing)
    local who = dlg.who or {}
    local lines = dlg.lines or {}
    local cur_line = lines[dlg.line_idx or 1] or {}
    local active_who = cur_line.who or who[1]
    if g.show_ports then
      local left_id = who[1]
      local right_id = who[2]
      if left_id then
        local hi = (active_who == left_id)
        px.fill_rect(g.left_x - 2, g.port_y - 2, g.pw_card + 4, g.ph_card + 4, hi and "#ffd400cc" or "#5a564eaa")
        px.fill_rect(g.left_x, g.port_y, g.pw_card, g.ph_card, "#1a1e28")
        if not draw_portrait_card(px, left_id, g.left_x, g.port_y, g.pw_card, g.ph_card, hi and 1.0 or 0.65, g.use_lg) then
          pcall(px.round_rect, g.left_x, g.port_y, g.pw_card, g.ph_card, 6, "#8b949e", 2)
        end
      end
      if right_id then
        local hi = (active_who == right_id)
        px.fill_rect(g.right_x - 2, g.port_y - 2, g.pw_card + 4, g.ph_card + 4, hi and "#ffd400cc" or "#5a564eaa")
        px.fill_rect(g.right_x, g.port_y, g.pw_card, g.ph_card, "#1a1e28")
        if not draw_portrait_card(px, right_id, g.right_x, g.port_y, g.pw_card, g.ph_card, hi and 1.0 or 0.65, g.use_lg) then
          pcall(px.round_rect, g.right_x, g.port_y, g.pw_card, g.ph_card, 6, "#8b949e", 2)
        end
      end
    end
  end)
  return ok
end
M.px_dialogue = draw_dialogue_px

-- pixel header divider + 1:1 portrait card for domestic / city screen (v0.8.3)
-- Header/message/quit-confirm Hangul text stays exclusively on the cell layer.
local function draw_city_px()
  if not G.tab or not G.s then return false end
  local okpx, px = pcall(pyro.term.px, G.tab)
  if not okpx or not px then return false end
  local s = G.s
  local ok = pcall(function()
    px.clear()
    local pw, ph = px.size()
    G.last_pw, G.last_ph = pw, ph
    local CW, CH = pw / G.cols, ph / G.rows
    -- Gold divider line strictly under row 2 (rows 1..2 cell header stays fully readable!)
    local hh = math.floor(CH * 2.0)
    px.fill_rect(0, hh, pw, 2, "#6b5d3faa")

    -- Lead officer portrait card in upper-right panel area (exact 1:1 px.image)
    local cid = G.sel_list and G.sel_list[G.sel]
    if cid and s.cities[cid] then
      local offs = engine.officers_of(s, cid)
      if #offs > 0 then
        table.sort(offs, function(a, b)
          local sa = (a.def.ldr or 0) + (a.def.war or 0) + (a.def.int or 0) + (a.def.pol or 0) + (a.def.chr or 0)
          local sb = (b.def.ldr or 0) + (b.def.war or 0) + (b.def.int or 0) + (b.def.pol or 0) + (b.def.chr or 0)
          return sa > sb
        end)
        local lead = offs[1]
        local card_oid = nil
        if lead and load_portrait(px, lead.id) then
          card_oid = lead.id
        else
          for _, o in ipairs(offs) do
            if load_portrait(px, o.id) then card_oid = o.id; break end
          end
        end
        if not card_oid then
          local scf = data().scenario.factions[s.player_fid]
          if scf and scf.ruler and load_portrait(px, scf.ruler) then
            card_oid = scf.ruler
          end
        end
        if card_oid then
          -- Exact 1:1 native 144x216 card (zero scaling -> razor-sharp pixels)
          local card_w, card_h = 144, 216
          local card_x = math.max(0, pw - card_w - math.floor(CW * 1.5))
          local card_y = math.floor(hh + 14)
          px.fill_rect(card_x + 4, card_y + 4, card_w, card_h, "#00000066")
          px.fill_rect(card_x - 2, card_y - 2, card_w + 4, card_h + 4, "#b89c58cc")
          px.fill_rect(card_x, card_y, card_w, card_h, "#1a1e28")
          draw_portrait_card(px, card_oid, card_x, card_y, card_w, card_h, 1.0, false)
        end
      end
    end

    -- Subtle gold accent line for message / quit confirm (text renders cleanly on cell layer)
    if (G.mode == "msg" and G.msg ~= "") or G.mode == "quit_confirm" then
      local my = math.floor(ph * 0.78)
      px.fill_rect(0, my, pw, 2, "#e5c07bcc")
    end
  end)
  return ok
end
M.px_city_header = draw_city_px

local function map_move(dir)
  local CD = data().cities
  local cur = G.map_cur and CD[G.map_cur] and G.map_cur or cur_cid()
  if not cur then return end
  local bx, by = CD[cur].x, CD[cur].y
  local best, bestsc = nil, nil
  for _, cid in ipairs(map_all_ids()) do
    if cid ~= cur then
      local dx, dy = CD[cid].x - bx, CD[cid].y - by
      local ok, sc
      if dir == "right" then ok = dx > 20; sc = dx + 3 * math.abs(dy)
      elseif dir == "left" then ok = dx < -20; sc = -dx + 3 * math.abs(dy)
      elseif dir == "down" then ok = dy > 20; sc = dy + 3 * math.abs(dx)
      else ok = dy < -20; sc = -dy + 3 * math.abs(dx) end
      if ok and (not bestsc or sc < bestsc) then best, bestsc = cid, sc end
    end
  end
  if best then G.map_cur = best end
end

local function draw_map()
  local s, CD = G.s, data().cities
  if not G.map_cur or not CD[G.map_cur] then G.map_cur = (G.sel_list and G.sel_list[G.sel]) or map_all_ids()[1] end
  -- Full-pixel map mode: render ALL Hangul header/footer/city labels on the
  -- terminal cell layer so zero tofu appears (pyro px.text lacks Hangul font).
  if G.px_on then
    local season = engine.SEASONS[math.floor((s.month - 1) / 3) + 1]
    local f = s.factions[s.player_fid]
    local hdr = string.format(
      "전략 지도  |  V ROTTK %s세력  |  %d년 %s  |  금 %d  |  도시 %d  |  종료: Q",
      f.name, s.year, season, f.gold, #engine.cities_of(s, s.player_fid)
    )
    put(1, 2, BOLD .. GOLD .. hdr .. RESET)
    -- Bottom 2 rows: selected city stats & adjacent cities
    local cid = G.map_cur
    local c = cid and s.cities[cid]
    if c then
      local own = c.fid and s.factions[c.fid].name or "무주"
      local colr = c.fid and fc(c.fid) or DIM
      local line1 = clip(string.format(
        "%s (%s) 병%d 농%d 상%d 성%d",
        CD[cid].name, own, c.troops, c.farm, c.trade, c.defi
      ), G.cols - 3)
      local adjn = {}
      for _, n in ipairs(CD[cid].adj) do adjn[#adjn + 1] = CD[n].name end
      local line2 = clip("인접: " .. table.concat(adjn, ",") .. " [←↑↓→ Enter a m/Esc]", G.cols - 3)
      put(G.rows - 1, 2, BOLD .. colr .. line1 .. RESET)
      put(G.rows, 2, DIM .. line2 .. RESET)
    end
    return
  end
  -- Fallback cell-only map when pixel layer is unavailable
  draw_common_head()
  put(4, 1, BOLD .. GOLD .. "전략 지도" .. RESET .. DIM .. "  ←↑↓→ 이동  Enter 내 영토 선택  a 이 도시에서 공격  m/Esc 닫기" .. RESET)
  local occ = {}
  local function take(row, x1, x2)
    occ[row] = occ[row] or {}
    for x = x1, x2 do if occ[row][x] then return false end end
    for x = x1, x2 do occ[row][x] = true end
    return true
  end
  for _, cid in ipairs(map_all_ids()) do
    local c = s.cities[cid]
    if c then
      local col, row = map_xy(CD[cid])
      local colr = c.fid and fc(c.fid) or DIM
      local nm = CD[cid].name
      local mark = cid == G.map_cur and "▸" or " "
      if take(row, col - 1, col + dwidth(nm)) then
        put(row, col - 1, (cid == G.map_cur and BOLD or "") .. colr .. mark .. nm .. RESET)
      end
    end
  end
  local seen = {}
  for a, ac in pairs(CD) do
    for _, b in ipairs(ac.adj) do
      local key = a < b and (a .. "|" .. b) or (b .. "|" .. a)
      if not seen[key] and CD[b] then
        seen[key] = true
        local bc = CD[b]
        local x1, y1 = map_xy(ac)
        local x2, y2 = map_xy(bc)
        local steps = math.max(math.abs(x2 - x1), math.abs(y2 - y1))
        if steps > 2 then
          local g = (math.abs(x2 - x1) > 2 * math.abs(y2 - y1)) and "─"
            or (math.abs(y2 - y1) > 2 * math.abs(x2 - x1) and "│" or "·")
          for i = 2, steps - 2 do
            local pxx = x1 + math.floor((x2 - x1) * i / steps)
            local pyy = y1 + math.floor((y2 - y1) * i / steps)
            if take(pyy, pxx, pxx) then put(pyy, pxx, DIM .. g .. RESET) end
          end
        end
      end
    end
  end
  -- cursor city info footer
  local cid = G.map_cur
  local c = s.cities[cid]
  if c then
    local own = c.fid and s.factions[c.fid].name or "무주"
    local colr = c.fid and fc(c.fid) or DIM
    put(G.rows - 6, 1, BOLD .. colr .. CD[cid].name .. " " .. own .. RESET
        .. WHITE .. string.format("  병%d 농%d 상%d 성%d", c.troops, c.farm, c.trade, c.defi) .. RESET)
    local adjn = {}
    for _, n in ipairs(CD[cid].adj) do
      local oc = s.cities[n]
      adjn[#adjn+1] = (oc and oc.fid == s.player_fid and OKC or "") .. CD[n].name .. (oc and oc.fid == s.player_fid and RESET or "")
    end
    put(G.rows - 5, 1, DIM .. "인접: " .. RESET .. table.concat(adjn, " "))
  end
end

local function stat_bar_ascii(val, width)
  local w = width or 20
  local n = math.floor(math.max(0, math.min(100, val or 0)) * w / 100 + 0.5)
  return string.rep("■", n) .. string.rep("·", w - n)
end

local function draw_inspect()
  local s = G.s
  local o = find_officer(s, G.inspect_oid)
  if not o then
    draw_common_head()
    put(5, 4, WARN .. "장수 정보를 찾을 수 없습니다. (ESC 닫기)" .. RESET)
    return
  end
  local d = o.def or {}
  local fcol = o.fid and fc(o.fid) or DIM
  local fname = (o.fid and s.factions[o.fid] and s.factions[o.fid].name) or "무소속"
  local cname = (o.city and data().cities[o.city] and data().cities[o.city].name) or "미상"
  local zi_str = (d.zi and d.zi ~= "") and (" (자 " .. d.zi .. ")") or ""
  local age_str = officer_age_str(d, s.year)
  local wound_str = (o.wound and o.wound > 0) and ("부상 " .. o.wound .. "턴") or "건강"
  local status_str = (o.status == "alive") and "활동" or tostring(o.status or "미상")

  local tab = G.inspect_tab or "stat"
  local tab_hdr = (tab == "rel") and "  [능력]  ▸관계◂" or "  ▸능력◂  [관계]"
  local rels = (engine.relations_of and engine.relations_of(s, o.id)) or {}

  if G.px_on then
    local pw = G.last_pw or (G.cols * 9)
    local ph = G.last_ph or (G.rows * 20)
    local g = inspect_geom(pw, ph, G.cols, G.rows)
    local max_hdr = math.max(10, G.cols - g.header_col - 1)
    local max_info = math.max(10, G.cols - g.info_col - 1)
    put(g.header_row, g.header_col, BOLD .. GOLD .. clip((d.name or o.id) .. zi_str .. " — 장수 상세" .. tab_hdr, max_hdr) .. RESET)
    put(g.info_row, g.info_col, fcol .. clip(string.format("%s세력 · %s · %s", fname, cname, status_str), max_info) .. RESET)
    local st_str = ((o.stress or 0) > 0) and string.format(" · 스트레스 %d", o.stress) or ""
    put(g.info_row + 1, g.info_col, WHITE .. clip(string.format("나이 %s · 충성 %d · 공적 %d · %s%s", age_str, o.loyal or 0, o.xp or 0, wound_str, st_str), max_info) .. RESET)
    if tab == "rel" then
      local pos_n, neg_n = 0, 0
      for _, rl in ipairs(rels) do
        if rl.score > 0 then pos_n = pos_n + 1 elseif rl.score < 0 then neg_n = neg_n + 1 end
      end
      put(g.info_row + 2, g.info_col, GOLD .. clip(string.format("인물 관계 총 %d명 (우호 %d · 적대 %d)", #rels, pos_n, neg_n), max_info) .. RESET)
      local max_rows = math.max(3, g.footer_row - (g.info_row + 4))
      if #rels == 0 then
        put(g.info_row + 4, g.info_col, DIM .. "등록된 특별 관계가 없습니다." .. RESET)
      else
        for i = 1, math.min(#rels, max_rows) do
          local rl = rels[i]
          local scol = (rl.score >= 30) and OKC or ((rl.score <= -20) and WARN or WHITE)
          local ttag = (#rl.type_labels > 0) and ("[" .. table.concat(rl.type_labels, "·") .. "]") or ("[" .. rl.label .. "]")
          local note_s = rl.note and (" — " .. rl.note) or ""
          local line = string.format("%s %s %+d%s", rl.name, ttag, rl.score, note_s)
          put(g.info_row + 3 + i, g.info_col, scol .. clip(line, max_info) .. RESET)
        end
      end
    else
      local tr = o.traits
      if tr then
        local tr_str = string.format("야심%d 무용%d 책략%d 인덕%d 낭만%d 신중%d",
          tr.ambition or 6, tr.valour or 6, tr.cunning or 6, tr.benevolence or 6, tr.romantic or 6, tr.caution or 6)
        put(g.info_row + 2, g.info_col, GOLD .. clip(tr_str, max_info) .. RESET)
      else
        put(g.info_row + 2, g.info_col, DIM .. clip(officer_profile(o, s), max_info) .. RESET)
      end
      local stats = {
        { label = "통솔", val = d.ldr or 0 },
        { label = "무력", val = d.war or 0 },
        { label = "지력", val = d.int or 0 },
        { label = "정치", val = d.pol or 0 },
        { label = "매력", val = d.chr or 0 },
      }
      for i = 1, #stats do
        local st = stats[i]
        local row = g.bar_row0 + (i - 1) * g.row_step
        put(row, g.info_col, WHITE .. st.label .. RESET)
        put(row, g.val_col, BOLD .. WHITE .. string.format("%3d", st.val) .. RESET)
      end
    end
    put(g.footer_row, g.header_col, DIM .. clip("[Tab/R] 능력·관계 탭  [↑↓/jk] 이전·다음  [ESC/Enter/클릭] 닫기  [Q] 종료", max_hdr) .. RESET)
    return
  end

  draw_common_head()
  put(4, 4, BOLD .. GOLD .. "장수 상세 — " .. (d.name or o.id) .. zi_str .. tab_hdr .. RESET)
  put(6, 4, fcol .. "소속: " .. fname .. "세력" .. RESET .. "   거처: " .. cname .. "   상태: " .. tostring(o.status or "alive"))
  put(7, 4, WHITE .. string.format("나이: %s   충성도: %d   공적: %d   컨디션: %s", age_str, o.loyal or 0, o.xp or 0, wound_str) .. RESET)
  if tab == "rel" then
    local pos_n, neg_n = 0, 0
    for _, rl in ipairs(rels) do
      if rl.score > 0 then pos_n = pos_n + 1 elseif rl.score < 0 then neg_n = neg_n + 1 end
    end
    put(9, 4, GOLD .. string.format("인물 관계 총 %d명 (우호 %d · 적대 %d)", #rels, pos_n, neg_n) .. RESET)
    if #rels == 0 then
      put(11, 4, DIM .. "등록된 특별 관계가 없습니다." .. RESET)
    else
      for i = 1, math.min(#rels, 8) do
        local rl = rels[i]
        local scol = (rl.score >= 30) and OKC or ((rl.score <= -20) and WARN or WHITE)
        local ttag = (#rl.type_labels > 0) and ("[" .. table.concat(rl.type_labels, "·") .. "]") or ("[" .. rl.label .. "]")
        local note_s = rl.note and (" — " .. rl.note) or ""
        put(10 + i, 4, scol .. string.format("%s %s %+d%s", rl.name, ttag, rl.score, note_s) .. RESET)
      end
    end
  else
    put(9, 4, DIM .. officer_profile(o, s) .. RESET)
    put(11, 4, string.format("통솔 %3d  %s", d.ldr or 0, stat_bar_ascii(d.ldr, 20)))
    put(12, 4, string.format("무력 %3d  %s", d.war or 0, stat_bar_ascii(d.war, 20)))
    put(13, 4, string.format("지력 %3d  %s", d.int or 0, stat_bar_ascii(d.int, 20)))
    put(14, 4, string.format("정치 %3d  %s", d.pol or 0, stat_bar_ascii(d.pol, 20)))
    put(15, 4, string.format("매력 %3d  %s", d.chr or 0, stat_bar_ascii(d.chr, 20)))
  end
  put(19, 4, DIM .. "[Tab/R] 능력·관계 탭   [↑↓/jk] 이전·다음 장수   [ESC/Enter/클릭] 닫기   [Q] 종료" .. RESET)
end

local function draw_dialogue_cell()
  local s = G.s
  local dlg = s and s.pending_dialogue
  if not dlg then return end
  local pw = G.last_pw or (G.cols * 9)
  local ph = G.last_ph or (G.rows * 20)
  local g = dialogue_geom(pw, ph, G.cols, G.rows)
  local max_w = math.max(18, G.cols - g.text_col - 2)
  local hdr = string.format("[명장면 %d년] %s", dlg.year or s.year, dlg.title or "이벤트")
  put(g.hdr_row, g.hdr_col, BOLD .. GOLD .. clip(hdr, max_w) .. RESET)

  local lines = dlg.lines or {}
  local idx = dlg.line_idx or 1
  if idx < 1 then idx = 1 elseif idx > #lines then idx = #lines end
  local ln = lines[idx] or {}
  local spk = ln.who and find_officer(s, ln.who)
  local spk_name = (spk and spk.def and spk.def.name) or ln.who or "나레이션"
  local show_choices = (type(dlg.choices) == "table" and #dlg.choices > 0 and idx >= #lines)

  put(g.text_row, g.text_col, BOLD .. GOLD .. clip(spk_name, 16) .. RESET .. DIM .. string.format(" (%d/%d)", idx, math.max(1, #lines)) .. RESET)
  put(g.text_row + 1, g.text_col, WHITE .. clip(ln.text or "", max_w) .. RESET)

  if show_choices then
    local cidx = dlg.choice_idx or 1
    local pf = s.factions[s.player_fid]
    local ruler = pf and pf.ruler and find_officer(s, pf.ruler)
    for i = 1, math.min(#dlg.choices, 3) do
      local ch = dlg.choices[i]
      local ok_tr = (not engine.trait_cond_ok) or engine.trait_cond_ok(ch.cond, ruler and ruler.traits)
      local ok_req, req_reason = true, nil
      if ch.requirement and engine.eval_requirement then
        ok_req, req_reason = engine.eval_requirement(s, ch.requirement, ruler)
      end
      local allowed = ok_tr and ok_req
      local label = ch.text or ""
      if not ok_req then
        label = label .. " [불가: " .. (req_reason or "조건 미달") .. "]"
      elseif not ok_tr then
        label = "(기질미달) " .. label
      end
      local col = allowed and ((i == cidx) and GOLD or WHITE) or DIM
      local mark = (i == cidx) and "▸ " or "  "
      put(g.text_row + 1 + i, g.text_col, col .. mark .. clip(label, max_w - 4) .. RESET)
    end
  else
    put(g.text_row + 3, g.text_col, DIM .. "[Enter/Space] 다음   [Esc] 닫기" .. RESET)
  end
end

local DEL_TASKS = {
  { id = "farm", label = "농업 위임 (금150)" },
  { id = "trade", label = "상업 위임 (금150)" },
  { id = "recruit", label = "병영 위임 (금250)" },
  { id = "fortify", label = "치안/축성 (금150)" },
  { id = "search", label = "인재 수색 (무료)" },
}
local BLD_LIST = { "market", "hospital", "barracks", "shrine", "civil" }

local function city_bld_badges(c)
  if not c or not c.buildings then return "" end
  local tags = {}
  if c.buildings.market then tags[#tags + 1] = "시" end
  if c.buildings.hospital then tags[#tags + 1] = "병" end
  if c.buildings.barracks then tags[#tags + 1] = "영" end
  if c.buildings.shrine then tags[#tags + 1] = "제" end
  if c.buildings.civil then tags[#tags + 1] = "토" end
  return #tags > 0 and ("[" .. table.concat(tags, "") .. "]") or ""
end

local function draw_play()
  if G.mode == "map" then draw_map(); return end
  if G.mode == "inspect" then draw_inspect(); return end
  if G.mode == "dialogue" then draw_dialogue_cell(); return end
  local s = G.s
  draw_common_head()

  -- city list starts at row 5 (strictly clear of 2-row header bar, M-FIXBAR)
  local ids = city_list_ids()
  G.sel_list = ids
  if G.sel > #ids then G.sel = #ids end
  local maxrows = math.max(4, math.min(G.rows - 10, 24))
  put(4, LIST_X, BOLD .. GOLD .. "보유 도시" .. RESET)
  for i = 1, math.min(#ids, maxrows) do
    local cid = ids[i]
    local c = s.cities[cid]
    local d = data().cities[cid]
    local y = 4 + i
    local mark = (i == G.sel) and (G.mode == "play" and OKC or DIM) or WHITE
    local lv = engine.city_dev_level and engine.city_dev_level(c) or 1
    put(y, LIST_X, (i == G.sel) and "▸" or " ")
    put(y, LIST_X + 1, mark .. pad(d.name, 10) .. RESET
        .. DIM .. string.format("Lv%d 병%5d 농%d 상%d 성%d", lv, c.troops, c.farm, c.trade, c.defi) .. RESET
        .. (city_bld_badges(c) ~= "" and (GOLD .. city_bld_badges(c) .. RESET) or "")
        .. (c.used and (WARN .. " 완료") or ""))
  end

  -- detail of selected city (header at row 4, officers at rows 5..)
  G.det_offs = {}
  local cid = ids[G.sel]
  if cid then
    local offs = {}
    local nwound = 0
    for _, o in ipairs(s.officers) do
      if o.status == "alive" and o.city == cid and o.wound and o.wound > 0 then nwound = nwound + 1 end
    end
    for _, o in ipairs(engine.officers_of(s, cid)) do offs[#offs+1] = o end
    table.sort(offs, function(a, b) return a.def.war > b.def.war end)
    G.det_offs = offs
    local y = 4
    put(y, DET_X, BOLD .. WHITE .. data().cities[cid].name .. " 주둔 " .. #offs .. "명"
        .. (nwound > 0 and (WARN .. " 부상 " .. nwound .. "명" .. RESET) or "")
        .. DIM .. " (클릭/i 상세)" .. RESET)
    for j = 1, math.min(#offs, 12) do
      local o = offs[j]
      local loy = o.loyal
      local col = loy < 45 and WARN or (loy > 80 and OKC or WHITE)
      put(y + j, DET_X, pad(o.def.name, 10) .. col .. string.format("충%-3d", loy) .. RESET
          .. DIM .. string.format("통%2d 무%2d 지%2d 정%2d 매%2d", o.def.ldr, o.def.war, o.def.int, o.def.pol, o.def.chr) .. RESET)
    end
  end

  -- command help / mode panels (header at row 4, clear of header bar)
  local y = 4
  if G.mode == "play" then
    put(y, CMD_X, BOLD .. GOLD .. "명령" .. RESET); y = y + 1
    for _, h in ipairs({
      "↑↓/j k  도시 선택",
      "r 징병  f 농림  c 상업  g 축성",
      "a 공격  d 외교  t 턴 종료",
      "p 위임  b 건물  e 명장면",
      "m 지도  i 상세  w 수송",
      "S 저장  L 불러오기  Q 종료",
    }) do put(y, CMD_X, WHITE .. h .. RESET); y = y + 1 end
    if G.msg ~= "" then put(y + 1, CMD_X, OKC .. clip(G.msg, 48) .. RESET) end
  elseif G.mode == "delegate" then
    put(y, CMD_X, BOLD .. GOLD .. "내정 위임 (1~5 업무, Enter)" .. RESET); y = y + 1
    local t_idx = G.del_task or 1
    for i, tk in ipairs(DEL_TASKS) do
      put(y, CMD_X, (i == t_idx and (OKC .. "▸ ") or (DIM .. "  ")) .. i .. " " .. tk.label .. RESET); y = y + 1
    end
    local offs = G.det_offs or {}
    local oi = math.max(1, math.min(math.max(1, #offs), G.del_off or 1))
    local oo = offs[oi]
    put(y + 1, CMD_X, WHITE .. "담당: " .. (oo and oo.def.name or "없음") .. " (↑↓)" .. RESET)
    put(y + 2, CMD_X, DIM .. "Enter 위임  Esc 취소" .. RESET)
  elseif G.mode == "build" then
    local cid = G.sel_list and G.sel_list[G.sel]
    local c = cid and s.cities[cid]
    local BLD_DESC = {
      market = "+금35/턴", hospital = "+사기2/턴", barracks = "+징병15%",
      shrine = "+정통1/턴", civil = "+내정6/+개발P",
    }
    put(y, CMD_X, BOLD .. GOLD .. string.format("도시 건물 (개발P:%d)", c and (c.dev_pts or 0) or 0) .. RESET); y = y + 1
    for i, bkey in ipairs(BLD_LIST) do
      local built = c and c.buildings and c.buildings[bkey]
      local lbl = engine.BUILDING_LABEL and engine.BUILDING_LABEL[bkey] or bkey
      local cost = engine.BUILDING_COST and engine.BUILDING_COST[bkey] or 250
      put(y, CMD_X, (built and OKC or WHITE) .. i .. " " .. lbl .. " " .. (BLD_DESC[bkey] or "") .. (built and " [완공]" or (" 금" .. cost)) .. RESET); y = y + 1
    end
    put(y + 1, CMD_X, DIM .. "1~5 건설  Esc 취소" .. RESET)
  elseif G.mode == "attack" then
    put(y, CMD_X, BOLD .. WARN .. "공격 목표 " .. data().cities[G.atk_from].name .. " →" .. RESET); y = y + 1
    for i = 1, math.min(#G.atk_list, 18) do
      local nc = s.cities[G.atk_list[i]]
      local fn = nc.fid and s.factions[nc.fid].name or "무주"
      put(y + i, CMD_X, (i == G.atk_sel and "▸" or " ")
          .. (nc.fid and fc(nc.fid) or DIM) .. pad(data().cities[G.atk_list[i]].name, 10)
          .. (nc.fid and fc(nc.fid) or DIM) .. pad(fn, 8) .. RESET
          .. DIM .. "병" .. nc.troops .. RESET)
    end
    put(y + 20, CMD_X, DIM .. "Enter 출병  Esc 취소" .. RESET)
  elseif G.mode == "diplo" then
    put(y, CMD_X, BOLD .. OKC .. "외교" .. RESET); y = y + 1
    for i = 1, math.min(#G.dip_list, 12) do
      local fid = G.dip_list[i]
      local f = s.factions[fid]
      local st = s.factions[s.player_fid].wars[fid] and WARN .. "교전" or (s.factions[s.player_fid].allies[fid] and OKC .. "동맹" or DIM .. "통로")
      put(y + i, CMD_X, (i == G.dip_sel and "▸" or " ") .. fc(fid) .. pad(f.name, 8) .. RESET .. st .. RESET
          .. DIM .. "  도시" .. #engine.cities_of(s, fid) .. " 병" .. engine.troops_of_fid(s, fid) .. RESET)
    end
    put(y + 13, CMD_X, DIM .. "a 동맹  t 휴전  w 선전포고  Esc 취소" .. RESET)
  elseif G.mode == "quit_confirm" then
    put(y, CMD_X, BOLD .. WARN .. "종료하시겠습니까? (Y/N)" .. RESET)
    put(y + 1, CMD_X, DIM .. "Y 예(탭 닫기)  /  N·Esc 아니오" .. RESET)
  elseif G.mode == "msg" then
    put(y, CMD_X, BOLD .. WARN .. "!" .. RESET .. " " .. WARN .. clip(G.msg, 46) .. RESET)
    put(y + 1, CMD_X, DIM .. "아무 키나" .. RESET)
  end

  -- log tail
  local ly = G.rows - 5
  for i = 1, 5 do
    local e = s.log[i]
    if e then
      put(ly + i, 1, (LOGKIND[e.kind] or DIM) .. string.format("%d/%2d ", e.y, e.m) .. clip(e.text, G.cols - 8) .. RESET)
    end
  end
end

local function draw_start()
  put(2, 4, BOLD .. GOLD .. "V ROTTK   (V삼국지)" .. RESET)
  put(3, 4, DIM .. "벡터 그래픽 삼국지 대전략 시뮬레이션 — pyro 워크에어 플러그인" .. RESET)
  put(5, 4, WHITE .. "세력을 선택하세요 (1-9,0,Q,W):" .. RESET)
  for i, fid in ipairs(FACTION_ORDER) do
    local f = data().scenario.factions[fid]
    local col = fc(fid)
    put(6 + math.floor((i - 1) / 4) * 2, 4 + ((i - 1) % 4) * 18,
        col .. string.format("%s %s", tostring(i <= 9 and i or ({ "0", "Q", "W" })[i - 9]), f.name) .. RESET)
    put(7 + math.floor((i - 1) / 4) * 2, 4 + ((i - 1) % 4) * 18,
        DIM .. f.ruler .. "  도시" .. (function()
          local n = 0
          for _, c in pairs(data().scenario.cities) do if c == fid then n = n + 1 end end
          return n end)() .. RESET)
  end
  local hl = G.faction_ix
  put(11, 4, fc(FACTION_ORDER[hl]) .. "선택: " .. data().scenario.factions[FACTION_ORDER[hl]].name .. "세력" .. RESET)
  put(13, 4, WHITE .. "사실 이벤트 [h]: " .. GOLD .. HIST_NAMES[G.historic] .. RESET
      .. DIM .. "  (0=자유 1=준역사 2=역사)" .. RESET)
  put(15, 4, BOLD .. OKC .. "Enter 시작" .. RESET .. "   Esc 닫기")
end

local function flush()
  if not G.tab then return end
  local out = { "\27[H\27[2J" }
  for y = 1, G.rows do
    local r = render_row(y)
    if r then
      out[#out + 1] = "\27[" .. y .. ";1H" .. r .. "\27[K"
    end
  end
  for y = 1, G.rows do LINES[y] = nil end
  pcall(pyro.term.write, G.tab, table.concat(out))
end
M.flush = flush
M.clear_lines = function() for y = 1, #LINES do LINES[y] = nil end end

-- commands -------------------------------------------------------------------
local function set_msg(m) G.msg = m; G.mode = "msg" end

local function cur_cid() return G.sel_list[G.sel] end

local function do_cmd(t, extra)
  local s = G.s
  local cmd = { type = t, fid = s.player_fid }
  for k, v in pairs(extra or {}) do cmd[k] = v end
  if (t == "devfarm" or t == "devtrade" or t == "fortify" or t == "recruit") and not cmd.officer then
    local best = engine.best(s, cmd.city, t == "devfarm" and "pol" or t == "devtrade" and "int" or t == "recruit" and "chr" or "ldr")
    cmd.officer = best and best.id
  end
  local r = engine.command(s, cmd)
  set_msg(r.msg)
end

local function build_attack(cid)
  G.atk_from = cid
  G.atk_list = {}
  for _, n in ipairs(data().cities[cid].adj) do
    local nc = G.s.cities[n]
    if nc.fid and nc.fid ~= G.s.player_fid then G.atk_list[#G.atk_list+1] = n end
  end
  table.sort(G.atk_list)
  G.atk_sel = 1
  G.mode = #G.atk_list > 0 and "attack" or "msg"
  if #G.atk_list == 0 then G.msg = "인접한 적 도시가 없습니다" end
end

local function build_diplo()
  G.dip_list = {}
  for _, fid in ipairs(FACTION_ORDER) do
    if fid ~= G.s.player_fid and not G.s.factions[fid].dead then G.dip_list[#G.dip_list+1] = fid end
  end
  G.dip_sel = 1
  G.mode = "diplo"
end

local function end_turn()
  local s = G.s
  local t = engine.end_turn(s)
  if s.pending_dialogue then
    G.mode = "dialogue"
    return
  end
  G.msg = t.year .. "년 " .. t.season
end

local function save_game()
  if not pyro.fs then set_msg("pyro.fs 권한 없음 — 저장 불가") return end
  local path = pyro.fs.join(pyro.fs.config_dir(), SAVE_NAME)
  local okw, err = pyro.fs.write_text(path, engine.save_str(G.s))
  set_msg(okw and ("저장 → " .. path) or ("저장 실패: " .. tostring(err)))
end
local function load_game()
  if not pyro.fs then set_msg("pyro.fs 권한 없음") return end
  local path = pyro.fs.join(pyro.fs.config_dir(), SAVE_NAME)
  local txt = pyro.fs.read_text(path)
  if not txt or txt == "" then set_msg("저장 파일 없음") return end
  local okl, ns = pcall(engine.load_str, data(), txt)
  if okl and ns then G.s = ns; G.mode = "play"; G.sel = 1; set_msg("불러오기") else set_msg("불러오기 실패") end
end

-- input ----------------------------------------------------------------------
local function parse_key(bytes)
  if bytes == "\r" or bytes == "\n" then return "enter" end
  if bytes == "\27" then return "esc" end
  if bytes:sub(1, 3) == "\27[A" then return "up" end
  if bytes:sub(1, 3) == "\27[B" then return "down" end
  if bytes:sub(1, 3) == "\27[C" then return "right" end
  if bytes:sub(1, 3) == "\27[D" then return "left" end
  if #bytes == 1 then
    local b = bytes:byte(1)
    if b >= 32 and b < 127 then return "char", string.char(b) end
  end
  -- utf8 single char (multi-byte, not a CSI)
  if bytes:sub(1, 1) ~= "\27" and #bytes <= 4 then return "raw", bytes end
  return nil
end
M.parse_key = parse_key

local DIGITS = { ["1"]=1,["2"]=2,["3"]=3,["4"]=4,["5"]=5,["6"]=6,["7"]=7,["8"]=8,["9"]=9,["0"]=10,["q"]=11,["Q"]=11,["w"]=12,["W"]=12 }

local function on_key(k, c)
  local s = G.s
  if G.mode == "start" or not s then
    if k == "esc" then close_tab() return end
    if k == "char" and DIGITS[c] then G.faction_ix = DIGITS[c]
    elseif k == "char" and (c == "h" or c == "H") then G.historic = (G.historic + 1) % 3
    elseif k == "raw" and c == "ｈ" then G.historic = (G.historic + 1) % 3
    elseif k == "enter" then
      local fid = FACTION_ORDER[G.faction_ix]
      G.s = engine.new(data(), nil, { player = fid, historic = G.historic, seed = os.time() })
      G.mode = "play"; G.sel = 1; G.msg = "거병"
    end
    return
  end

  if G.mode == "quit_confirm" then
    if k == "char" and (c == "y" or c == "Y") or k == "enter" then
      close_tab()
    elseif k == "char" and (c == "n" or c == "N") or k == "esc" then
      G.mode = G.prev_mode or "play"
    end
    return
  end

  if G.mode == "inspect" then
    if k == "esc" or k == "enter" or (k == "char" and (c == "i" or c == "I")) then
      G.mode = "play"
    elseif k == "tab" or (k == "char" and (c == "r" or c == "R")) then
      G.inspect_tab = (G.inspect_tab == "rel") and "stat" or "rel"
    elseif k == "char" and (c == "q" or c == "Q") then
      G.prev_mode = "inspect"; G.mode = "quit_confirm"
    elseif k == "up" or (k == "char" and c == "k") then
      local offs = G.det_offs or {}
      for i, o in ipairs(offs) do
        if o.id == G.inspect_oid and i > 1 then G.inspect_oid = offs[i - 1].id; break end
      end
    elseif k == "down" or (k == "char" and c == "j") then
      local offs = G.det_offs or {}
      for i, o in ipairs(offs) do
        if o.id == G.inspect_oid and i < #offs then G.inspect_oid = offs[i + 1].id; break end
      end
    end
    return
  end

  if G.mode == "dialogue" then
    local dlg = s.pending_dialogue
    if not dlg then G.mode = "play"; return end
    local lines = dlg.lines or {}
    local idx = dlg.line_idx or 1
    local show_choices = (type(dlg.choices) == "table" and #dlg.choices > 0 and idx >= #lines)
    if k == "esc" then
      engine.apply_dialogue_choice(s, dlg, 1)
      G.mode = "play"
    elseif show_choices and (k == "up" or (k == "char" and c == "k")) then
      dlg.choice_idx = math.max(1, (dlg.choice_idx or 1) - 1)
    elseif show_choices and (k == "down" or (k == "char" and c == "j")) then
      dlg.choice_idx = math.min(#dlg.choices, (dlg.choice_idx or 1) + 1)
    elseif k == "enter" or (k == "char" and c == " ") then
      if idx < #lines then
        dlg.line_idx = idx + 1
      else
        local applied, reason = engine.apply_dialogue_choice(s, dlg, dlg.choice_idx or 1)
        if applied == false then
          set_msg("선택 불가: " .. (reason or "조건 미달"))
        elseif not s.pending_dialogue then
          G.mode = "play"
        end
      end
    end
    return
  end

  if G.mode == "delegate" then
    local offs = G.det_offs or {}
    if k == "esc" then G.mode = "play"; return end
    if k == "up" or (k == "char" and c == "k") then
      G.del_off = math.max(1, (G.del_off or 1) - 1)
    elseif k == "down" or (k == "char" and c == "j") then
      G.del_off = math.min(math.max(1, #offs), (G.del_off or 1) + 1)
    elseif k == "char" and c >= "1" and c <= "5" then
      G.del_task = tonumber(c)
    elseif k == "enter" then
      local cid = cur_cid()
      local o = offs[G.del_off or 1]
      local tk = DEL_TASKS[G.del_task or 1]
      if cid and o and tk then
        local r = engine.command(s, { type = "delegate", city = cid, task = tk.id, officer = o.id, fid = s.player_fid })
        local m = r.msg or "위임 완료"
        if r.speech then m = o.def.name .. ": \"" .. r.speech .. "\" (" .. m .. ")" end
        G.mode = "play"
        set_msg(m)
      else
        G.mode = "play"
        set_msg("위임 가능한 장수가 없습니다")
      end
    end
    return
  end

  if G.mode == "build" then
    if k == "esc" then G.mode = "play"; return end
    if k == "char" and c >= "1" and c <= "5" then
      local cid = cur_cid()
      local bkey = BLD_LIST[tonumber(c)]
      if cid and bkey then
        local r = engine.command(s, { type = "build", city = cid, building = bkey, fid = s.player_fid })
        G.mode = "play"
        set_msg(r.msg or "건설")
      end
    end
    return
  end

  if G.mode == "msg" then G.mode = "play"; G.msg = "" end

  if G.mode == "map" then
    if k == "up" then map_move("up")
    elseif k == "down" then map_move("down")
    elseif k == "left" then map_move("left")
    elseif k == "right" then map_move("right")
    elseif k == "esc" then G.mode = "play"
    elseif k == "char" and (c == "m" or c == "M") then G.mode = "play"
    elseif k == "char" and (c == "q" or c == "Q") then G.prev_mode = "map"; G.mode = "quit_confirm"
    elseif k == "char" and (c == "a" or c == "A") then
      local cid = G.map_cur
      local c2 = s.cities[cid]
      if c2 and c2.fid == s.player_fid then build_attack(cid) else set_msg("내 영토에서만 공격할 수 있습니다") end
    elseif k == "enter" then
      local cid = G.map_cur
      local c2 = s.cities[cid]
      if c2 and c2.fid == s.player_fid then
        G.sel_list = city_list_ids()
        for i, id in ipairs(G.sel_list) do if id == cid then G.sel = i end end
        G.mode = "play"
      end
    end
    return
  end

  if k == "up" or k == "char" and c == "k" then
    if G.mode == "attack" then G.atk_sel = math.max(1, G.atk_sel - 1)
    elseif G.mode == "diplo" then G.dip_sel = math.max(1, G.dip_sel - 1)
    else G.sel = math.max(1, G.sel - 1) end
  elseif k == "down" or k == "char" and c == "j" then
    if G.mode == "attack" then G.atk_sel = math.min(#G.atk_list, G.atk_sel + 1)
    elseif G.mode == "diplo" then G.dip_sel = math.min(#G.dip_list, G.dip_sel + 1)
    else G.sel = math.min(#G.sel_list, G.sel + 1) end
  elseif k == "esc" then
    G.mode = "play"
  elseif G.mode == "attack" then
    if k == "enter" then
      local lead = engine.best(s, G.atk_from, "war") or engine.best(s, G.atk_from, "ldr")
      local r = engine.command(s, { type = "attack", from = G.atk_from,
        to = G.atk_list[G.atk_sel], lead = lead and lead.id, fid = s.player_fid })
      G.mode = "play"
      set_msg(r.msg or "출병")
    end
  elseif G.mode == "diplo" then
    if k == "char" then
      local t = ({ a = "ally", t = "truce", w = "declare" })[c:lower()]
      if t then
        local r = engine.command(s, { type = "diplomacy", action = t,
          target = G.dip_list[G.dip_sel], fid = s.player_fid })
        set_msg(r.msg)
      end
    end
  elseif G.mode == "play" then
    if k == "char" then
      local cid = cur_cid()
      if c == "r" then do_cmd("recruit", { city = cid })
      elseif c == "f" then do_cmd("devfarm", { city = cid })
      elseif c == "c" then do_cmd("devtrade", { city = cid })
      elseif c == "g" then do_cmd("fortify", { city = cid })
      elseif c == "a" then if cid then build_attack(cid) else set_msg("도시를 선택하세요") end
      elseif c == "m" then G.map_cur = cid; G.mode = "map"
      elseif c == "i" or c == "I" then
        local offs = G.det_offs or {}
        if #offs > 0 then
          G.inspect_oid = offs[1].id
          G.mode = "inspect"
        else
          set_msg("주둔 장수가 없습니다")
        end
      elseif c == "q" or c == "Q" then
        G.prev_mode = "play"; G.mode = "quit_confirm"
      elseif c == "d" then build_diplo()
      elseif c == "t" then end_turn()
      elseif c == "p" or c == "P" then
        G.del_task = G.del_task or 1
        G.del_off = 1
        G.mode = "delegate"
      elseif c == "b" or c == "B" then
        G.mode = "build"
      elseif c == "e" or c == "E" then
        local sc = engine.check_scenes(s)
        if not sc and s.def and s.def.dialogues and s.def.dialogues.SCENES and #s.def.dialogues.SCENES > 0 then
          local d0 = s.def.dialogues.SCENES[1]
          s.pending_dialogue = {
            id = d0.id, title = d0.title, year = d0.year or s.year,
            who = d0.who, lines = d0.lines, choices = d0.choices, effects = d0.effects,
            line_idx = 1, choice_idx = 1,
          }
        end
        if s.pending_dialogue then G.mode = "dialogue" else set_msg("표시할 명장면이 없습니다") end
      elseif c == "S" then save_game()
      elseif c == "L" then load_game()
      elseif c == "w" then
        -- food/troop send: toward selected city from own neighbor with more troops
        if cid then
          for _, n in ipairs(data().cities[cid].adj) do
            local nc = s.cities[n]
            if nc.fid == s.player_fid and nc.troops - s.cities[cid].troops > 4000 then
              local r = engine.command(s, { type = "move", from = n, to = cid, troops = nc.troops - 5000, fid = s.player_fid })
              set_msg(r.msg); return
            end
          end
          set_msg("보낼 수 있는 인접 영토가 없습니다")
        end
      end
    end
  end
end
M.on_key = on_key

-- mouse: map rows to actions ---------------------------------------------------
local function on_mouse(ev)
  if not G.s or ev.type ~= "release" and ev.type ~= "press" then return end
  local s = G.s
  if G.mode == "map" then
    local CD = data().cities
    if G.px_on and G.tab then
      local okpx, pw, ph = pcall(function() return pyro.term.px(G.tab).size() end)
      if okpx and pw and ph then
        local CW, CH, _, _, fx, fy_top, fw, fh_map, pad_x, pad_y =
          map_frame_geom(pw, ph, G.cols, G.rows)
        local mx = (ev.col - 0.5) * CW
        local my = (ev.row - 0.5) * CH
        local best, bd, hit
        for cid, d in pairs(CD) do
          local cx = fx + pad_x + (d.x / 1280.0) * (fw - pad_x * 2)
          local cy = fy_top + pad_y + (d.y / 800.0) * (fh_map - pad_y * 2)
          local r = city_radius(d) + 8
          local dx, dy = cx - mx, cy - my
          local dist2 = dx * dx + dy * dy
          if dist2 <= r * r and (not hit or dist2 < bd) then
            hit, best, bd = true, cid, dist2
          elseif not hit and (not bd or dist2 < bd) then
            best, bd = cid, dist2
          end
        end
        if best then G.map_cur = best end
        return
      end
    end
    -- fallback text-map hit-test (inverse of map_xy)
    local bx = (ev.col - 4) * 1280 / 140
    local by = (ev.row - 6) * 800 / 32
    local best, bd
    for cid in pairs(CD) do
      local dx, dy = CD[cid].x - bx, CD[cid].y - by
      local d = dx * dx + dy * dy
      if not bd or d < bd then best, bd = cid, d end
    end
    if best then G.map_cur = best end
    return
  end
  if G.mode == "inspect" then
    if ev.type == "press" then G.mode = "play" end
    return
  end
  if G.mode == "quit_confirm" then
    return
  end
  if ev.row >= 5 and ev.row <= 4 + #G.sel_list and ev.col <= LIST_X + LIST_W then
    G.sel = ev.row - 4
    if G.mode == "msg" then G.mode = "play" end
  elseif ev.row >= 5 and ev.row <= 4 + math.min(#G.det_offs, 12) and ev.col >= DET_X and ev.col <= DET_X + DET_W then
    local o = G.det_offs[ev.row - 4]
    if o then G.inspect_oid = o.id; G.mode = "inspect" end
  elseif G.mode == "attack" and ev.row >= 5 then
    local i = ev.row - 5 + 1
    if i <= #G.atk_list then G.atk_sel = i
      local lead = engine.best(s, G.atk_from, "war") or engine.best(s, G.atk_from, "ldr")
      local r = engine.command(s, { type = "attack", from = G.atk_from, to = G.atk_list[i], lead = lead and lead.id, fid = s.player_fid })
      G.mode = "play"; set_msg(r.msg or "출병")
    end
  elseif G.mode == "diplo" and ev.row >= 5 then
    local i = ev.row - 5 + 1
    if i <= #G.dip_list then G.dip_sel = i end
  end
end
M.on_mouse = on_mouse

-- tab lifecycle -----------------------------------------------------------------
local function px_after_flush()
  if not G.tab or not G.px_on then return end
  if G.s and G.mode == "map" then
    M.px_frame()
  elseif G.s and G.mode == "inspect" then
    M.px_inspect()
  elseif G.s and G.mode == "dialogue" then
    M.px_dialogue()
  elseif G.s then
    M.px_city_header()
  else
    pcall(function() pyro.term.px(G.tab).clear() end)
  end
end

function close_tab()
  if G.tab and pyro.term and pyro.term.close then pcall(pyro.term.close, G.tab) end
  G.tab = nil
end

function M.open()
  if G.tab then return G.tab end
  G.tab = pyro.tui.open {
    kind = "workarea",
    title = "V ROTTK",
    cols = 150, rows = 44,
    context = "workarea.rottk2",
    on_input = function(id, bytes)
      local k, c = parse_key(bytes)
      if k then on_key(k, c) end
      M.clear_lines()
      if G.s then draw_play() else draw_start() end
      flush()
      px_after_flush()
    end,
    on_resize = function(id, cols, rows)
      G.cols, G.rows = cols, rows
    end,
    on_mouse = function(ev)
      on_mouse(ev)
      M.clear_lines()
      draw_play()
      flush()
      px_after_flush()
    end,
    on_close = function(id) G.tab = nil end,
  }
  G.px_on = false
  pcall(function()
    local pw, ph = pyro.term.px(G.tab).size()
    if pw and ph then
      G.px_on = true
      G.last_pw, G.last_ph = pw, ph
    end
  end)
  -- seed initial frame
  draw_start()
  flush()
  return G.tab
end

if pyro and pyro.command then
  -- runtime signature (src/lua_vm.rs): pyro.command(name, fn, desc);
  -- bare name is auto-qualified to "rottk2:play" by the host.
  pyro.command("play", function() M.open() end, "V ROTTK: Play")
end

return M
