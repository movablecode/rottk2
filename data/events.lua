-- data/events.lua — ROTTK-2 史実イベント (hist gate: 1=準歴史で確実度65%, 2=歴史で確実)
-- schema: { id, year, month?, hist=0..2, cond?(s,M), effect?(s,M), text }
-- LuaJIT 5.1 互換を保つこと (pyro = mlua/luajit).

local function fid_cities(s, fid)
  local t = {}
  for cid, c in pairs(s.cities) do
    if c.fid == fid then t[#t+1] = c end
  end
  return t
end

local function buff_all(s, fid, dgold, dmorale, dloyal)
  for _, c in ipairs(fid_cities(s, fid)) do
    c.morale = math.min(100, math.max(0, c.morale + (dmorale or 0)))
  end
  if dgold then
    local f = s.factions[fid]
    if f then f.gold = math.max(0, f.gold + dgold) end
  end
  if dloyal then
    for _, o in ipairs(s.officers) do
      if o.status == "alive" and o.fid == fid then
        o.loyal = math.min(100, math.max(0, o.loyal + dloyal))
      end
    end
  end
end

local function damage_fid(s, fid, troops_loss, morale_loss)
  for _, c in ipairs(fid_cities(s, fid)) do
    c.troops = math.max(0, c.troops - math.floor(c.troops * troops_loss))
    c.morale = math.min(100, math.max(5, c.morale - morale_loss))
  end
end

local function city(s, cid) return s.cities[cid] end
local function alive_fid(s, fid) local f = s.factions[fid]; return f and not f.dead end

local EVENTS = {
  { id="dong_rise", year=189, month=9, hist=2,
    text = "동탁이 낙양에 입성하여 경사를 장악했다. 한실의 위광이 땅에 떨어졌다.",
    effect=function(s)
      buff_all(s, "dong", 500, 8, 5)
      buff_all(s, "han", -300, -10, -8)
    end },
  { id="xiaoti_inherited", year=189, month=10, hist=1,
    text = "동탁이 하진의 병력을 병탄하여 세력이 더욱 커졌다.",
    cond=function(s) return alive_fid(s, "dong") end,
    effect=function(s)
      local c = city(s, "changan") or city(s, "luoyang")
      if c then c.troops = c.troops + 6000 end
    end },
  { id="guandong_coalition", year=190, month=2, hist=2,
    text = "관동의 제후들이 동탁 토벌을 맹약했다. 천하 대란의 서막이 올랐다.",
    cond=function(s) return alive_fid(s, "dong") end,
    effect=function(s)
      for _, fid in ipairs({ "cao", "yuan", "gongsun", "tao", "yuanshu", "liubiao" }) do
        if alive_fid(s, fid) then buff_all(s, fid, 200, 5, 3) end
      end
      if alive_fid(s, "dong") then buff_all(s, "dong", 0, -5, nil) end
    end },
  { id="changan_relocation", year=191, month=8, hist=1,
    text = "동탁이 장안으로 천도하고 낙양을 잿더미로 만들었다.",
    cond=function(s) return alive_fid(s, "dong") and city(s, "changan") and city(s, "changan").fid == "dong" end,
    effect=function(s)
      local l = city(s, "luoyang")
      if l and l.fid == "dong" then l.morale = 40; l.trade = math.max(10, l.trade - 20) end
      buff_all(s, "dong", 300, 3, nil)
    end },
  { id="dongzhuo_death", year=192, month=5, hist=2,
    text = "사도 왕윤의 계책으로 여포가 동탁을 주살했다. 그러나 장안은 혼란에 빠졌다.",
    cond=function(s) return alive_fid(s, "dong") end,
    effect=function(s)
      damage_fid(s, "dong", 0.3, 25)
      buff_all(s, "dong", -400, nil, -15)
    end },
  { id="luoyang_chaos", year=193, month=4, hist=1,
    text = "이각과 곽사의 난이 일어나 삼보가 피바다로 변했다.",
    cond=function(s)
      local c = city(s, "changan"); return c and c.fid == "dong"
    end,
    effect=function(s)
      damage_fid(s, "dong", 0.2, 15)
    end },
  { id="yuanshu_zihou", year=193, month=11, hist=1,
    text = "원술이 제위를 엿보아 민심이 흉흉해졌다.",
    cond=function(s) return alive_fid(s, "yuanshu") end,
    effect=function(s)
      buff_all(s, "yuanshu", -200, -6, -5)
    end },
  { id="taoqian_fall", year=195, month=12, hist=1,
    text = "서주가 난세의 물결에 휩싸인 가운데 도겸이 병사했다.",
    cond=function(s) return alive_fid(s, "tao") end,
    effect=function(s)
      damage_fid(s, "tao", 0.25, 15)
    end },
  { id="jianye_move", year=195, month=6, hist=1,
    text = "손책이 강동에 대한 야망을 품었다.",
    cond=function(s) return alive_fid(s, "sun") end,
    effect=function(s)
      buff_all(s, "sun", 250, 8, 5)
    end },
  { id="xian_emperor", year=196, month=1, hist=2,
    text = "조조가 천자를 받들어 허도에 모셨다. 천자를 봉대한 대의를 손에 넣었다.",
    cond=function(s) return alive_fid(s, "cao") end,
    effect=function(s)
      buff_all(s, "cao", 400, 10, 10)
    end },
  { id="fengtian_zhadian", year=198, month=3, hist=1,
    text = "여포가 하비에서 토벌되었다. 용장의 최후였다.",
    cond=function(s) return alive_fid(s, "tao") end,
    effect=function(s)
      damage_fid(s, "tao", 0.3, 20)
    end },
  { id="guandu", year=200, month=7, hist=2,
    text = "관도에서 조조가 원소의 군량 보급로를 불태웠다. 북방의 패권이 결정되었다.",
    cond=function(s) return alive_fid(s, "cao") and alive_fid(s, "yuan") end,
    effect=function(s)
      damage_fid(s, "yuan", 0.35, 20)
      buff_all(s, "cao", 300, 15, 8)
    end },
  { id="qingzhou_fleet", year=200, month=11, hist=1,
    text = "형주 수군이 장강을 제압하여 유표의 지위가 반석 위에 올랐다.",
    cond=function(s) return alive_fid(s, "liubiao") end,
    effect=function(s)
      local c = city(s, "xiangyang")
      if c then c.troops = c.troops + 5000 end
      buff_all(s, "liubiao", 200, 5, nil)
    end },
  { id="sangu_luzu", year=200, month=12, hist=1,
    text = "노숙이 손권에게 천하 정립의 계책을 진언했다.",
    cond=function(s) return alive_fid(s, "sun") end,
    effect=function(s)
      buff_all(s, "sun", 150, 5, 3)
    end },
  { id="red_cliff", year=208, month=11, hist=2,
    text = "적벽에서 조조의 연환선이 주유의 화공에 불타 흩어졌다. 천하삼분의 기틀이 마련되었다.",
    cond=function(s)
      return alive_fid(s, "cao") and (alive_fid(s, "sun") or alive_fid(s, "liubiao"))
    end,
    effect=function(s)
      damage_fid(s, "cao", 0.3, 20)
      if alive_fid(s, "sun") then buff_all(s, "sun", 300, 15, 8) end
      if alive_fid(s, "liubiao") then buff_all(s, "liubiao", 200, 10, 5) end
    end },

  -- ---- 後半期 ----
  { id="qianling", year=191, month=11, hist=1,
    text = "계교 전투에서 공손찬의 백마의종이 원소군을 격파했다.",
    cond=function(s) return alive_fid(s, "gongsun") and alive_fid(s, "yuan") end,
    effect=function(s)
      buff_all(s, "gongsun", 0, 8, 3)
      damage_fid(s, "yuan", 0.08, 8)
    end },
  { id="lvbu_puyang", year=194, month=8, hist=1,
    text = "여포가 연주에서 반란을 일으켜 복양을 빼앗았다. 조조의 근거지가 흔들렸다.",
    cond=function(s) return alive_fid(s, "cao") end,
    effect=function(s)
      damage_fid(s, "cao", 0.12, 10)
    end },
  { id="sun_ce", year=195, month=1, hist=1,
    text = "손책이 부친의 옛 부하들을 거두어 강동으로 건너가 기틀을 열었다.",
    cond=function(s) return alive_fid(s, "sun") end,
    effect=function(s)
      buff_all(s, "sun", 200, 12, 6)
    end },
  { id="zhangxiu", year=196, month=12, hist=1,
    text = "장수가 완에서 조조에게 항복했다. 형주로 가는 길이 열렸다.",
    cond=function(s) return alive_fid(s, "cao") end,
    effect=function(s)
      buff_all(s, "cao", 100, 6, 3)
    end },
  { id="yuanshu_fuhan", year=197, month=3, hist=2,
    text = "원술이 수춘에서 황제를 칭했다. 안팎의 비난이 일제히 높아졌다.",
    cond=function(s) return alive_fid(s, "yuanshu") end,
    effect=function(s)
      buff_all(s, "yuanshu", -200, -15, -12)
    end },
  { id="xiapi_fall", year=199, month=1, hist=1,
    text = "하비가 함락되고 여포가 처형되었다. 서주의 판도가 바뀌었다.",
    cond=function(s) return alive_fid(s, "cao") end,
    effect=function(s)
      buff_all(s, "cao", 0, 8, 4)
      if alive_fid(s, "tao") then damage_fid(s, "tao", 0.15, 12) end
    end },
  { id="baima", year=200, month=3, hist=1,
    text = "백마 전투에서 관우가 안량을 베어 원소군의 예기를 꺾었다.",
    cond=function(s) return alive_fid(s, "cao") and alive_fid(s, "yuan") end,
    effect=function(s)
      buff_all(s, "cao", 0, 8, 0)
      damage_fid(s, "yuan", 0.08, 8)
    end },
  { id="lusu_death", year=217, month=11, hist=1,
    text = "노숙이 세상을 떠나 형주의 화의가 흔들렸다.",
    cond=function(s) return alive_fid(s, "sun") end,
    effect=function(s)
      buff_all(s, "sun", 0, -10, -5)
    end },
  { id="ruxu", year=213, month=1, hist=1,
    text = "유수구 전투에서 손권이 조조의 수군을 물리쳤다.",
    cond=function(s) return alive_fid(s, "sun") and alive_fid(s, "cao") end,
    effect=function(s)
      buff_all(s, "sun", 0, 6, 3)
      damage_fid(s, "cao", 0.10, 8)
    end },
}

return EVENTS
