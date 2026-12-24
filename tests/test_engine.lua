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
assert(not r.ok and r.msg:find("行動済み"), "recruit after action blocked")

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

-- captive fate smoke test: force-feed a captive
local cap = { id="dummycap", name="TEST", zi="", born=0, died=0, camp="qun",
              ldr=50, war=50, int=50, pol=50, chr=50, hist=false }
table.insert(data.officers, cap)
local o2 = { id="dummycap", fid="yuan", city="ye", loyal=80, status="alive", def=cap }
table.insert(s2.officers, o2)
o2.status = "captive"; o2.captor = "cao"; o2.orig_fid = "yuan"; o2.city = nil; o2.fid = nil
local fr = E.command(s2, { type = "fate", officer = "dummycap", fate = "release" })
assert(fr.ok, "release: " .. fr.msg)
assert(o2.status == "alive" and o2.fid == "yuan", "released goes home")
table.remove(data.officers)

print("ALL TESTS PASS")
