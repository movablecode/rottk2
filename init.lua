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
  mode = "start",          -- start | play | attack | diplo | msg
  sel = 1, sel_list = {},  -- selected index / visible city list (ids)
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
    G.data = {
      cities = require("data.cities"),
      scenario = require("data.scenario189"),
      officers = require("data.officers"),
      events = (function() local ok, t = pcall(require, "data.events"); return ok and t or {} end)(),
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
  put(1, 1, BOLD .. fc(s.player_fid) .. "ROTTK-2 " .. RESET .. fc(s.player_fid) .. s.factions[s.player_fid].name .. "세력" .. RESET)
  put(1, 12, DIM .. "천하포무" .. RESET)
  put(2, 1, GOLD .. string.format("%d년 %s", s.year, engine.SEASONS[math.floor((s.month - 1) / 3) + 1]) .. RESET
      .. "  " .. WHITE .. "금" .. s.factions[s.player_fid].gold .. RESET)
  put(2, 34, WHITE .. "도시" .. #engine.cities_of(s, s.player_fid) .. RESET)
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

-- pixel-layer strategic map (v0.7.1): full 2D pixel terrain, rivers, roads,
-- faction discs, Hangul px.text labels, and pixel header/footer bars.
local function draw_map_px()
  if not G.tab then return false end
  local okpx, px = pcall(pyro.term.px, G.tab)
  if not okpx or not px then return false end
  local s = G.s
  local ok = pcall(function()
    px.clear()
    local pw, ph = px.size()
    local CW, CH = pw / G.cols, ph / G.rows
    local function sx(x_norm) return pw * x_norm end
    local function sy(y_norm) return ph * y_norm end

    -- frame bounds used for both drawing and normalizing all 28 cities
    local hh = math.max(28, CH * 1.45)
    local fh = math.max(46, CH * 2.25)
    local fx = CW * 1.0
    local fy_top = hh + 6
    local fw = pw - CW * 2.0
    local fh_map = ph - hh - fh - 12
    local pad_x = math.max(28, fw * 0.05)
    local pad_y = math.max(22, fh_map * 0.08)

    local function cx(c)
      return fx + pad_x + (c.x / 1280.0) * (fw - pad_x * 2)
    end
    local function cy(c)
      return fy_top + pad_y + (c.y / 800.0) * (fh_map - pad_y * 2)
    end

    -- 1. Full dark terrain background (covers entire map screen)
    px.fill_rect(0, 0, pw, ph, "#14151a")

    -- 2. Stylized terrain blocks (plains, forests, highlands)
    pcall(px.fill_polygon, {
      sx(0.06), sy(0.18), sx(0.28), sy(0.12), sx(0.46), sy(0.18),
      sx(0.40), sy(0.40), sx(0.22), sy(0.46), sx(0.08), sy(0.36),
    }, "#26221a") -- northwest highland / plateau
    pcall(px.fill_polygon, {
      sx(0.42), sy(0.14), sx(0.78), sy(0.12), sx(0.86), sy(0.36),
      sx(0.68), sy(0.48), sx(0.40), sy(0.42),
    }, "#1d2a22") -- north / central plains
    pcall(px.fill_polygon, {
      sx(0.08), sy(0.48), sx(0.36), sy(0.46), sx(0.46), sy(0.76),
      sx(0.28), sy(0.86), sx(0.10), sy(0.78),
    }, "#26221a") -- southwest mountains / basin
    pcall(px.fill_polygon, {
      sx(0.42), sy(0.48), sx(0.88), sy(0.44), sx(0.92), sy(0.80),
      sx(0.66), sy(0.88), sx(0.40), sy(0.80),
    }, "#1d2a22") -- south / jiangdong lowlands
    -- coastal sea tint on east edge
    pcall(px.fill_polygon, {
      sx(0.88), sy(0.10), sx(1.00), sy(0.10), sx(1.00), sy(0.94),
      sx(0.84), sy(0.92), sx(0.91), sy(0.68), sx(0.84), sy(0.40),
    }, "#16202c")

    -- 3. Major rivers (stylized Yellow & Yangtze ribbons)
    pcall(px.polyline, {
      sx(0.12), sy(0.26), sx(0.28), sy(0.30), sx(0.40), sy(0.24),
      sx(0.52), sy(0.36), sx(0.68), sy(0.33), sx(0.86), sy(0.26),
    }, "#24425c", 6)
    pcall(px.polyline, {
      sx(0.14), sy(0.62), sx(0.32), sy(0.60), sx(0.48), sy(0.66),
      sx(0.64), sy(0.58), sx(0.82), sy(0.56), sx(0.94), sy(0.58),
    }, "#24425c", 7)

    -- 4. Map frame
    pcall(px.round_rect, fx, fy_top, fw, fh_map, 10, "#6b5d3faa", 2)

    -- 5. Roads (unique adjacency pairs)
    local seen = {}
    local CD = data().cities
    for a, ac in pairs(CD) do
      for _, b in ipairs(ac.adj) do
        local key = a < b and (a .. "|" .. b) or (b .. "|" .. a)
        if not seen[key] and CD[b] then
          seen[key] = true
          pcall(px.polyline, { cx(ac), cy(ac), cx(CD[b]), cy(CD[b]) }, "#8d7a5a77", 2)
        end
      end
    end

    -- 6. City discs + Hangul px.text labels
    local px_text_ok = (type(px.text) == "function")
    for _, cid in ipairs(map_all_ids()) do
      local c = s.cities[cid]
      local d = CD[cid]
      if c then
        local x, y = cx(d), cy(d)
        local r = 6 + (d.pop or 50) * 0.11
        -- subtle dark rim for contrast against terrain/rivers
        pcall(px.fill_circle, x, y, r + 2, "#0d0e12")
        if c.fid then
          pcall(px.fill_circle, x, y, r, fchex(c.fid))
          local fd = s.factions[c.fid]
          if fd and fd.capital == cid then
            pcall(px.round_rect, x - r - 4, y - r - 4, (r + 4) * 2, (r + 4) * 2, r + 4, "#e8c860dd", 2)
          end
        else
          pcall(px.fill_circle, x, y, r, "#4a4740")
        end
        if cid == G.map_cur then
          pcall(px.round_rect, x - r - 7, y - r - 7, (r + 7) * 2, (r + 7) * 2, r + 7, "#ffffff", 2)
        end
        if px_text_ok then
          local lcol = (cid == G.map_cur) and "#ffe27a" or (c.fid and "#f4f4f8" or "#9aa0b0")
          local lsz = (cid == G.map_cur) and 17 or 15
          local lx = x - (dwidth(d.name) * lsz * 0.28)
          pcall(px.text, lx, y + r + 4, d.name, lsz, lcol)
        end
      end
    end

    -- 7. Top pixel header bar
    px.fill_rect(0, 0, pw, hh, "#1c1e26")
    px.fill_rect(0, hh, pw, 2, "#6b5d3faa")
    if px_text_ok then
      local season = engine.SEASONS[math.floor((s.month - 1) / 3) + 1]
      local f = s.factions[s.player_fid]
      local hdr = string.format(
        "전략 지도  |  ROTTK-2 %s세력  |  %d년 %s  |  금 %d  |  도시 %d",
        f.name, s.year, season, f.gold, #engine.cities_of(s, s.player_fid)
      )
      pcall(px.text, CW * 1.2, hh * 0.22, hdr, 16, "#f4d36a")
    end

    -- 8. Bottom pixel info bar
    local fy = ph - fh
    px.fill_rect(0, fy, pw, fh, "#1c1e26")
    px.fill_rect(0, fy, pw, 2, "#6b5d3faa")
    if px_text_ok then
      local cid = G.map_cur
      local c = cid and s.cities[cid]
      if c then
        local own = c.fid and s.factions[c.fid].name or "무주"
        local line1 = string.format(
          "%s (%s)   병력 %d   농림 %d   상업 %d   성벽 %d",
          CD[cid].name, own, c.troops, c.farm, c.trade, c.defi
        )
        local adjn = {}
        for _, n in ipairs(CD[cid].adj) do adjn[#adjn + 1] = CD[n].name end
        local line2 = "인접: " .. table.concat(adjn, ", ") .. "    [←↑↓→ 이동  Enter 선택  a 공격  m/Esc 닫기]"
        pcall(px.text, CW * 1.2, fy + 6, line1, 16, c.fid and fchex(c.fid) or "#c8ccd8")
        pcall(px.text, CW * 1.2, fy + 27, line2, 13, "#a8aebc")
      end
    end
  end)
  return ok
end
M.px_frame = draw_map_px

-- pixel header band for domestic / city screen (v0.7.1)
local function draw_city_px()
  if not G.tab or not G.s then return false end
  local okpx, px = pcall(pyro.term.px, G.tab)
  if not okpx or not px then return false end
  local s = G.s
  local ok = pcall(function()
    px.clear()
    local pw, ph = px.size()
    local CW, CH = pw / G.cols, ph / G.rows
    local hh = CH * 2.55
    px.fill_rect(0, 0, pw, hh, "#1c1e26")
    px.fill_rect(0, hh, pw, 2, "#6b5d3faa")
    if type(px.text) == "function" then
      local season = engine.SEASONS[math.floor((s.month - 1) / 3) + 1]
      local f = s.factions[s.player_fid]
      local top = string.format(
        "ROTTK-2 %s세력   |   %d년 %s   |   금 %d   |   도시 %d",
        f.name, s.year, season, f.gold, #engine.cities_of(s, s.player_fid)
      )
      pcall(px.text, CW * 1.0, CH * 0.25, top, 17, "#f4d36a")
      local cid = cur_cid()
      if cid and s.cities[cid] then
        local c = s.cities[cid]
        local sub = string.format(
          "선택 도시: %s   병력 %d   농림 %d   상업 %d   축성 %d   충성 %d",
          data().cities[cid].name, c.troops, c.farm, c.trade, c.defi, c.morale
        )
        pcall(px.text, CW * 1.0, CH * 1.35, sub, 15, "#e6e8f0")
      end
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
  if not G.map_cur or not CD[G.map_cur] then G.map_cur = cur_cid() or map_all_ids()[1] end
  -- Full-pixel mode: keep cell layer clean (single top status line only)
  -- so no stale cell glyphs bleed behind the pixel terrain and px.text labels.
  if G.px_on then
    local cid = G.map_cur
    local cname = (cid and CD[cid]) and CD[cid].name or ""
    put(1, 1, BOLD .. GOLD .. "전략 지도" .. RESET
        .. "  " .. string.format("%d년 %s", s.year, engine.SEASONS[math.floor((s.month - 1) / 3) + 1])
        .. "  " .. fc(s.player_fid) .. s.factions[s.player_fid].name .. "세력" .. RESET
        .. "  " .. WHITE .. "금" .. s.factions[s.player_fid].gold .. RESET
        .. (cname ~= "" and ("  " .. cname) or ""))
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

local function draw_play()
  if G.mode == "map" then draw_map(); return end
  local s = G.s
  draw_common_head()

  -- city list rows 4..
  local ids = city_list_ids()
  G.sel_list = ids
  if G.sel > #ids then G.sel = #ids end
  local maxrows = math.max(4, math.min(G.rows - 8, 24))
  for i = 1, math.min(#ids, maxrows) do
    local cid = ids[i]
    local c = s.cities[cid]
    local d = data().cities[cid]
    local y = 3 + i
    local mark = (i == G.sel) and (G.mode == "play" and OKC or DIM) or WHITE
    put(y, LIST_X, (i == G.sel) and "▸" or " ")
    put(y, LIST_X + 1, mark .. pad(d.name, 12) .. RESET
        .. DIM .. string.format("병%6d 농%d 상%d 성%d 충%d", c.troops, c.farm, c.trade, c.defi, c.morale) .. RESET
        .. (c.used and (WARN .. " 완료") or ""))
  end

  -- detail of selected city
  local cid = ids[G.sel]
  if cid then
    local c = s.cities[cid]
    local offs = {}
    local nwound = 0
    for _, o in ipairs(s.officers) do
      if o.status == "alive" and o.city == cid and o.wound and o.wound > 0 then nwound = nwound + 1 end
    end
    for _, o in ipairs(engine.officers_of(s, cid)) do offs[#offs+1] = o end
    table.sort(offs, function(a, b) return a.def.war > b.def.war end)
    local y = 3
    put(y, DET_X, BOLD .. WHITE .. data().cities[cid].name .. " 주둔 " .. #offs .. "명"
        .. (nwound > 0 and (WARN .. " 부상 " .. nwound .. "명" .. RESET) or "") .. RESET)
    for j = 1, math.min(#offs, 12) do
      local o = offs[j]
      local loy = o.loyal
      local col = loy < 45 and WARN or (loy > 80 and OKC or WHITE)
      put(y + j, DET_X, pad(o.def.name, 10) .. col .. string.format("충%-3d", loy) .. RESET
          .. DIM .. string.format("통%2d 무%2d 지%2d 정%2d 매%2d", o.def.ldr, o.def.war, o.def.int, o.def.pol, o.def.chr) .. RESET)
    end
  end

  -- command help / mode panels
  local y = 3
  if G.mode == "play" then
    put(y, CMD_X, BOLD .. GOLD .. "명령" .. RESET); y = y + 1
    for _, h in ipairs({
      "↑↓/j k  도시 선택",
      "r  징병        f  농림",
      "c  상업        g  축성",
      "a  공격        d  외교",
      "t  턴 종료     w  병량 수송",
      "m  전략 지도",
      "S  저장   L  불러오기",
    }) do put(y, CMD_X, WHITE .. h .. RESET); y = y + 1 end
    if G.msg ~= "" then put(y + 1, CMD_X, OKC .. clip(G.msg, 48) .. RESET) end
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
  put(2, 4, BOLD .. GOLD .. "R O T T K - 2   천하포무" .. RESET)
  put(3, 4, DIM .. "삼국지풍 대전략 시뮬레이션 — pyro 워크에어 플러그인" .. RESET)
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
    out[#out+1] = (r or "") .. "\27[K" .. (y < G.rows and "\r\n" or "")
  end
  table.insert(out, "\27[K")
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
  -- AI may have ended the game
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
  if not txt or txt == "" then set_msg("セーブなし") return end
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

  if G.mode == "msg" then G.mode = "play"; G.msg = "" end

  if G.mode == "map" then
    if k == "up" then map_move("up")
    elseif k == "down" then map_move("down")
    elseif k == "left" then map_move("left")
    elseif k == "right" then map_move("right")
    elseif k == "esc" then G.mode = "play"
    elseif k == "char" and (c == "m" or c == "M") then G.mode = "play"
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
      elseif c == "d" then build_diplo()
      elseif c == "t" then end_turn()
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
    -- click selects nearest city to click point (inverse of map_xy)
    local bx = (ev.col - 4) * 1280 / 140
    local by = (ev.row - 6) * 800 / 32
    local best, bd
    for cid in pairs(data().cities) do
      local dx, dy = data().cities[cid].x - bx, data().cities[cid].y - by
      local d = dx * dx + dy * dy
      if not bd or d < bd then best, bd = cid, d end
    end
    if best then G.map_cur = best end
    return
  end
  if ev.row >= 4 and ev.row <= 3 + #G.sel_list and ev.col <= LIST_X + LIST_W then
    G.sel = ev.row - 3
    if G.mode == "msg" then G.mode = "play" end
  elseif G.mode == "attack" and ev.row >= 4 then
    local i = ev.row - 4 + 1
    if i <= #G.atk_list then G.atk_sel = i
      local lead = engine.best(s, G.atk_from, "war") or engine.best(s, G.atk_from, "ldr")
      local r = engine.command(s, { type = "attack", from = G.atk_from, to = G.atk_list[i], lead = lead and lead.id, fid = s.player_fid })
      G.mode = "play"; set_msg(r.msg or "출병")
    end
  elseif G.mode == "diplo" and ev.row >= 4 then
    local i = ev.row - 4 + 1
    if i <= #G.dip_list then G.dip_sel = i end
  end
end
M.on_mouse = on_mouse

-- tab lifecycle -----------------------------------------------------------------
local function px_after_flush()
  if not G.tab or not G.px_on then return end
  if G.s and G.mode == "map" then
    M.px_frame()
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
    title = "ROTTK-2",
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
  pcall(function() G.px_on = pyro.term.px(G.tab).size() ~= nil end)
  -- seed initial frame
  draw_start()
  flush()
  return G.tab
end

if pyro and pyro.command then
  -- runtime signature (src/lua_vm.rs): pyro.command(name, fn, desc);
  -- bare name is auto-qualified to "rottk2:play" by the host.
  pyro.command("play", function() M.open() end, "ROTTK-2: Play")
end

return M
