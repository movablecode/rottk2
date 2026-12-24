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

print("ALL TESTS PASS")
