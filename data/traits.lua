-- data/traits.lua — M7 6-axis officer personality traits (1..12 integer scale).
-- Axes: ambition(야심), valour(무용), cunning(책략), benevolence(인덕), romantic(낭만), caution(신중).

local M = {}

M.AXES = { "ambition", "valour", "cunning", "benevolence", "romantic", "caution" }
M.LABELS = {
  ambition    = "야심",
  valour      = "무용",
  cunning     = "책략",
  benevolence = "인덕",
  romantic    = "낭만",
  caution     = "신중",
}
M.COLORS = {
  ambition    = "#f06e6e",
  valour      = "#ffd400",
  cunning     = "#5aa0dc",
  benevolence = "#6ef0c8",
  romantic    = "#d2a8ff",
  caution     = "#e5c07b",
}

-- Curated baselines for famous Three Kingdoms figures (exact novel archetypes).
-- Engine applies small deterministic ±1 flaw variance from state seed so replays vary slightly.
-- Format: { ambition, valour, cunning, benevolence, romantic, caution }
M.BASE = {
  -- WEI
  caocao     = { 12,  7, 12,  6, 10,  9 },
  caopi      = { 11,  6, 10,  5,  9, 10 },
  caorui     = {  9,  5,  9,  6,  7,  9 },
  caozhi     = {  4,  3,  8,  9, 12,  6 },
  caoren     = {  6, 10,  8,  8,  5, 10 },
  caohong    = {  6,  9,  5,  7,  6,  6 },
  caozhen    = {  7,  9,  7,  7,  5,  9 },
  caoxiu     = {  7,  8,  6,  6,  5,  6 },
  caozhang   = {  7, 11,  4,  6,  7,  4 },
  caoshuang  = {  9,  4,  4,  6,  7,  3 },
  xiahoudun  = {  6, 11,  5,  8,  7,  6 },
  xiahouyuan = {  6, 11,  5,  7,  6,  5 },
  xiahouba   = {  6,  9,  6,  8,  6,  7 },
  xiahoushang= {  6,  7,  7,  7,  8,  8 },
  zhangliao  = {  7, 11,  9,  8,  7,  9 },
  xuhuang    = {  5, 10,  8,  8,  5, 10 },
  zhanghe    = {  6, 10,  9,  7,  6, 10 },
  yuejin     = {  6,  9,  6,  7,  5,  8 },
  yujin      = {  6,  8,  7,  6,  4,  9 },
  dianwei    = {  4, 12,  2,  7,  6,  4 },
  xuchu      = {  3, 12,  2,  7,  5,  5 },
  pangde     = {  6, 11,  6,  8,  7,  7 },
  xunyu      = {  5,  3, 11, 10,  8, 11 },
  xunyou     = {  4,  3, 11,  8,  6, 11 },
  jiaxu      = {  8,  3, 12,  4,  4, 12 },
  guojia     = {  7,  3, 12,  6, 11,  7 },
  chengyu    = {  7,  4, 10,  5,  5, 10 },
  simayi     = { 12,  6, 12,  4,  5, 12 },
  simashi    = { 11,  7, 11,  4,  5, 10 },
  simazhao   = { 12,  6, 11,  4,  5, 10 },
  dengai     = {  8,  9, 10,  7,  5,  9 },
  zhonghui   = { 12,  7, 11,  4,  6,  5 },
  manchong   = {  6,  5,  9,  7,  4, 10 },
  chenqun    = {  6,  2,  9,  9,  6, 11 },
  hua_xin    = {  8,  2,  8,  5,  4, 10 },
  wenpin     = {  4,  9,  7,  8,  5,  9 },
  zangba     = {  7,  9,  6,  7,  6,  7 },
  lidians    = {  5,  8,  8,  8,  5, 10 },
  lidian     = {  5,  8,  8,  8,  5, 10 },
  -- SHU
  liubei     = {  8,  7,  8, 12, 10,  9 },
  guanyu     = {  7, 12,  8, 10, 10,  7 },
  zhangfei   = {  5, 12,  5,  8,  9,  2 },
  zhaoyun    = {  4, 11,  8, 11,  8, 10 },
  machao     = {  9, 12,  6,  7,  9,  4 },
  huangzhong = {  5, 11,  7,  9,  7,  8 },
  zhugeliang = {  6,  4, 12, 10, 10, 12 },
  pangtong   = {  7,  4, 12,  7, 10,  6 },
  fazheng    = {  8,  5, 11,  5,  7,  7 },
  jiangwei   = {  8, 10, 10,  9,  8,  7 },
  weiyan     = { 10, 11,  7,  5,  6,  4 },
  xushu      = {  5,  7, 11, 10,  9, 11 },
  guanping   = {  4,  9,  7,  9,  7,  8 },
  guanxing   = {  5, 10,  7,  9,  8,  7 },
  zhangbao   = {  5, 10,  5,  8,  8,  4 },
  malang     = {  5,  4,  9,  9,  8,  9 },
  masu       = {  8,  4,  8,  6,  8,  3 },
  jian_yong  = {  3,  3,  7,  9, 10,  7 },
  jianyong   = {  3,  3,  7,  9, 10,  7 },
  mifang     = {  7,  5,  5,  4,  4,  5 },
  liaohua    = {  4,  8,  6,  9,  6,  8 },
  wangping   = {  5,  9,  8,  8,  5, 10 },
  fei_yi     = {  5,  3,  9, 10,  8, 10 },
  feiyi      = {  5,  3,  9, 10,  8, 10 },
  jiangwan   = {  5,  3,  9, 10,  6, 11 },
  yanzhi     = {  5,  7,  7,  8,  6,  8 },
  liushan    = {  3,  2,  3,  8,  6,  7 },
  huangyueying = { 4, 3, 11,  9,  9, 10 },
  guanyinping  = { 4, 9,  7,  9,  9,  8 },
  -- WU
  sunjian    = {  9, 11,  8,  8,  8,  5 },
  sunce      = { 10, 12,  8,  8, 11,  4 },
  sunquan    = { 10,  6, 10,  9,  8, 10 },
  zhouyu     = {  9,  9, 12,  8, 12,  7 },
  lusu       = {  5,  5, 10, 11,  8, 10 },
  luxun      = {  7,  7, 12,  8,  7, 12 },
  lvmeng     = {  6, 10, 10,  8,  6, 10 },
  ganning    = {  7, 11,  7,  7, 10,  4 },
  taishici   = {  5, 11,  7,  9,  8,  7 },
  huanggai   = {  4, 10,  7,  9,  7,  8 },
  chengpu    = {  5,  9,  8,  9,  6, 10 },
  handang    = {  4,  9,  6,  8,  6,  8 },
  zhoutai    = {  3, 11,  4,  9,  5,  7 },
  lingtong   = {  5, 10,  6,  8,  7,  5 },
  dingfeng   = {  5, 10,  8,  8,  5,  9 },
  zhangzhao  = {  6,  2,  9,  8,  6, 12 },
  zhugejin   = {  4,  4,  9, 10,  7, 11 },
  gujia      = {  4,  3,  9,  9,  6, 10 },
  guotai     = {  5,  7,  7,  8,  6,  8 },
  xusheng    = {  5,  9,  8,  8,  6,  9 },
  zhuran     = {  6,  8,  8,  7,  6,  9 },
  panzhang   = {  7,  8,  6,  5,  6,  6 },
  da_qiao    = {  3,  2,  6, 10, 11,  9 },
  xiao_qiao  = {  3,  2,  6,  9, 12,  8 },
  sunshangxiang = { 6, 9, 7, 8, 10, 5 },
  -- WARLORDS / OTHER
  dongzhuo   = { 12,  9,  5,  1,  7,  3 },
  lubu       = { 11, 12,  4,  3, 10,  2 },
  diaochan   = {  6,  3,  9,  8, 12,  8 },
  chengong   = {  7,  4, 10,  7,  8,  9 },
  gaoshun    = {  3, 10,  7,  9,  5, 10 },
  yuanshao   = { 11,  7,  7,  7,  9,  4 },
  yuanshu    = { 12,  5,  5,  2,  8,  2 },
  tianfeng   = {  5,  3, 11,  8,  6, 11 },
  jushou     = {  5,  4, 10,  9,  6, 11 },
  shenpei    = {  6,  6,  8,  7,  6,  8 },
  yanliang   = {  6, 11,  4,  6,  6,  3 },
  wenchou    = {  6, 11,  4,  6,  6,  3 },
  liubiao    = {  6,  4,  8,  9,  9, 10 },
  liuzhang   = {  4,  3,  5,  9,  6,  9 },
  liuyan     = {  9,  4,  8,  7,  6,  8 },
  kongrong   = {  4,  3,  7, 10, 11,  6 },
  gongsunzan = {  9, 10,  6,  6,  8,  4 },
  tao_qian   = {  4,  4,  6, 11,  8,  9 },
  taoqian    = {  4,  4,  6, 11,  8,  9 },
  mateng     = {  8, 10,  6,  8,  7,  6 },
  hansui     = {  9,  7,  8,  6,  6,  8 },
  meng_huo   = {  8, 11,  4,  7,  9,  3 },
  menghuo    = {  8, 11,  4,  7,  9,  3 },
  zhurong    = {  7, 10,  6,  7,  9,  4 },
  shixie     = {  6,  4,  8,  9,  6, 11 },
  zhanglu    = {  6,  4,  8, 10,  8,  9 },
  huatuo     = {  2,  3, 10, 12,  8, 11 },
  zhangjiao  = { 11,  5, 10,  8, 11,  5 },
}

-- Clamp integer 1..12
local function clamp12(v)
  v = math.floor(v + 0.5)
  if v < 1 then return 1 elseif v > 12 then return 12 end
  return v
end

-- Deterministic hash from string id + seed (pure LuaJIT 5.1 safe, no bitwise ops needed)
local function hash_val(seed, id, salt)
  local h = (seed or 1) % 2147483647
  for i = 1, #id do
    h = (h * 131 + id:byte(i) + (salt or 0) * 17) % 2147483647
  end
  h = (h * 1103515245 + 12345 + (salt or 0) * 97) % 2147483648
  return h / 2147483648 -- [0, 1)
end

-- Generate deterministic 6-axis traits for any officer def given a seed.
function M.generate(def, seed)
  local id = def.id or "unknown"
  local base = M.BASE[id]
  local out = {}
  if base then
    -- Famous hero: fixed curated baseline + ±1 deterministic flaw (clamped 1..12)
    -- Keep iconic anchors strictly faithful (e.g., ambition>=10 for Cao Cao, etc.)
    for i, ax in ipairs(M.AXES) do
      local r = hash_val(seed, id, i)
      local delta = (r < 0.25) and -1 or ((r > 0.75) and 1 or 0)
      local v = clamp12(base[i] + delta)
      if id == "caocao" and ax == "ambition" and v < 10 then v = 10 end
      if id == "xushu" and ax == "caution" and v < 10 then v = 10 end
      if id == "zhangfei" and ax == "valour" and v < 11 then v = 11 end
      if id == "zhangfei" and ax == "caution" and v > 3 then v = 3 end
      out[ax] = v
    end
  else
    -- Non-famous officer: stat-derived formula + ±2 deterministic variance
    local ldr = def.ldr or 50
    local war = def.war or 50
    local int = def.int or 50
    local pol = def.pol or 50
    local chr = def.chr or 50
    local raw = {
      ambition    = 2 + (ldr * 0.04 + int * 0.03 + war * 0.015),
      valour      = 1 + (war * 0.095 + ldr * 0.015),
      cunning     = 1 + (int * 0.095 + pol * 0.015),
      benevolence = 1 + (chr * 0.075 + pol * 0.035),
      romantic    = 2 + (chr * 0.045 + war * 0.025 + int * 0.015),
      caution     = 2 + (pol * 0.055 + int * 0.035 - war * 0.01),
    }
    for i, ax in ipairs(M.AXES) do
      local r = hash_val(seed, id, i + 10)
      local delta = math.floor(r * 5) - 2 -- -2..+2
      out[ax] = clamp12(raw[ax] + delta)
    end
  end
  return out
end

function M.dominant(traits)
  if type(traits) ~= "table" then return nil, nil, 0 end
  local best_ax, best_v = nil, -1
  for _, ax in ipairs(M.AXES) do
    local v = tonumber(traits[ax]) or 0
    if v > best_v then best_ax, best_v = ax, v end
  end
  return best_ax, M.LABELS[best_ax], best_v
end

return M
