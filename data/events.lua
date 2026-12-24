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
    text="董卓が洛陽入り、京師を制す。漢室の威光堕つ。",
    effect=function(s)
      buff_all(s, "dong", 500, 8, 5)
      buff_all(s, "han", -300, -10, -8)
    end },
  { id="xiaoti_inherited", year=189, month=10, hist=1,
    text="董卓、何進の兵を併呑し勢い益々盛ん。",
    cond=function(s) return alive_fid(s, "dong") end,
    effect=function(s)
      local c = city(s, "changan") or city(s, "luoyang")
      if c then c.troops = c.troops + 6000 end
    end },
  { id="guandong_coalition", year=190, month=2, hist=2,
    text="関東の諸侯、董卓討ちを盟つ。天下騒乱の巻頭。",
    cond=function(s) return alive_fid(s, "dong") end,
    effect=function(s)
      for _, fid in ipairs({ "cao", "yuan", "gongsun", "tao", "yuanshu", "liubiao" }) do
        if alive_fid(s, fid) then buff_all(s, fid, 200, 5, 3) end
      end
      if alive_fid(s, "dong") then buff_all(s, "dong", 0, -5, nil) end
    end },
  { id="changan_relocation", year=191, month=8, hist=1,
    text="董卓、長安へ遷都、洛陽を灰燼に帰す。",
    cond=function(s) return alive_fid(s, "dong") and city(s, "changan") and city(s, "changan").fid == "dong" end,
    effect=function(s)
      local l = city(s, "luoyang")
      if l and l.fid == "dong" then l.morale = 40; l.trade = math.max(10, l.trade - 20) end
      buff_all(s, "dong", 300, 3, nil)
    end },
  { id="dongzhuo_death", year=192, month=5, hist=2,
    text="司徒王允の計、呂布が董卓を誅す。しかし長安は乱れる。",
    cond=function(s) return alive_fid(s, "dong") end,
    effect=function(s)
      damage_fid(s, "dong", 0.3, 25)
      buff_all(s, "dong", -400, nil, -15)
    end },
  { id="luoyang_chaos", year=193, month=4, hist=1,
    text="李傕・郭汜の乱。三輔は血の海と化す。",
    cond=function(s)
      local c = city(s, "changan"); return c and c.fid == "dong"
    end,
    effect=function(s)
      damage_fid(s, "dong", 0.2, 15)
    end },
  { id="yuanshu_zihou", year=193, month=11, hist=1,
    text="袁術、帝位を窺い人心騒々しい。",
    cond=function(s) return alive_fid(s, "yuanshu") end,
    effect=function(s)
      buff_all(s, "yuanshu", -200, -6, -5)
    end },
  { id="taoqian_fall", year=195, month=12, hist=1,
    text="徐州が乱世の波に飲まれ、陶謙病没す。",
    cond=function(s) return alive_fid(s, "tao") end,
    effect=function(s)
      damage_fid(s, "tao", 0.25, 15)
    end },
  { id="jianye_move", year=195, month=6, hist=1,
    text="孫策、江東へ野望を 품다。",
    cond=function(s) return alive_fid(s, "sun") end,
    effect=function(s)
      buff_all(s, "sun", 250, 8, 5)
    end },
  { id="xian_emperor", year=196, month=1, hist=2,
    text="曹操が天子を奉じ許都に据う。奉戴の大義を手にす。",
    cond=function(s) return alive_fid(s, "cao") end,
    effect=function(s)
      buff_all(s, "cao", 400, 10, 10)
    end },
  { id="fengtian_zhadian", year=198, month=3, hist=1,
    text="吕布、下邳で討たれる。勇将の最期。",
    cond=function(s) return alive_fid(s, "tao") end,
    effect=function(s)
      damage_fid(s, "tao", 0.3, 20)
    end },
  { id="guandu", year=200, month=7, hist=2,
    text="官渡、曹操が紹の糧道を焼く。北方の行方が決する。",
    cond=function(s) return alive_fid(s, "cao") and alive_fid(s, "yuan") end,
    effect=function(s)
      damage_fid(s, "yuan", 0.35, 20)
      buff_all(s, "cao", 300, 15, 8)
    end },
  { id="qingzhou_fleet", year=200, month=11, hist=1,
    text="荊州水軍が長江を制し、劉表の地位は盤石に。",
    cond=function(s) return alive_fid(s, "liubiao") end,
    effect=function(s)
      local c = city(s, "xiangyang")
      if c then c.troops = c.troops + 5000 end
      buff_all(s, "liubiao", 200, 5, nil)
    end },
  { id="sangu_luzu", year=200, month=12, hist=1,
    text="魯粛、孫権に鼎足の策を進す。",
    cond=function(s) return alive_fid(s, "sun") end,
    effect=function(s)
      buff_all(s, "sun", 150, 5, 3)
    end },
  { id="red_cliff", year=208, month=11, hist=2,
    text="赤壁、曹操の連環船は周瑜の火に散る。天下三分の機。",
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
    text="界橋の戦い。公孫瓚の白馬義従が袁紹軍を破る。",
    cond=function(s) return alive_fid(s, "gongsun") and alive_fid(s, "yuan") end,
    effect=function(s)
      buff_all(s, "gongsun", 0, 8, 3)
      damage_fid(s, "yuan", 0.08, 8)
    end },
  { id="lvbu_puyang", year=194, month=8, hist=1,
    text="呂布、兗州に反乱し濮陽を奪う。曹操の根拠が揺らぐ。",
    cond=function(s) return alive_fid(s, "cao") end,
    effect=function(s)
      damage_fid(s, "cao", 0.12, 10)
    end },
  { id="sun_ce", year=195, month=1, hist=1,
    text="孫策、父の旧部を収め江東へ渡り、江東の基業を開く。",
    cond=function(s) return alive_fid(s, "sun") end,
    effect=function(s)
      buff_all(s, "sun", 200, 12, 6)
    end },
  { id="zhangxiu", year=196, month=12, hist=1,
    text="張繡、宛で曹操に降る。荊州の道が開ける。",
    cond=function(s) return alive_fid(s, "cao") end,
    effect=function(s)
      buff_all(s, "cao", 100, 6, 3)
    end },
  { id="yuanshu_fuhan", year=197, month=3, hist=2,
    text="袁術、寿春で帝号を称す。内外の非難一気に高まる。",
    cond=function(s) return alive_fid(s, "yuanshu") end,
    effect=function(s)
      buff_all(s, "yuanshu", -200, -15, -12)
    end },
  { id="xiapi_fall", year=199, month=1, hist=1,
    text="下邳が落ち呂布誅される。徐州の地図が塗り替わる。",
    cond=function(s) return alive_fid(s, "cao") end,
    effect=function(s)
      buff_all(s, "cao", 0, 8, 4)
      if alive_fid(s, "tao") then damage_fid(s, "tao", 0.15, 12) end
    end },
  { id="baima", year=200, month=3, hist=1,
    text="白馬の戦い。関羽が顔良を斬り、袁紹軍の鋭気がくじれる。",
    cond=function(s) return alive_fid(s, "cao") and alive_fid(s, "yuan") end,
    effect=function(s)
      buff_all(s, "cao", 0, 8, 0)
      damage_fid(s, "yuan", 0.08, 8)
    end },
  { id="lusu_death", year=217, month=11, hist=1,
    text="魯粛が逝き、荊州の和議がほころびる。",
    cond=function(s) return alive_fid(s, "sun") end,
    effect=function(s)
      buff_all(s, "sun", 0, -10, -5)
    end },
  { id="ruxu", year=213, month=1, hist=1,
    text="濡須口の戦い。孫権が曹操の水軍を退ける。",
    cond=function(s) return alive_fid(s, "sun") and alive_fid(s, "cao") end,
    effect=function(s)
      buff_all(s, "sun", 0, 6, 3)
      damage_fid(s, "cao", 0.10, 8)
    end },
}

return EVENTS
