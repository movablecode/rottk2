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

  -- ---- MC3: CK3 스타일 인터랙티브 이벤트 체인 ----
  { id="ck_cao_heir_dispute",
    title = "조비와 조식의 후계 다툼",
    category = "succession",
    year = 217, month = 1, hist = 0, once = true,
    who = { "caocao", "caopi", "caozhi" },
    trigger = {
      min_year = 210, max_year = 225,
      player_fid = "cao",
      alive = { "caocao", "caopi", "caozhi" },
      relation = { a = "caopi", b = "caozhi", max = 0 },
    },
    mtth = { months = 18 },
    weight = 120,
    lines = {
      { who = "caopi",  mood = "calm",     text = "대업은 법도와 절제로 지켜야 하옵니다. 세자 자리를 바로잡으소서." },
      { who = "caozhi", mood = "romantic", text = "사람의 마음을 얻지 못한 법도가 어찌 천하를 품겠나이까." },
    },
    options = {
      {
        text = "장자 조비를 세자로 정한다",
        tags = { "caution", "ambition" },
        requirement = { min_trait = { axis = "caution", val = 5 }, min_gold = 100 },
        effect = {
          heir = "caopi",
          gold = -100,
          legitimacy = 4,
          relations = {
            { a = "caocao", b = "caopi",  delta = 15 },
            { a = "caopi",  b = "caozhi", delta = -20 },
          },
        },
        next = "ck_cao_heir_aftermath_pi",
        next_delay = 0,
      },
      {
        text = "재능을 중시해 조식을 총애한다",
        tags = { "romantic", "benevolence" },
        requirement = { min_trait = { axis = "romantic", val = 6 } },
        effect = {
          heir = "caozhi",
          popularity = 4,
          legitimacy = -3,
          relations = {
            { a = "caocao", b = "caozhi", delta = 15 },
            { a = "caopi",  b = "caozhi", delta = -30 },
          },
        },
        next = "ck_cao_heir_aftermath_zhi",
        next_delay = 0,
      },
      {
        text = "결정을 미루고 둘을 시험한다",
        tags = { "caution" },
        effect = {
          legitimacy = -1,
          relations = { { a = "caopi", b = "caozhi", delta = -8 } },
        },
      },
    },
  },
  { id="ck_cao_heir_aftermath_pi",
    title = "칠보시의 그림자",
    category = "succession",
    chain_only = true, once = true,
    who = { "caopi", "caozhi" },
    lines = {
      { who = "caopi",  mood = "sharp", text = "아우여, 법도가 정해졌으니 이제는 시나 지으며 물러나 있거라." },
      { who = "caozhi", mood = "sad",   text = "콩을 삶는데 콩대를 태우니, 어찌 이리 급히 몰아세우시는가..." },
    },
    options = {
      {
        text = "조식을 외지로 보내 분란을 막는다",
        tags = { "caution" },
        effect = { legitimacy = 3, relations = { { a = "caopi", b = "caozhi", delta = -10 } } },
      },
      {
        text = "형제의 화해를 중재한다",
        tags = { "benevolence" },
        requirement = { min_trait = { axis = "benevolence", val = 6 } },
        effect = { popularity = 3, relations = { { a = "caopi", b = "caozhi", delta = 15 } } },
      },
    },
  },
  { id="ck_cao_heir_aftermath_zhi",
    title = "원로의 침묵",
    category = "succession",
    chain_only = true, once = true,
    who = { "caocao", "caopi" },
    lines = {
      { who = "caopi",  mood = "cold",   text = "부친의 뜻을 거스를 순 없으나, 장자의 명분을 저버린 대가는 클 것입니다." },
      { who = "caocao", mood = "solemn", text = "조정이 술렁이는구나. 더 큰 균열이 나기 전에 단속해야 한다." },
    },
    options = {
      {
        text = "조비에게 요직을 맡겨 달랜다",
        tags = { "cunning", "caution" },
        requirement = { min_gold = 150 },
        effect = { gold = -150, relations = { { a = "caocao", b = "caopi", delta = 12 } } },
      },
      {
        text = "군법으로 반발을 억누른다",
        tags = { "ambition" },
        effect = { legitimacy = 2, popularity = -5 },
      },
    },
  },
  { id="ck_yuan_brothers_rift",
    title = "하북 후계 파벌의 반목",
    category = "relation",
    year = 200, month = 1, hist = 0, once = true,
    who = { "yuanshao", "yuantan", "yuanshang" },
    trigger = {
      min_year = 195, max_year = 210,
      player_fid = "yuan",
      alive = { "yuanshao", "yuantan", "yuanshang" },
      relation = { a = "yuantan", b = "yuanshang", max = -20 },
    },
    mtth = { months = 12 },
    weight = 110,
    lines = {
      { who = "yuantan",   mood = "angry", text = "장자인 나를 젖혀 두고 막내 원상만 편애하시니 원통하옵니다!" },
      { who = "yuanshang", mood = "proud", text = "형님께서 먼저 조정의 화합을 깨뜨리신 것 아닙니까." },
    },
    options = {
      {
        text = "장자 원담의 공을 인정한다",
        tags = { "caution" },
        effect = {
          heir = "yuantan",
          relations = {
            { a = "yuanshao", b = "yuantan",   delta = 18 },
            { a = "yuanshao", b = "yuanshang", delta = -15 },
          },
        },
      },
      {
        text = "총애하는 원상을 밀어준다",
        tags = { "ambition" },
        effect = {
          heir = "yuanshang",
          relations = {
            { a = "yuanshao", b = "yuanshang", delta = 15 },
            { a = "yuanshao", b = "yuantan",   delta = -20 },
          },
        },
      },
    },
  },

  -- ---- MC4: 스트레스 붕괴 이벤트 ----
  { id="ck_stress_debauched",
    title = "스트레스 붕괴 — 방탕",
    category = "stress",
    chain_only = true, once = false,
    lines = {
      { mood = "wild", text = "억눌린 심화를 이기지 못하고 연회와 술에 빠져 국정을 잠시 내려놓았다." },
    },
    options = {
      { text = "하룻밤 크게 취해 시름을 잊는다", effect = { gold = -200, popularity = -4 } },
      { text = "억지로 정신을 가다듬는다", effect = { legitimacy = -2 } },
    },
  },
  { id="ck_stress_melancholic",
    title = "스트레스 붕괴 — 우울",
    category = "stress",
    chain_only = true, once = false,
    lines = {
      { mood = "sad", text = "끝없는 선택의 무게에 마음이 가라앉아 주변의 부름에도 쉽사리 응답하지 못한다." },
    },
    options = {
      { text = "잠시 물러나 홀로 쉰다", effect = { morale = -5, popularity = -2 } },
      { text = "측근에게 속마음을 털어놓는다", effect = { loyal = -3, legitimacy = -1 } },
    },
  },
  { id="ck_stress_wrathful",
    title = "스트레스 붕괴 — 폭노",
    category = "stress",
    chain_only = true, once = false,
    lines = {
      { mood = "furious", text = "분노가 임계를 넘어 조정에서 큰 소리로 질타하며 군신들의 간담을 서늘하게 했다." },
    },
    options = {
      { text = "격노를 터뜨려 위엄을 세운다", effect = { legitimacy = 2, popularity = -5 } },
      { text = "깊은 숨을 쉬고 사과한다", effect = { popularity = 1, legitimacy = -3 } },
    },
  },

  -- ---- MC6: 활동(연회·사냥·혼례) 이벤트 체인 ----
  { id="ck_act_hongmen_feast",
    title = "호좌연의 살기",
    category = "activity",
    chain_only = true, once = false,
    lines = {
      { mood = "tense", text = "연회가 무르익자 장막 뒤에서 칼날이 번뜩인다. 옛 홍문연을 떠올리게 하는 험악한 분위기다!" },
    },
    options = {
      {
        text = "호위 무장을 불러 정면으로 맞선다",
        tags = { "valour" },
        effect = { morale = 5, legitimacy = 3 },
      },
      {
        text = "화장실을 핑계 삼아 유유히 빠져나온다",
        tags = { "caution", "cunning" },
        effect = { popularity = -2 },
      },
    },
  },
  { id="ck_act_dong_feast",
    title = "동탁의 주연과 위협",
    category = "activity",
    chain_only = true, once = false,
    who = { "dongzhuo", "lubu" },
    lines = {
      { who = "dongzhuo", mood = "furious", text = "술잔을 받지 않는 자는 모두 역심이 있는 자다! 끌어내라!" },
      { who = "lubu",     mood = "cold",    text = "장막이 들썩이고, 연회장의 공기가 순식간에 얼어붙었다." },
    },
    options = {
      {
        text = "조용히 잔을 비워 화를 피한다",
        tags = { "caution" },
        effect = { popularity = -3, legitimacy = 2 },
      },
      {
        text = "대의명분으로 호통쳐 기세를 꺾는다",
        tags = { "valour", "benevolence" },
        requirement = { min_trait = { axis = "valour", val = 6 } },
        effect = { popularity = 6, legitimacy = 4 },
      },
    },
  },
  { id="ck_act_cao_feast",
    title = "조조의 연회와 청매자주",
    category = "activity",
    chain_only = true, once = false,
    who = { "caocao", "liubei" },
    lines = {
      { who = "caocao", mood = "smile", text = "천하의 영웅이란 오직 그대와 나, 둘뿐이오." },
      { who = "liubei", mood = "wary",  text = "천둥소리에 젓가락을 떨어뜨릴 뻔하며 급히 시선을 돌렸다." },
    },
    options = {
      {
        text = "웃으며 시를 읊어 마음을 감춘다",
        tags = { "cunning", "romantic" },
        effect = { legitimacy = 3, popularity = 2 },
      },
      {
        text = "거침없이 야망을 드러내 시험한다",
        tags = { "ambition", "valour" },
        effect = { morale = 6, popularity = -2 },
      },
    },
  },

  -- ---- MC7: 조정 파벌 요구 이벤트 ----
  { id="ck_court_war_demand",
    title = "주전파의 출병 주청",
    category = "court",
    chain_only = true, once = false,
    lines = {
      { mood = "fierce", text = "주전파 장수들이 조정에 모여 즉각적인 북벌·토벌을 거세게 주청하고 있다." },
    },
    options = {
      { text = "주전파의 뜻을 받아들인다", tags = { "valour", "ambition" }, effect = { morale = 6, legitimacy = 2, gold = -100 } },
      { text = "신중론을 내세워 거절한다", tags = { "caution" }, effect = { popularity = -4, legitimacy = -2 } },
    },
  },
  { id="ck_court_han_demand",
    title = "복한파의 상소",
    category = "court",
    chain_only = true, once = false,
    lines = {
      { mood = "solemn", text = "복한파 원로들이 한실의 대의를 세우고 천자의 권위를 높일 것을 요구했다." },
    },
    options = {
      { text = "상소를 받아들여 예를 갖춘다", tags = { "benevolence" }, effect = { legitimacy = 5, popularity = 4, gold = -120 } },
      { text = "군국의 실리를 앞세워 물리친다", tags = { "ambition", "cunning" }, effect = { legitimacy = -4, popularity = -3 } },
    },
  },
}

return EVENTS
