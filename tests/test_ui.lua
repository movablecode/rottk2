-- tests/test_ui.lua — headless smoke test of init.lua with mock pyro global.
-- Run: cd repo root && luajit tests/test_ui.lua
package.path = "./?.lua;./?/init.lua;" .. package.path

local writes = {}
local mock_cmds = {}
_G.pyro = {
  command = function(name, fn, desc)
    local full = name:find(":", 1, true) and name or ("rottk2:" .. name)
    mock_cmds[full] = { title = desc, fn = fn }
  end,
  tui = {
    open = function(opts)
      mock_opts = opts
      return "tab1"
    end,
  },
  term = {
    write = function(id, data) writes[#writes+1] = data end,
    close = function(id) end,
  },
  fs = {
    join = function(a, b) return a .. "/" .. b end,
    config_dir = function() return "/tmp/rottk2-test" end,
    write_text = function(p, s) local f = io.open(p, "w"); if not f then return false, "io" end; f:write(s); f:close(); return true end,
    read_text = function(p) local f = io.open(p, "r"); if not f then return "" end; local s = f:read("a"); f:close(); return s end,
  },
}

local M = assert(loadfile("init.lua"))()

local function key(bytes)
  local ok, err = pcall(mock_opts.on_input, "tab1", bytes)
  assert(ok, "on_input error: " .. tostring(err))
end
local function mouse(row, col, typ)
  local ok, err = pcall(mock_opts.on_mouse, { row = row, col = col, type = typ or "press" })
  assert(ok, "on_mouse error: " .. tostring(err))
end

-- 1. open shows start screen
local tab = M.open()
assert(tab == "tab1", "open returns tab id")
assert(mock_cmds["rottk2:play"], "command registered")
assert(mock_cmds["rottk2:play"].title == "V ROTTK: Play")
local frame = writes[#writes]
assert(frame:find("V ROTTK"), "start screen title")
print("ok: start screen")

-- 2. select cao (6), historic cycle h twice -> 歴史(2), then enter
key("6")
key("h") -- 1 -> 2
key("\r")
assert(M.G.s and M.G.s.player_fid == "cao", "game started as cao")
assert(M.G.s.historic == 2, "historic cycled to 2, got " .. tostring(M.G.s.historic))
print("ok: faction pick + historic + start")

-- 3. develop commands on selected city
key("f"); local m1 = M.G.msg; assert(m1 and m1 ~= "", "farm msg: " .. tostring(m1))
key("\27") -- dismiss msg -> play
key("c"); assert(M.G.msg ~= "", "trade msg")
key("\27")
key("r"); assert(M.G.msg ~= "", "recruit msg")
key("\27")
key("g"); assert(M.G.msg ~= "", "fortify msg")
key("\27")
print("ok: dev commands (msg shown each)")

-- dismiss any msg
M.G.mode = "play"; M.G.msg = ""

-- 4. navigation
key("\27[B") -- down
assert(M.G.sel == 2 or #M.G.sel_list == 1, "selection moved")
key("j"); key("k")

-- 5. attack mode
key("a")
if M.G.mode == "attack" then
  key("\27[B")
  key("\r") -- launch
  assert(M.G.mode == "msg" or M.G.mode == "play", "attack launched, mode=" .. M.G.mode)
  print("ok: attack flow, msg=" .. tostring(M.G.msg))
  M.G.mode = "play"; M.G.msg = ""
else
  print("note: no adjacent enemy from sel city, mode=" .. M.G.mode)
  M.G.mode = "play"; M.G.msg = ""
end

-- 6. diplomacy
key("d")
assert(M.G.mode == "diplo", "diplo mode")
key("w") -- declare war on first
key("\27")
print("ok: diplomacy")

-- 7. end turn several times (dismiss any auto-triggered famous scene dialogue)
local saw_dlg = false
for i = 1, 12 do
  if M.G.mode == "msg" then M.G.mode = "play" end
  if M.G.mode == "dialogue" then saw_dlg = true; key("\27") end
  key("t")
end
if M.G.mode == "dialogue" then saw_dlg = true; key("\27") end
assert(saw_dlg, "expected at least one famous scene dialogue in 12 turns")
assert(M.G.s.year >= 191, "expected year advance, got " .. tostring(M.G.s.year))
print("ok: 12 turns -> year=" .. M.G.s.year .. " cities=" .. #require("engine").cities_of(M.G.s, "cao"))

-- 7b. strategic map (M2)
local own = M.G.sel_list[M.G.sel] or M.G.sel_list[1]
key("m")
assert(M.G.mode == "map", "enter map, mode=" .. M.G.mode)
M.G.map_cur = own
for _, d in ipairs({ "\27[C", "\27[B", "\27[A", "\27[D" }) do key(d) end
assert(M.G.map_cur, "map cursor set after arrows")
mouse(20, 60, "press")
assert(M.G.mode == "map" and M.G.map_cur, "map click moves cursor")
M.G.map_cur = own
key("\r")
assert(M.G.mode == "play", "enter on own city -> play, mode=" .. M.G.mode)
assert(M.G.sel_list[M.G.sel] == own, "map select -> list select " .. tostring(M.G.sel_list[M.G.sel]))
print("ok: strategic map open/nav/select")

-- 8. save / load
os.execute("mkdir -p /tmp/rottk2-test")
key("S")
assert(M.G.msg:find("저장"), "save msg: " .. tostring(M.G.msg))
M.G.mode = "play"
local gold_before = M.G.s.factions.cao.gold
key("L")
assert(M.G.msg:find("불러오기") and not M.G.msg:find("실패"), "load msg: " .. tostring(M.G.msg))
assert(M.G.s.factions.cao.gold == gold_before, "gold preserved after load")
print("ok: save/load roundtrip")

-- 9. mouse click on city list (row 5 selects idx 1; out-of-range stays)
mouse(5, 10, "release")
assert(M.G.sel == 1, "mouse row 5 -> sel 1, got " .. M.G.sel)
mouse(50, 10, "release") -- ignored
assert(M.G.sel == 1, "out-of-range ignored")

-- 9b. officer inspect (M-INSPECT)
key("i")
assert(M.G.mode == "inspect", "i opens inspect mode, got " .. M.G.mode)
assert(M.G.inspect_oid ~= nil, "inspect_oid set")
local inspect_frame = writes[#writes]
assert(inspect_frame:find("장수 상세"), "inspect header rendered")
key("\27[B") -- next officer (safe even if only 1)
key("\27")
assert(M.G.mode == "play", "esc closes inspect")
-- click officer row 5 in DET_X panel
if #M.G.det_offs > 0 then
  mouse(5, 58, "press")
  assert(M.G.mode == "inspect", "clicking officer opens inspect")
  mouse(10, 10, "press")
  assert(M.G.mode == "play", "clicking closes inspect")
end
print("ok: officer inspect")

-- 9c. quit confirm (M-QUIT)
key("q")
assert(M.G.mode == "quit_confirm", "q opens quit_confirm")
local quit_frame = writes[#writes]
assert(quit_frame:find("종료하시겠습니까"), "quit confirm prompt rendered")
key("n")
assert(M.G.mode == "play", "n cancels quit_confirm")
print("ok: quit confirm cancel")

-- 10. resize then draw without errors
mock_opts.on_resize("tab1", 100, 30)
mock_opts.on_mouse({ row = 5, col = 5, type = "press" })
print("ok: resize + mouse redraw")

-- 11. many frames for escapes/purity
for i = 1, 50 do key("j") end
key("t"); if M.G.mode == "msg" then M.G.mode = "play" end
if M.G.mode == "dialogue" then key("\27") end
print("ok: frame loop stable")

-- 11b. quit confirm yes closes tab
key("Q")
assert(M.G.mode == "quit_confirm", "Q opens quit_confirm")
key("y")
assert(M.G.tab == nil, "y closes tab")
print("ok: quit confirm yes")

-- 12. close
mock_opts.on_close("tab1")
assert(M.G.tab == nil, "tab cleared on close")

print("ALL UI TESTS PASS")
