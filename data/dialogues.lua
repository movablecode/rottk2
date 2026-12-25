-- data/dialogues.lua — M8 Dialogue corpus, 32 famous novel scenes, and
-- per-character context lines (all Korean, pure LuaJIT 5.1).

local M = {}

-- 32 Famous Three Kingdoms Novel Scenes
-- Each scene fires at most once per campaign when year & cond match.
M.SCENES = {
  {
    id = "peach", title = "도원결의", year = 184, who = { "liubei", "guanyu", "zhangfei" },
    cond = { min_year = 184, max_year = 210 },
    lines = {
      { who = "liubei",   mood = "solemn", text = "비록 성씨는 다르나 의형제를 맺어 마음을 하나로 합하자." },
      { who = "guanyu",   mood = "proud",  text = "이 관운장, 형님과 끝까지 뜻을 같이하겠습니다." },
      { who = "zhangfei", mood = "fierce", text = "같은 날 태어나진 못했어도 같은 날 죽기를 맹세하오!" },
    },
    choices = {
      { text = "천하를 위해 궐기한다", effect = { loyalty = 8, benevolence = 1, morale = 5 } },
      { text = "민심을 먼저 살핀다",   effect = { benevolence = 2, gold = 300 } },
    },
    effects = { morale = 4 },
  },
  {
    id = "three_visits", title = "삼고초려", year = 207, who = { "liubei", "zhugeliang" },
    cond = { min_year = 195 },
    lines = {
      { who = "liubei",     mood = "humble", text = "선생의 큰 뜻을 듣고자 세 번이나 초려를 찾았소." },
      { who = "zhugeliang", mood = "calm",   text = "천하를 셋으로 나누어 대업을 도모할 계책이 있사옵니다." },
      { who = "liubei",     mood = "joy",    text = "물고기가 물을 만난 듯하오! 부디 힘을 빌려 주시오." },
    },
    choices = {
      { text = "군사로 정중히 모신다", effect = { cunning = 1, loyal = 10, legitimacy = 5 } },
      { text = "먼저 출진을 청한다",   effect = { troops = 1000, caution = -1 } },
    },
  },
  {
    id = "chibi_eve", title = "적벽 전야 담판", year = 208, who = { "zhouyu", "zhugeliang" },
    cond = { min_year = 195 },
    lines = {
      { who = "zhouyu",     mood = "sharp", text = "조조의 백만 대군을 무엇으로 물리칠 수 있겠소?" },
      { who = "zhugeliang", mood = "calm",  text = "손바닥에 '불 화' 자 하나만 쓰면 그 답이 보입니다." },
      { who = "zhouyu",     mood = "grin",  text = "하하, 공명의 뜻과 나의 뜻이 같구나!" },
    },
    choices = {
      { text = "화공을 총력 준비한다", effect = { morale = 8, gold = -200 } },
      { text = "수군 방어를 굳힌다",   effect = { defi = 8, caution = 1 } },
    },
  },
  {
    id = "empty_fort", title = "공성의 계", year = 228, who = { "zhugeliang", "simayi" },
    cond = { min_year = 198 },
    lines = {
      { who = "zhugeliang", mood = "calm",  text = "성문을 활짝 열고 거문고를 탈 뿐이니, 흔들리지 마라." },
      { who = "simayi",     mood = "wary",  text = "제갈량은 평생 신중한 자다. 반드시 복병이 있을 것이다!" },
      { who = "zhugeliang", mood = "smile", text = "사마의의 신중함이 오히려 나의 빈 성을 살렸구나." },
    },
    choices = {
      { text = "침착히 후퇴를 준비한다", effect = { caution = 1, morale = 6 } },
      { text = "군세를 재정비해 역공한다", effect = { troops = 800, valour = 1 } },
    },
  },
  {
    id = "guan_solo", title = "관운장 천리주단기", year = 200, who = { "guanyu", "caocao" },
    cond = { min_year = 192 },
    lines = {
      { who = "caocao", mood = "respect", text = "황금과 비단으로도 운장의 마음을 붙잡을 수 없단 말이오?" },
      { who = "guanyu", mood = "solemn",  text = "형님의 소식을 들었으니 오관육장을 뚫고라도 돌아가겠습니다." },
      { who = "caocao", mood = "sigh",    text = "진정한 의리의 사내로구나. 길을 열어 주라!" },
    },
    choices = {
      { text = "의를 기려 보내 준다", effect = { benevolence = 2, legitimacy = 4 } },
      { text = "끝까지 만류해 본다",   effect = { ambition = 1, gold = -150 } },
    },
  },
  {
    id = "changban", title = "조운의 포로 구출", year = 208, who = { "zhaoyun", "liubei" },
    cond = { min_year = 192 },
    lines = {
      { who = "zhaoyun", mood = "fierce", text = "아두 공자를 품에 안고 적진 백만 사이를 뚫고 왔습니다!" },
      { who = "liubei",  mood = "moved",  text = "이 아이 하나 때문에 나의 명장 하나를 잃을 뻔했구나!" },
      { who = "zhaoyun", mood = "loyal",  text = "신은 죽는 날까지 주공의 곁을 지키겠습니다." },
    },
    choices = {
      { text = "조운을 크게 포상한다", effect = { loyal = 12, morale = 6 } },
      { text = "전군 사기를 북돋운다", effect = { troops = 1200, valour = 1 } },
    },
  },
  {
    id = "diaochan_chain", title = "여포와 초선", year = 192, who = { "lubu", "diaochan" },
    cond = { min_year = 189, max_year = 205 },
    lines = {
      { who = "diaochan", mood = "sad",    text = "장군께서 진정 강하시다면 어찌 이 한 몸을 구하지 못하시나이까." },
      { who = "lubu",     mood = "furious", text = "동탁의 오만이 극에 달했구나! 내가 직접 결단을 내리리라." },
      { who = "diaochan", mood = "soft",   text = "달이 구름에 가리듯, 천하의 흐름도 이제 바뀔 것입니다." },
    },
    choices = {
      { text = "연환의 계를 밀어붙인다", effect = { cunning = 1, gold = 400 } },
      { text = "정면으로 힘을 과시한다", effect = { valour = 1, morale = 5 } },
    },
  },
  {
    id = "wuzhang_rival", title = "사마의와 제갈량 대립", year = 234, who = { "zhugeliang", "simayi" },
    cond = { min_year = 200 },
    lines = {
      { who = "zhugeliang", mood = "tired", text = "사마의는 싸움을 피하고 시간만 끄는구나." },
      { who = "simayi",     mood = "calm",  text = "지치지 않고 버티는 자가 최후에 웃는 법이다." },
      { who = "zhugeliang", mood = "sigh",  text = "하늘이 조금만 더 시간을 허락한다면 좋으련만..." },
    },
    choices = {
      { text = "지구전으로 태세를 굳힌다", effect = { caution = 1, farm = 5 } },
      { text = "총공세를 감행한다",       effect = { troops = 900, morale = 5 } },
    },
  },
  {
    id = "baidi_trust", title = "백제성 탁고", year = 223, who = { "liubei", "zhugeliang" },
    cond = { min_year = 202 },
    lines = {
      { who = "liubei",     mood = "weak",  text = "공명의 재주는 조비보다 열 배나 뛰어나다. 후사를 맡기겠소." },
      { who = "zhugeliang", mood = "tears", text = "신이 어찌 감히 충성을 다하지 않겠습니까! 목숨을 바치겠습니다." },
    },
    choices = {
      { text = "유지를 받들어 내정을 다진다", effect = { loyal = 15, legitimacy = 6 } },
      { text = "복수를 위한 군비를 모은다",   effect = { troops = 1000, ambition = 1 } },
    },
  },
  {
    id = "dong_luoyang", title = "동탁의 낙양 입성", year = 189, who = { "dongzhuo", "lubu" },
    cond = { min_year = 189, max_year = 195 },
    lines = {
      { who = "dongzhuo", mood = "cruel", text = "천자를 쥔 자가 곧 천하의 주인이다! 누가 감히 거역하리요?" },
      { who = "lubu",     mood = "proud", text = "방천화극이 있는 한 어떤 반동탁군도 두렵지 않습니다." },
    },
    choices = {
      { text = "강경 진압에 나선다", effect = { troops = 1000, legitimacy = -3 } },
      { text = "명분을 정비한다",     effect = { gold = 500, legitimacy = 3 } },
    },
  },
  {
    id = "hulao_duel", title = "호뢰관 삼영전여포", year = 190, who = { "lubu", "zhangfei" },
    cond = { min_year = 189, max_year = 200 },
    lines = {
      { who = "zhangfei", mood = "fierce", text = "세 성의 종놈아, 이 장비와 한판 겨루자!" },
      { who = "lubu",     mood = "arrogant", text = "하찮은 것들이 떼로 덤벼 보아라!" },
      { who = "guanyu",   mood = "calm",   text = "아우야, 나도 함께 가겠다!" },
    },
    choices = {
      { text = "기세로 돌파한다",   effect = { valour = 1, morale = 6 } },
      { text = "진형을 유지한다",   effect = { defi = 6, caution = 1 } },
    },
  },
  {
    id = "guandu_clash", title = "관도대전", year = 200, who = { "caocao", "yuanshao" },
    cond = { min_year = 193 },
    lines = {
      { who = "yuanshao", mood = "proud", text = "하북의 대군이 강을 건너면 조조는 하루도 버티지 못하리라." },
      { who = "caocao",   mood = "sharp", text = "병력은 많으나 결단이 부족한 자다. 오소의 군량을 노린다!" },
    },
    choices = {
      { text = "군량 기습을 단행한다", effect = { gold = 600, cunning = 1 } },
      { text = "견고한 방어전을 펼친다", effect = { defi = 8, farm = 4 } },
    },
  },
  {
    id = "plum_wine", title = "청매자주 논영웅", year = 199, who = { "caocao", "liubei" },
    cond = { min_year = 191 },
    lines = {
      { who = "caocao", mood = "grin",   text = "천하의 영웅을 논하자면 오직 그대와 나뿐이라오." },
      { who = "liubei", mood = "hidden", text = "어이쿠, 천둥 소리에 젓가락을 떨어뜨리고 말았소이다." },
      { who = "caocao", mood = "laugh",  text = "천둥에 놀라다니, 과연 내가 잘못 보았는가?" },
    },
    choices = {
      { text = "겸손하게 발톱을 숨긴다", effect = { caution = 2, cunning = 1 } },
      { text = "기상을 숨기지 않는다",   effect = { ambition = 1, morale = 4 } },
    },
  },
  {
    id = "jingzhou_entry", title = "형주 무혈 입성", year = 208, who = { "liubei", "liubiao" },
    cond = { min_year = 194 },
    lines = {
      { who = "liubiao", mood = "calm", text = "형주의 백성들이 현덕 공의 덕망을 높이 사오." },
      { who = "liubei",  mood = "warm", text = "백성을 지키는 것이 장부의 본분이지요." },
    },
    choices = {
      { text = "선정을 베푼다", effect = { benevolence = 2, morale = 6 } },
      { text = "수군을 정비한다", effect = { troops = 1000 } },
    },
  },
  {
    id = "two_qiaos", title = "강동의 이교", year = 200, who = { "zhouyu", "sunce" },
    cond = { min_year = 191 },
    lines = {
      { who = "sunce",  mood = "joy",  text = "공근아, 이교를 얻었으니 강동의 봄이 더욱 빛나구나!" },
      { who = "zhouyu", mood = "warm", text = "형제와 뜻을 함께하니 무엇이 두렵겠습니까." },
    },
    choices = {
      { text = "연회를 열어 사기를 높인다", effect = { romantic = 1, morale = 6 } },
      { text = "내정에 집중한다",           effect = { trade = 6, gold = 300 } },
    },
  },
  {
    id = "bitter_ruse", title = "고육지계", year = 208, who = { "zhouyu", "huanggai" },
    cond = { min_year = 194 },
    lines = {
      { who = "huanggai", mood = "resolute", text = "이 늙은 몸이 매를 맞아 적을 속일 수 있다면 기꺼이 감수하겠습니다." },
      { who = "zhouyu",   mood = "moved",    text = "노장군의 충의를 잊지 않겠소!" },
    },
    choices = {
      { text = "계책을 승인한다", effect = { cunning = 1, morale = 7 } },
      { text = "다른 방도를 찾는다", effect = { benevolence = 1, caution = 1 } },
    },
  },
  {
    id = "southeast_wind", title = "동남풍 기원", year = 208, who = { "zhugeliang", "zhouyu" },
    cond = { min_year = 195 },
    lines = {
      { who = "zhugeliang", mood = "mystic", text = "한겨울이라도 동남풍 사흘은 빌려 올 수 있사옵니다." },
      { who = "zhouyu",     mood = "shock",  text = "정말로 바람이 바뀌었구나! 전군 화공 준비!" },
    },
    choices = {
      { text = "즉시 화공 개시", effect = { troops = 1000, morale = 8 } },
      { text = "예비 병력 확보", effect = { defi = 5, gold = 300 } },
    },
  },
  {
    id = "huarong_path", title = "화용도의 의리", year = 208, who = { "guanyu", "caocao" },
    cond = { min_year = 196 },
    lines = {
      { who = "caocao", mood = "plead",  text = "장군, 지난날 오관육장의 은혜를 기억하시나요?" },
      { who = "guanyu", mood = "torn",   text = "아아... 군령과 은의 사이에서 마음이 찢어지는구나." },
    },
    choices = {
      { text = "은의를 갚고 놓아준다", effect = { benevolence = 2, romantic = 1 } },
      { text = "군령을 우선한다",       effect = { caution = 1, gold = 500 } },
    },
  },
  {
    id = "hanzhong_war", title = "한중 쟁탈전", year = 219, who = { "huangzhong", "xiahouyuan" },
    cond = { min_year = 196 },
    lines = {
      { who = "huangzhong", mood = "fierce", text = "이 백발의 칼날이 아직 녹슬지 않았음을 보여 주마!" },
      { who = "xiahouyuan", mood = "bold",   text = "빠른 기동으로 정군산의 기선을 잡겠다!" },
    },
    choices = {
      { text = "정군산 고지를 선점한다", effect = { valour = 1, morale = 6 } },
      { text = "군량 보급선을 지킨다",   effect = { farm = 6, caution = 1 } },
    },
  },
  {
    id = "fancheng_flood", title = "번성 수공", year = 219, who = { "guanyu", "yujin" },
    cond = { min_year = 197 },
    lines = {
      { who = "guanyu", mood = "fierce", text = "가을 장마가 거세구나! 둑을 터서 칠군을 잠기게 하라!" },
      { who = "yujin",  mood = "despair", text = "물이 사방에서 차오른다... 더는 버틸 수 없다!" },
    },
    choices = {
      { text = "수공을 밀어붙인다", effect = { troops = 1200, morale = 6 } },
      { text = "투항자를 회유한다", effect = { benevolence = 1, gold = 400 } },
    },
  },
  {
    id = "yiling_fire", title = "이릉의 화염", year = 222, who = { "luxun", "liubei" },
    cond = { min_year = 199 },
    lines = {
      { who = "luxun",  mood = "calm",  text = "연영칠백리라... 숲에 진을 쳤으니 불 하나면 족하겠구나." },
      { who = "liubei", mood = "regret", text = "분노에 눈이 멀어 지형을 살피지 못했도다..." },
    },
    choices = {
      { text = "냉정히 진영을 물린다", effect = { caution = 1, defi = 6 } },
      { text = "결사 항전으로 버틴다", effect = { valour = 1, morale = 4 } },
    },
  },
  {
    id = "seven_captures", title = "칠종칠금", year = 225, who = { "zhugeliang", "menghuo" },
    cond = { min_year = 200 },
    lines = {
      { who = "menghuo",    mood = "defiant", text = "이번에도 잡혔지만 마음으로 진 것은 아니다!" },
      { who = "zhugeliang", mood = "gentle",  text = "일곱 번 잡고 일곱 번 놓아주는 것이 진정한 평정이니라." },
      { who = "menghuo",    mood = "humbled", text = "이제 다시는 반역하지 않겠습니다!" },
    },
    choices = {
      { text = "관대히 다스려 귀순시킨다", effect = { benevolence = 2, legitimacy = 5 } },
      { text = "강하게 통제한다",           effect = { troops = 800, gold = 300 } },
    },
  },
  {
    id = "chushibiao", title = "출사표", year = 227, who = { "zhugeliang", "liushan" },
    cond = { min_year = 202 },
    lines = {
      { who = "zhugeliang", mood = "solemn", text = "신이 몸을 바쳐 한실의 중흥을 도모할 때이옵니다." },
      { who = "liushan",    mood = "quiet",  text = "상부께서 모든 것을 맡아 주시니 고마울 따름이오." },
    },
    choices = {
      { text = "북벌을 결연히 출진한다", effect = { morale = 10, legitimacy = 4 } },
      { text = "국력을 먼저 비축한다",   effect = { farm = 8, trade = 6 } },
    },
  },
  {
    id = "jieting_mistake", title = "읍참마속", year = 228, who = { "zhugeliang", "masu" },
    cond = { min_year = 200 },
    lines = {
      { who = "masu",       mood = "regret", text = "병법을 글로만 읽고 산 위에 진을 친 죄를 달게 받겠습니다." },
      { who = "zhugeliang", mood = "tears",  text = "법이 바로 서지 않으면 군을 이끌 수 없다. 눈물을 머금고 명을 내리노라." },
    },
    choices = {
      { text = "군율을 엄히 세운다",   effect = { caution = 2, loyal = 6 } },
      { text = "공과를 따져 감형한다", effect = { benevolence = 1, morale = -2 } },
    },
  },
  {
    id = "gaoping_coup", title = "고평릉의 변", year = 249, who = { "simayi", "caoshuang" },
    cond = { min_year = 204 },
    lines = {
      { who = "simayi",    mood = "cold",  text = "수십 년을 기다린 검을 오늘에야 뽑는다." },
      { who = "caoshuang", mood = "panic", text = "아아, 사마의가 병을 핑계로 나를 속였구나!" },
    },
    choices = {
      { text = "권력을 장악한다",     effect = { ambition = 2, gold = 700 } },
      { text = "조정의 안정을 꾀한다", effect = { legitimacy = 5, caution = 1 } },
    },
  },
  {
    id = "womens_robe", title = "사마의 여장 조롱", year = 234, who = { "zhugeliang", "simayi" },
    cond = { min_year = 202 },
    lines = {
      { who = "zhugeliang", mood = "wry",   text = "계속 성 안에서 나오지 않으니 부인의 옷을 선물하겠소." },
      { who = "simayi",     mood = "smile", text = "허허, 화를 참는 것도 훌륭한 병법이지." },
    },
    choices = {
      { text = "침착히 지구전을 이어간다", effect = { caution = 2, farm = 5 } },
      { text = "부하들의 사기를 추스른다", effect = { morale = 6 } },
    },
  },
  {
    id = "cao_hair", title = "조조의 할수", year = 198, who = { "caocao", "guojia" },
    cond = { min_year = 190 },
    lines = {
      { who = "caocao", mood = "strict", text = "내 말이 밭을 밟았으니, 법대로 내 머리카락을 잘라 죄를 묻겠다." },
      { who = "guojia", mood = "admire", text = "스스로 법을 지키시니 전군의 기강이 하늘을 찌릅니다." },
    },
    choices = {
      { text = "군율을 강화한다", effect = { morale = 8, legitimacy = 3 } },
      { text = "백성에게 배상한다", effect = { benevolence = 2, gold = -200 } },
    },
  },
  {
    id = "seven_steps", title = "칠보시", year = 220, who = { "caopi", "caozhi" },
    cond = { min_year = 198 },
    lines = {
      { who = "caopi",  mood = "stern", text = "일곱 걸음 안에 시를 짓지 못하면 용서치 않겠다!" },
      { who = "caozhi", mood = "tears", text = "콩을 삶는데 콩대궁을 태우니... 본래 한 뿌리에서 났거늘." },
    },
    choices = {
      { text = "형제의 정을 살린다", effect = { benevolence = 2, romantic = 1 } },
      { text = "왕권의 위엄을 세운다", effect = { ambition = 1, legitimacy = 3 } },
    },
  },
  {
    id = "sunce_last", title = "손책의 유언", year = 200, who = { "sunce", "sunquan" },
    cond = { min_year = 194 },
    lines = {
      { who = "sunce",   mood = "weak",   text = "밖의 일은 주유에게, 안의 일은 장소에게 물어 강동을 지켜라." },
      { who = "sunquan", mood = "solemn", text = "형님의 유지를 받들어 반드시 강동을 지키겠습니다!" },
    },
    choices = {
      { text = "인재 등용을 우선한다", effect = { loyal = 10, trade = 5 } },
      { text = "수군 확장을 서두른다", effect = { troops = 1000 } },
    },
  },
  {
    id = "zhouyu_sigh", title = "주유의 탄식", year = 210, who = { "zhouyu", "lusu" },
    cond = { min_year = 196 },
    lines = {
      { who = "zhouyu", mood = "sigh",   text = "하늘이 주유를 낳고, 어찌 또 제갈량을 낳았단 말이오!" },
      { who = "lusu",   mood = "gentle", text = "천하를 위해 큰 뜻을 놓지 마시오, 공근." },
    },
    choices = {
      { text = "동맹을 굳건히 한다", effect = { legitimacy = 4, benevolence = 1 } },
      { text = "강동의 실리를 챙긴다", effect = { gold = 400, cunning = 1 } },
    },
  },
  {
    id = "xu_shu_part", title = "서서의 이별", year = 207, who = { "xushu", "liubei" },
    cond = { min_year = 193 },
    lines = {
      { who = "xushu",  mood = "sad",    text = "어머니가 잡혀 계시니 떠납니다만, 와룡 제갈량을 천거하겠습니다." },
      { who = "liubei", mood = "moved",  text = "효심 깊은 그대를 어찌 막겠소. 부디 무사하시오." },
    },
    choices = {
      { text = "천거를 감사히 받는다", effect = { caution = 1, legitimacy = 3 } },
      { text = "전송을 성대히 연다",   effect = { benevolence = 2, romantic = 1 } },
    },
  },
  {
    id = "jiangwei_heir", title = "강유의 계승", year = 234, who = { "zhugeliang", "jiangwei" },
    cond = { min_year = 202 },
    lines = {
      { who = "zhugeliang", mood = "solemn", text = "내 평생 익힌 병서 스물네 편을 그대에게 전하노라." },
      { who = "jiangwei",   mood = "proud",  text = "승상의 뜻을 이어 반드시 한실을 회복하겠습니다!" },
    },
    choices = {
      { text = "병법을 전수해 키운다", effect = { cunning = 1, morale = 6 } },
      { text = "군세를 맡겨 단련한다", effect = { troops = 900, valour = 1 } },
    },
  },
  -- v0.9.2 expanded famous scenes (33..62 -> total 62 scenes)
  {
    id = "yellow_turban_rise", title = "황건의 봉기", year = 184, who = { "zhangjiao", "liubei" },
    cond = { min_year = 184, max_year = 192 },
    lines = {
      { who = "zhangjiao", mood = "wild", text = "창천은 이미 죽었으니 황천이 서야 할 때다!" },
      { who = "liubei", mood = "solemn", text = "난세에 고통받는 백성들을 두고 볼 수만은 없소." },
    },
    choices = {
      { text = "의병을 일으켜 질서를 세운다", effect = { troops = 1000, legitimacy = 3 } },
      { text = "피난민을 구휼하며 민심을 얻는다", effect = { benevolence = 1, morale = 6 } },
    },
  },
  {
    id = "ten_attendants", title = "십상시의 난", year = 189, who = { "dongzhuo", "yuanshao" },
    cond = { min_year = 189, max_year = 193 },
    lines = {
      { who = "yuanshao", mood = "angry", text = "환관들의 전횡을 끝내지 않으면 한실이 무너진다!" },
      { who = "dongzhuo", mood = "grin", text = "어리석은 자들이 다투는 사이, 천자는 내 손에 들어오겠구나." },
    },
    choices = {
      { text = "궁성의 병권을 장악한다", effect = { ambition = 1, troops = 800 } },
      { text = "조정의 문신들을 규합한다", effect = { legitimacy = 4, gold = 300 } },
    },
  },
  {
    id = "coalition_oath", title = "반동탁 연합", year = 190, who = { "yuanshao", "caocao" },
    cond = { min_year = 189, max_year = 196 },
    lines = {
      { who = "yuanshao", mood = "proud", text = "십팔로 제후들이여, 한실을 구하기 위해 칼을 들어라!" },
      { who = "caocao", mood = "sharp", text = "맹세만 요란하고 앞장서는 자가 없구나. 내가 먼저 치겠다!" },
    },
    choices = {
      { text = "연합군의 깃발 아래 결속한다", effect = { legitimacy = 4, morale = 5 } },
      { text = "독자적으로 군사를 기동한다", effect = { ambition = 1, troops = 700 } },
    },
  },
  {
    id = "hulao_san_ying", title = "토원삼영 — 호뢰관", year = 190, who = { "guanyu", "lubu" },
    cond = { min_year = 189, max_year = 198, city_owner = "luoyang" },
    lines = {
      { who = "guanyu", mood = "fierce", text = "네놈의 방천화극이 내 청룡언월도를 감당할 수 있겠느냐!" },
      { who = "lubu", mood = "bold", text = "오랜만에 제법 버틸 만한 상대를 만났구나!" },
    },
    choices = {
      { text = "형제와 합공해 기세를 꺾는다", effect = { valour = 1, morale = 7 } },
      { text = "수비 진형을 다져 지구전으로 간다", effect = { defi = 6, caution = 1 } },
    },
  },
  {
    id = "imperial_seal", title = "옥새 발견", year = 191, who = { "sunjian", "yuanshu" },
    cond = { min_year = 189, max_year = 199 },
    lines = {
      { who = "sunjian", mood = "shock", text = "우물 속에서 빛나는 이 물건... 전국옥새가 아닌가!" },
      { who = "yuanshu", mood = "greedy", text = "그 옥새만 손에 넣으면 하늘의 뜻이 내게 온 것이다!" },
    },
    choices = {
      { text = "옥새를 품고 강동으로 돌아간다", effect = { legitimacy = 6, ambition = 1 } },
      { text = "비밀에 부치고 실력을 기른다", effect = { caution = 1, gold = 500 } },
    },
  },
  {
    id = "baimen_tower", title = "백문산 최후", year = 198, who = { "lubu", "caocao" },
    cond = { min_year = 193, max_year = 205 },
    lines = {
      { who = "lubu", mood = "plead", text = "공께서 보병을 맡으시고 내게 기병을 주시면 천하를 얻으실 것이오!" },
      { who = "caocao", mood = "cold", text = "정원과 동탁을 잊으라 하느냐? 여포를 믿을 수는 없다." },
    },
    choices = {
      { text = "단호히 화근을 끊는다", effect = { caution = 1, legitimacy = 3 } },
      { text = "재주를 아껴 회유를 시도한다", effect = { romantic = 1, gold = -200 } },
    },
  },
  {
    id = "wangyun_banquet", title = "연환의 연회", year = 192, who = { "diaochan", "dongzhuo" },
    cond = { min_year = 189, max_year = 196 },
    lines = {
      { who = "diaochan", mood = "soft", text = "승상께서 이 가무 한 가락에 시름을 잊으시기를 바랍니다." },
      { who = "dongzhuo", mood = "laugh", text = "허허, 천하의 미인과 술이 모두 내 것인데 무엇이 두려우랴!" },
    },
    choices = {
      { text = "내부의 균열을 깊이 파고든다", effect = { cunning = 1, gold = 400 } },
      { text = "측근의 경계를 강화한다", effect = { caution = 1, defi = 5 } },
    },
  },
  {
    id = "xuzhou_yield", title = "서주 양보", year = 194, who = { "taoqian", "liubei" },
    cond = { min_year = 190, max_year = 200 },
    lines = {
      { who = "taoqian", mood = "weak", text = "늙은 몸으로는 백성을 지킬 수 없소. 현덕 공께서 서주를 맡아 주시오." },
      { who = "liubei", mood = "humble", text = "어찌 병든 어른의 땅을 쉽게 받겠습니까? 사양하겠습니다." },
    },
    choices = {
      { text = "백성을 위해 서주를 인수한다", effect = { legitimacy = 5, farm = 6 } },
      { text = "먼저 구원군으로 의리를 보인다", effect = { benevolence = 1, morale = 6 } },
    },
  },
  {
    id = "wancheng_ambush", title = "완성의 야습", year = 197, who = { "caocao", "jiaxu" },
    cond = { min_year = 192, max_year = 206 },
    lines = {
      { who = "jiaxu", mood = "calm", text = "방심한 밤을 노려 불을 지르면 천하의 조조도 발이 묶입니다." },
      { who = "caocao", mood = "shock", text = "전위가 끝까지 성문을 지켰구나... 살아남은 것이 다행이다!" },
    },
    choices = {
      { text = "호위대와 기강을 재정비한다", effect = { caution = 1, defi = 6 } },
      { text = "곧장 반격의 병력을 모은다", effect = { troops = 900, valour = 1 } },
    },
  },
  {
    id = "baima_yanzhou", title = "백마·연진의 기병", year = 200, who = { "guanyu", "yuanshao" },
    cond = { min_year = 193, max_year = 208 },
    lines = {
      { who = "yuanshao", mood = "arrogant", text = "안량과 문추가 앞장서니 누가 그 칼끝을 막을 수 있겠느냐!" },
      { who = "guanyu", mood = "calm", text = "붉은 말 한 필과 언월도 하나면 충분하오." },
    },
    choices = {
      { text = "기습 돌파로 적장을 꺾는다", effect = { valour = 1, morale = 8 } },
      { text = "보병 방진을 굳건히 유지한다", effect = { defi = 6, caution = 1 } },
    },
  },
  {
    id = "wuchao_raid", title = "오소 군량 기습", year = 200, who = { "caocao", "zhanghe" },
    cond = { min_year = 194, max_year = 208 },
    lines = {
      { who = "caocao", mood = "sharp", text = "군량 없는 대군은 모래성일 뿐이다. 오소에 불을 놓아라!" },
      { who = "zhanghe", mood = "sigh", text = "원소의 귀가 열려 있었더라면 이런 패배는 없었을 텐데..." },
    },
    choices = {
      { text = "전리품 군량을 거두어 들인다", effect = { gold = 700, farm = 5 } },
      { text = "투항한 명장을 예우해 받아들인다", effect = { loyal = 8, benevolence = 1 } },
    },
  },
  {
    id = "guochao_clash", title = "과초쟁패", year = 199, who = { "caocao", "sunce" },
    cond = { min_year = 193, max_year = 206 },
    lines = {
      { who = "sunce", mood = "fierce", text = "허창이 비어 있는 지금이야말로 북상할 절호의 기회다!" },
      { who = "caocao", mood = "calm", text = "사자의 아들 손책이 제법이군. 강동의 기세가 매섭다." },
    },
    choices = {
      { text = "국경 수비를 한층 강화한다", effect = { defi = 8, caution = 1 } },
      { text = "외교로 강동과의 긴장을 늦춘다", effect = { gold = 300, legitimacy = 2 } },
    },
  },
  {
    id = "bowang_fire", title = "박망파의 첫 불길", year = 202, who = { "zhugeliang", "xiahoudun" },
    cond = { min_year = 195, max_year = 212 },
    lines = {
      { who = "zhugeliang", mood = "calm", text = "협곡에 유인한 뒤 불을 놓으면 초전의 위엄이 설 것입니다." },
      { who = "xiahoudun", mood = "furious", text = "숲과 풀이 온통 불바다구나! 아군을 서둘러 빼라!" },
    },
    choices = {
      { text = "협곡 화공을 성공시킨다", effect = { morale = 8, cunning = 1 } },
      { text = "퇴로를 지키며 피해를 줄인다", effect = { defi = 5, troops = 500 } },
    },
  },
  {
    id = "xinye_retreat", title = "신야의 민심", year = 208, who = { "liubei", "zhaoyun" },
    cond = { min_year = 196, max_year = 212 },
    lines = {
      { who = "liubei", mood = "warm", text = "백성들이 스스로 따라나섰으니 어찌 그들을 버리고 가겠소!" },
      { who = "zhaoyun", mood = "loyal", text = "하루 십 리를 가더라도 끝까지 백성과 함께 지키겠습니다." },
    },
    choices = {
      { text = "백성과 끝까지 동행한다", effect = { benevolence = 2, legitimacy = 5 } },
      { text = "기동 부대를 먼저 보낸다", effect = { troops = 700, caution = 1 } },
    },
  },
  {
    id = "chibi_fire", title = "적벽 화공", year = 208, who = { "zhouyu", "caocao" },
    cond = { min_year = 196, max_year = 215 },
    lines = {
      { who = "zhouyu", mood = "fierce", text = "쇠사슬로 엮은 전선들이여, 오늘 밤 장강의 불꽃 속에 잠겨라!" },
      { who = "caocao", mood = "shock", text = "북풍이 아니라 동남풍이라니! 배들이 모두 타오르는구나!" },
    },
    choices = {
      { text = "연환선을 추격해 대승을 거둔다", effect = { morale = 10, gold = 500 } },
      { text = "형주 요충지를 먼저 확보한다", effect = { farm = 6, trade = 6 } },
    },
  },
  {
    id = "jingzhou_contest", title = "형주 공방전", year = 209, who = { "zhouyu", "caoren" },
    cond = { min_year = 196, max_year = 220 },
    lines = {
      { who = "caoren", mood = "firm", text = "남군의 성문 하나라도 쉽게 내어 줄 수는 없다!" },
      { who = "zhouyu", mood = "sharp", text = "형주를 쥐는 자가 천하의 허리를 끊는 법이다." },
    },
    choices = {
      { text = "성벽을 집중 포위한다", effect = { troops = 800, valour = 1 } },
      { text = "보급로를 차단해 말린다", effect = { trade = 5, cunning = 1 } },
    },
  },
  {
    id = "single_blade", title = "단도부회", year = 215, who = { "guanyu", "lusu" },
    cond = { min_year = 198, max_year = 222 },
    lines = {
      { who = "lusu", mood = "nervous", text = "형주의 세 군은 이제 약속대로 돌려주셔야 할 때입니다." },
      { who = "guanyu", mood = "bold", text = "칼 한 자루만 들고 온 이 자리에서 대업을 논하자!" },
    },
    choices = {
      { text = "기세로 담판을 주도한다", effect = { valour = 1, morale = 6 } },
      { text = "동맹 유지를 위해 양보한다", effect = { legitimacy = 3, gold = 400 } },
    },
  },
  {
    id = "tong_pass", title = "동관의 추격", year = 211, who = { "machao", "caocao" },
    cond = { min_year = 196, max_year = 220 },
    lines = {
      { who = "machao", mood = "furious", text = "붉은 포의를 입은 자가 조조다! 놓치지 마라!" },
      { who = "caocao", mood = "panic", text = "수염을 자르고 갑옷을 벗어서라도 포위망을 뚫어라!" },
    },
    choices = {
      { text = "서량 기병의 기세로 밀어붙인다", effect = { troops = 900, valour = 1 } },
      { text = "이간계로 적의 균열을 만든다", effect = { cunning = 1, gold = 300 } },
    },
  },
  {
    id = "hefei_night", title = "합비의 팔백 기병", year = 215, who = { "zhangliao", "sunquan" },
    cond = { min_year = 198, max_year = 226 },
    lines = {
      { who = "zhangliao", mood = "fierce", text = "동트기 전에 적의 본진을 쳐서 십만 대군의 기를 꺾는다!" },
      { who = "sunquan", mood = "shock", text = "장료의 기세가 번개 같구나! 소요진을 서둘러 건너라!" },
    },
    choices = {
      { text = "적진을 정면 돌파한다", effect = { morale = 10, valour = 1 } },
      { text = "교량과 성채를 단단히 지킨다", effect = { defi = 8 } },
    },
  },
  {
    id = "luocheng_fall", title = "낙봉파의 별", year = 214, who = { "pangtong", "liubei" },
    cond = { min_year = 197, max_year = 220 },
    lines = {
      { who = "pangtong", mood = "calm", text = "지름길을 택해 단번에 성도로 향할 수 있사옵니다." },
      { who = "liubei", mood = "worried", text = "이 길이 너무 좁아 매복이 염려되오, 봉추." },
    },
    choices = {
      { text = "정찰을 앞세워 신중히 진군한다", effect = { caution = 1, defi = 5 } },
      { text = "기동력을 살려 단번에 돌파한다", effect = { troops = 800, morale = 4 } },
    },
  },
  {
    id = "yi_zhou_entry", title = "익주 평정", year = 214, who = { "liubei", "fazheng" },
    cond = { min_year = 198, max_year = 225 },
    lines = {
      { who = "fazheng", mood = "sharp", text = "천부의 땅 익주는 험하고 비옥하니 왕업의 터전이 될 것입니다." },
      { who = "liubei", mood = "solemn", text = "백성의 피해를 최소화하고 공정한 법령을 세우라." },
    },
    choices = {
      { text = "농정과 상업을 크게 진흥한다", effect = { farm = 8, trade = 8 } },
      { text = "험준한 관문을 먼저 보강한다", effect = { defi = 8, legitimacy = 3 } },
    },
  },
  {
    id = "white_coat_river", title = "백의도강", year = 219, who = { "lvmeng", "guanyu" },
    cond = { min_year = 199, max_year = 225 },
    lines = {
      { who = "lvmeng", mood = "calm", text = "상인의 흰옷을 입고 강을 건너면 봉화대조차 눈치채지 못하리라." },
      { who = "guanyu", mood = "shock", text = "등 뒤의 형주가... 어찌 이리 쉽게 흔들렸단 말이냐!" },
    },
    choices = {
      { text = "은밀히 거점을 접수한다", effect = { cunning = 1, gold = 500 } },
      { text = "민심을 달래어 질서를 잡는다", effect = { benevolence = 1, morale = 6 } },
    },
  },
  {
    id = "bloody_escape", title = "첩혈수자 — 맥성의 최후", year = 219, who = { "guanyu", "guanping" },
    cond = { min_year = 200, max_year = 226 },
    lines = {
      { who = "guanping", mood = "resolute", text = "아버님, 마지막 한 순간까지 곁에서 길을 열겠습니다!" },
      { who = "guanyu", mood = "solemn", text = "피가 갑옷을 적셔도 이 관우의 의리만은 꺾이지 않으리라." },
    },
    choices = {
      { text = "결사 항전으로 명예를 지킨다", effect = { loyal = 10, morale = 6 } },
      { text = "후일을 도모해 병력을 보존한다", effect = { caution = 1, troops = 600 } },
    },
  },
  {
    id = "five_tigers", title = "오장출세 — 오호대장군", year = 219, who = { "liubei", "huangzhong" },
    cond = { min_year = 200, max_year = 228 },
    lines = {
      { who = "liubei", mood = "proud", text = "관우·장비·조운·마초·황충, 다섯 기둥이 한실의 방패요!" },
      { who = "huangzhong", mood = "moved", text = "이 늙은 신하에게까지 큰 영예를 주시니 목숨으로 갚겠사옵니다." },
    },
    choices = {
      { text = "오호장의 위엄을 천하에 알린다", effect = { legitimacy = 6, morale = 8 } },
      { text = "군량과 무기를 넉넉히 포상한다", effect = { loyal = 8, gold = -200 } },
    },
  },
  {
    id = "yiling_campaign", title = "이릉 출병", year = 221, who = { "liubei", "zhaoyun" },
    cond = { min_year = 200, max_year = 228 },
    lines = {
      { who = "liubei", mood = "furious", text = "의형제의 원수를 갚지 못한다면 이 제위가 무슨 소용인가!" },
      { who = "zhaoyun", mood = "worried", text = "국적은 위나라요 오나라가 아닙니다. 부디 냉정해지십시오!" },
    },
    choices = {
      { text = "결연히 동오 원정에 나선다", effect = { troops = 1000, morale = 5 } },
      { text = "간언을 받아들여 내실을 다진다", effect = { caution = 1, farm = 6 } },
    },
  },
  {
    id = "guling_marsh", title = "고릉의 대치", year = 228, who = { "zhanghe", "jiangwei" },
    cond = { min_year = 202, max_year = 238 },
    lines = {
      { who = "zhanghe", mood = "calm", text = "험준한 산골짜기마다 매복의 냄새가 짙게 배어 있구나." },
      { who = "jiangwei", mood = "sharp", text = "적의 노장에게 한 치의 틈도 보여서는 안 된다." },
    },
    choices = {
      { text = "지형을 활용해 정교하게 포위한다", effect = { cunning = 1, defi = 6 } },
      { text = "기동전으로 측면의 허점을 친다", effect = { valour = 1, troops = 600 } },
    },
  },
  {
    id = "wooden_ox", title = "목우유마의 보급", year = 231, who = { "zhugeliang", "jiangwei" },
    cond = { min_year = 203, max_year = 240 },
    lines = {
      { who = "zhugeliang", mood = "calm", text = "산길이 험해도 목우와 유마가 있으면 군량이 끊기지 않습니다." },
      { who = "jiangwei", mood = "admire", text = "승상의 지혜는 병법뿐 아니라 기물에서도 끝이 없군요!" },
    },
    choices = {
      { text = "보급 체계를 혁신한다", effect = { farm = 8, trade = 6 } },
      { text = "아낀 힘으로 병력을 확충한다", effect = { troops = 800 } },
    },
  },
  {
    id = "wuzhang_autumn", title = "오장원의 가을바람", year = 234, who = { "zhugeliang", "simayi" },
    cond = { min_year = 204, max_year = 245 },
    lines = {
      { who = "zhugeliang", mood = "solemn", text = "별빛이 흔들리나, 내가 쓰러진 뒤에도 이 진영은 무너지지 않으리라." },
      { who = "simayi", mood = "awe", text = "죽은 공명이 산 중달을 쫓아내는구나... 과연 천하의 기재다!" },
    },
    choices = {
      { text = "질서 정연한 철수를 완성한다", effect = { caution = 2, morale = 6 } },
      { text = "마지막 위세로 적을 압박한다", effect = { legitimacy = 4, defi = 6 } },
    },
  },
  {
    id = "jin_sword_pass", title = "검각의 수비", year = 263, who = { "jiangwei", "dengai" },
    cond = { min_year = 205, max_year = 265 },
    lines = {
      { who = "jiangwei", mood = "firm", text = "한 사람이 지키면 만 명이 못 뚫는 검각이 여기 있다!" },
      { who = "dengai", mood = "bold", text = "정면이 막혔다면 험한 음평의 절벽을 타고 내려가리라!" },
    },
    choices = {
      { text = "정면 요새를 철통같이 방어한다", effect = { defi = 10 } },
      { text = "우회로를 대비해 예비대를 둔다", effect = { caution = 1, troops = 700 } },
    },
  },
  {
    id = "three_kingdoms_dawn", title = "삼국정립의 여명", year = 220, who = { "caopi", "sunquan" },
    cond = { min_year = 200, max_year = 250 },
    lines = {
      { who = "caopi", mood = "proud", text = "한실의 시대는 저물고 이제 새로운 질서가 열렸다." },
      { who = "sunquan", mood = "calm", text = "장강을 사이에 둔 균형 속에서 강동의 길을 묵묵히 걸어가겠소." },
    },
    choices = {
      { text = "국가를 정비하고 정통성을 높인다", effect = { legitimacy = 8, trade = 5 } },
      { text = "천하 통일의 군비를 준비한다", effect = { troops = 1000, morale = 5 } },
    },
  },

}

-- Per-character unique context lines (10+ lines each for top 12 famous officers).
-- Contexts: farm, trade, recruit, fortify, search, battle, idle, silent_override
M.CHAR_LINES = {
  caocao = {
    farm    = { "백성이 배불러야 군사가 강해진다. 둔전에 힘쓰라.", "곡창을 채우는 자가 천하를 쥔다." },
    trade   = { "상인을 끌어모아 물자를 유통하라.", "금과 비단이 넉넉하면 인재가 저절로 모인다." },
    recruit = { "천하의 영웅이여, 이 조맹덕의 깃발 아래 모여라!", "병사의 눈빛이 살아 있어야 승리가 온다." },
    fortify = { "적의 허점을 노리되, 우리의 성벽은 빈틈없이 세워라.", "단단한 성채 위에서 비로소 계책이 꽃핀다." },
    search  = { "재주만 있다면 허물쯤은 묻지 않으리라!", "초야에 묻힌 보석을 놓치지 마라." },
    battle  = { "전군이여, 내가 앞장선다! 기세를 잃지 마라!", "임기응변이 곧 승리의 열쇠다." },
    idle    = { "올해의 수확이 심상치 않구나. 장부를 다시 살펴라.", "영웅은 때를 기다리지 않고 때를 만든다." },
  },
  liubei = {
    farm    = { "백성의 땀방울을 귀하게 여기고 밭을 돌보시오.", "풍년이 들어야 모두가 웃을 수 있소." },
    trade   = { "공정한 장터를 열어야 민심이 모이오.", "백성의 살림이 펴야 나라도 바로 서는 법이오." },
    recruit = { "억지로 끌지 말고, 의리를 듣고 자원하게 하시오.", "한 사람 한 사람이 귀한 형제들이오." },
    fortify = { "성을 쌓아 백성이 밤에 편히 잠들게 하시오.", "지킬 줄 알아야 나아갈 수도 있소." },
    search  = { "덕과 재주를 겸비한 선비를 정중히 모시오.", "세 번이라도 찾아갈 마음이 있어야 인재를 얻소." },
    battle  = { "백성을 해치지 않도록 군율을 엄히 하시오!", "뜻이 바르면 하늘도 우리를 도울 것이오." },
    idle    = { "전하, 아니 주공이라 불러 주셔도 되오. 편히 말하시오.", "인덕이야말로 가장 강한 성벽이라오." },
  },
  zhugeliang = {
    farm    = { "농사를 게을리하면 천하의 명장도 군을 움직이지 못합니다.", "수리 시설을 손보면 수확이 배로 늘 것입니다." },
    trade   = { "물길과 도로를 열면 세금이 절로 쌓이옵니다.", "절약과 교역이 장기전의 뿌리입니다." },
    recruit = { "병사의 수보다 훈련과 규율이 우선이옵니다.", "민심이 따른 뒤에 병사를 모으십시오." },
    fortify = { "지형의 이점을 살려 성벽을 보강하겠습니다.", "한 치의 틈도 적에게 허락하지 마십시오." },
    search  = { "조용히 책을 읽는 선비 중에 큰 그릇이 많습니다.", "주공의 덕망을 전하면 현자가 응답할 것입니다." },
    battle  = { "계책은 이미 서 있사옵니다. 명만 내리십시오.", "적을 알고 나를 알면 백 번 싸워도 위태롭지 않습니다." },
    idle    = { "하늘의 기운이 심상치 않습니다. 대비를 서두르십시오.", "신중함 한 줌이 천 명의 군사와 맞먹습니다." },
  },
  guanyu = {
    farm    = { "군사를 쉬게 하고 둔전을 돌보는 것도 장수의 도리요.", "곡식이 넉넉하면 먼 길도 두렵지 않소." },
    trade   = { "관우의 이름이 걸린 장터에서 속임수는 용납 못 하오.", "재물은 의를 행하는 수단일 뿐이오." },
    recruit = { "뜻 있는 사내라면 청룡언월도 아래로 오라!", "기백이 서 있는 자들만 엄선하겠소." },
    fortify = { "이 관운장이 지키는 성문은 아무도 넘지 못하오.", "돌 하나도 단단히 쌓아 올리라!" },
    search  = { "충의의 선비라면 내가 직접 맞아들이겠소.", "이름난 영웅이 어딘가 숨어 있을 것이오." },
    battle  = { "적장의 목을 취해 돌아오는 데 한 잔 술이 식기도 전이오!", "의를 저버린 자에게 자비는 없소!" },
    idle    = { "형님의 안부가 궁금하구나...", "봄가을의 뜻은 춘추에 다 담겨 있소." },
  },
  zhangfei = {
    farm    = { "으음, 괭이질보다는 창 휘두르기가 낫다만 해 보지!", "쌀이 있어야 술도 빚고 싸움도 하지!" },
    trade   = { "바가지 씌우는 놈 있으면 내 장팔사모로 혼내 주마!", "돈 계산은 복잡하지만 힘껏 돕겠소!" },
    recruit = { "사내대장부라면 나 장비와 함께 한판 붙어 보자!", "겁쟁이는 꺼지고 용감한 놈만 남아라!" },
    fortify = { "성을 쌓아? 그냥 쳐들어가면 안 되나? 알았소, 쌓지!", "내 함성 하나면 적군이 성 밖으로 도망칠 것이오!" },
    search  = { "어디 쓸 만한 호걸 없나? 술 한잔 사 주지!", "말만 번지르르한 놈은 거들떠보지도 마시오!" },
    battle  = { "장비 왔다! 덤빌 놈 있으면 다 나와라!", "장판교의 기세를 다시 보여 주마!" },
    idle    = { "크으, 좋은 술 한 통만 있으면 천하가 내 것인데!", "오늘도 싸움 없나? 몸이 근질근질하구나!" },
  },
  zhaoyun = {
    farm    = { "백성이 안심하고 농사짓도록 주변을 순찰하겠습니다.", "넉넉한 식량이 장병의 생명을 지킵니다." },
    trade   = { "상로의 치안을 굳게 지켜 교역을 돕겠습니다.", "부정한 거래는 엄단하겠습니다." },
    recruit = { "절도 있고 충성스러운 병사를 길러 내겠습니다.", "장병을 아끼면 장병도 목숨을 바칩니다." },
    fortify = { "성벽과 망루를 꼼꼼히 점검하겠습니다.", "빈틈없는 수비가 승리의 시작입니다." },
    search  = { "조용히 실력을 닦는 인재를 찾아보겠습니다.", "예의를 갖추어 청하면 뜻을 열 것입니다." },
    battle  = { "상산의 조자룡이 길을 엽니다! 뒤를 따르십시오!", "주공께서 명하신 곳이라면 어디든 뚫고 가겠습니다." },
    idle    = { "갑옷의 끈을 다시 조이며 오늘도 대비하겠습니다.", "평온할수록 칼을 갈아야 합니다." },
  },
  sunquan = {
    farm    = { "강동의 옥토를 가꾸어 국력을 기르시오.", "수해를 막고 제방을 튼튼히 하시오." },
    trade   = { "강을 따라 배를 띄우니 교역이 곧 강동의 힘이라오.", "남방의 물산을 널리 유통하시오." },
    recruit = { "강동의 젊은이들이여, 조상의 터전을 함께 지키자!", "수군과 육군의 균형을 맞추시오." },
    fortify = { "장강의 물결 위에 철옹성을 세우시오.", "방비를 굳혀야 외교에서도 밀리지 않소." },
    search  = { "출신에 구애받지 말고 재주 있는 자를 등용하시오.", "주유와 노숙 같은 기둥이 더 필요하오." },
    battle  = { "강동의 사내들아, 물러설 곳은 없다!", "냉정하게 판세를 읽고 한 번에 베어라." },
    idle    = { "형님이라면 이 국면에서 어떻게 하셨을까...", "인내하는 자가 결국 강동의 주인으로 남소." },
  },
  zhouyu = {
    farm    = { "군량이 든든해야 수군도 먼 물길을 타는 법이지.", "질서 있게 배분하여 낭비를 막아라." },
    trade   = { "강동의 상선이 오가는 길마다 번영이 깃들리라.", "음악처럼 조화로운 재정이 가장 아름답소." },
    recruit = { "수전에 능한 정예를 뽑아 밤낮으로 조련하라.", "기율이 선 군대가 백만 대군을 부순다." },
    fortify = { "강가의 진지와 수채를 더욱 견고히 다지라.", "적의 화살이 닿지 않게 각도를 재어 쌓아라." },
    search  = { "시와 병법을 함께 아는 풍류객이 있으면 좋겠군.", "그대의 눈빛에서 남다른 재주를 보았소." },
    battle  = { "불길이 장강을 붉게 물들이는 장관을 보여 주지!", "악보처럼 정교하게 전황을 지휘하겠다." },
    idle    = { "가야금 줄 하나가 어긋나도 귀에 거슬리는 법이지.", "공명과의 지혜 겨루기가 기다려지는군." },
  },
  simayi = {
    farm    = { "곡식을 쌓는 일만큼 확실한 승리는 없소.", "눈앞의 전공보다 십 년 뒤의 양식을 보시오." },
    trade   = { "재물을 모아 두면 때가 왔을 때 칼보다 무서운 힘이 되오.", "조용히 곳간을 채우라." },
    recruit = { "서두르지 말고 충직하고 끈기 있는 자를 뽑으라.", "지칠 줄 모르는 군사가 최후의 승자다." },
    fortify = { "싸우지 않고 이기는 가장 좋은 방법은 높은 성벽이오.", "적이 스스로 지쳐 물러나게 만들어라." },
    search  = { "드러나지 않게 움직이는 재사를 눈여겨보라.", "지혜로운 자는 큰 소리를 내지 않는 법이다." },
    battle  = { "기다려라. 적의 빈틈은 반드시 열린다.", "서두르는 자는 언제나 먼저 쓰러지는 법." },
    idle    = { "허허, 세상은 결국 오래 버티는 자의 것이지.", "지금은 칼을 칼집 속에 깊이 숨길 때다." },
  },
  lubu = {
    farm    = { "흥, 내게 밭일을 시키다니. 빨리 끝내고 돌아가지.", "말 먹일 꼴만 넉넉하면 된다." },
    trade   = { "황금이면 적토마를 더 잘 꾸밀 수 있겠군.", "장사꾼들의 잔꾀는 싫지만 물자는 필요하지." },
    recruit = { "나 여봉선을 따를 용사들은 앞으로 나와라!", "약한 놈은 필요 없다. 정예만 모아라." },
    fortify = { "성벽 따위 없어도 내가 앞에 서면 그만 아닌가!", "알았다, 성문쯤은 보강해 두지." },
    search  = { "나와 겨뤄 버틸 만한 사내가 있다면 데려와라.", "초선만 곁에 있다면 두려울 게 없다." },
    battle  = { "적토마여 달려라! 방천화극이 피를 부른다!", "감히 내 앞에서 무용을 논하느냐!" },
    idle    = { "천하에 나보다 강한 자는 없다!", "누구든 나를 배신하면 가만두지 않겠다." },
  },
  xiahoudun = {
    farm    = { "내가 직접 밭을 갈아서라도 병사를 먹이겠다!", "백성과 함께 땀 흘리는 것이 장수의 일이다." },
    trade   = { "필요한 물자는 정당하게 거래해 들여오라.", "사치보다 실용을 앞세워라." },
    recruit = { "위나라의 철벽을 이룰 용사를 모으겠다!", "한 번 맺은 맹세는 끝까지 지킨다." },
    fortify = { "한쪽 눈을 잃었어도 경계는 두 배로 선명하다.", "성채를 단단히 보강하겠다." },
    search  = { "강직하고 믿음직한 인재를 찾아오라.", "거짓말하지 않는 사내가 최고다." },
    battle  = { "맹덕을 위해 이 목숨쯤 기꺼이 바치겠다!", "물러서는 자는 내가 먼저 베겠다!" },
    idle    = { "오늘도 성벽을 한 바퀴 돌아보아야겠군.", "형제와 뜻을 함께하니 든든하다." },
  },
  xushu = {
    farm    = { "농본을 튼튼히 세우면 변방이 저절로 안정됩니다.", "지형을 살펴 논과 밭을 고르게 하십시오." },
    trade   = { "물가가 들뜨지 않도록 신중히 교역하십시오.", "재정이 투명해야 신하들이 믿고 따릅니다." },
    recruit = { "병사의 배경과 마음을 살펴 신중히 받아들이십시오.", "한 번 어긋난 규율은 바로잡기 어렵습니다." },
    fortify = { "적의 침투로를 미리 계산해 성벽을 보강했습니다.", "신중하고 치밀한 방비가 최선입니다." },
    search  = { "와룡 같은 숨은 천재가 반드시 초야에 있을 것입니다.", "겉치레보다 깊은 학식을 살피십시오." },
    battle  = { "팔문금쇄진의 허점을 꿰뚫으면 승산이 있습니다.", "방심은 패배의 첫걸음입니다." },
    idle    = { "어머니께서 평안하실지 밤마다 걱정이 앞섭니다...", "지혜란 때로 침묵할 줄 아는 용기이기도 합니다." },
  },
  -- v0.9.1 expanded famous officer voice sets (total 20 officers)
  xunyu = {
    farm    = { "왕좌의 기초는 백성의 배부름에서 시작됩니다.", "둔전과 수리를 함께 챙겨야 흉년을 버팁니다." },
    trade   = { "명분 있는 재정이라야 천하 선비의 마음을 얻습니다.", "사치를 경계하고 공익을 앞세우십시오." },
    recruit = { "충의와 기율을 갖춘 군사가 천 명의 오합지졸을 이깁니다.", "병사에게 예를 보이면 사기가 절로 오릅니다." },
    fortify = { "수도를 단단히 지켜 조정의 권위를 보존해야 합니다.", "후방이 안정되어야 전방도 힘을 냅니다." },
    search  = { "곽가와 순유 같은 영재를 더 추천하겠습니다.", "천하의 인재가 모일 수 있는 도량을 보이십시오." },
    battle  = { "대의에 부합하는 출진이라면 승리는 따릅니다.", "전투 뒤의 민심 수습도 미리 계획하십시오." },
    idle    = { "한실의 명분이 곧 우리 군의 가장 큰 방패입니다.", "초심을 잃지 않는 것이 가장 어려운 법입니다." },
  },
  guojia = {
    farm    = { "곳간은 차 있으면 족하오. 남는 힘은 계책에 쓰시지요.", "전쟁을 빨리 끝내는 것이 최고의 절약입니다." },
    trade   = { "물자가 도는 길목에 정보도 함께 흐르는 법이지요.", "상인 하나가 척후 열 명 몫을 하기도 합니다." },
    recruit = { "병력 수에 매달리지 마십시오. 기습할 정예만 넉넉하면 됩니다.", "사기가 충천한 소수가 흔들리는 대군을 꺾습니다." },
    fortify = { "성벽은 시간을 벌어 줄 뿐, 승부는 밖에서 결판납니다.", "허점을 일부러 열어 두는 것도 계책입니다." },
    search  = { "기이한 재주를 지닌 벗을 몇 명 알고 있습니다.", "틀에 박히지 않은 선비를 눈여겨보십시오." },
    battle  = { "십승십패의 이치를 헤아리니 이미 승산이 보입니다!", "과감하게 치고 들어가 상대의 틈을 가르십시오!" },
    idle    = { "건강이 허락하는 날까지 주공의 패업을 돕겠습니다.", "술 한 잔과 바둑 한 판이면 머리가 맑아지지요." },
  },
  machao = {
    farm    = { "서량의 들판이 그리워지는구나. 튼튼히 갈아 두라!", "말 먹일 꼴이 넉넉해야 기병이 달린다." },
    trade   = { "서역의 준마와 무구를 들여와야 군세가 강해진다.", "거래는 공정하고 시원하게 끝내라!" },
    recruit = { "금마초의 이름 아래 모인 용사들은 두려움을 모른다!", "말 타고 창을 쓸 줄 아는 자들을 뽑아라." },
    fortify = { "성채도 좋지만, 성 밖으로 달려 나가는 기세가 더 강하다.", "방비는 빈틈없이 해 두지." },
    search  = { "사내답고 용맹한 호걸이 있으면 내 앞에 세워라!", "배신하지 않을 의리 있는 자를 데려와라." },
    battle  = { "서량의 금마초가 왔다! 앞길을 가로막지 마라!", "창끝이 번개처럼 적진을 뚫을 것이다!" },
    idle    = { "아버지의 원한은 아직 잊지 않았다...", "광활한 초원을 마음껏 달리고 싶구나." },
  },
  huangzhong = {
    farm    = { "늙었어도 곡식 가꾸는 손놀림은 아직 단단하오.", "후방이 든든해야 노장도 칼을 휘두르지." },
    trade   = { "활시위와 화살촉부터 넉넉히 챙겨 두시오.", "쓸데없는 사치는 물리치고 실속을 보시오." },
    recruit = { "나이가 많다고 업신여기지 마오. 정예를 길러 보이리다!", "규율을 지키는 병사만이 끝까지 살아남소." },
    fortify = { "고지대를 선점하고 성벽을 굳혀야 활이 빛을 보오.", "오랜 경험으로 빈틈을 찾아 보강하겠소." },
    search  = { "묵묵히 실력을 닦은 노련한 인재도 많소이다.", "겉모습보다 마음의 단단함을 보시오." },
    battle  = { "이 백발의 활시위가 아직 꺾이지 않았음을 보여 주마!", "백 보 밖에서도 적장의 투구를 꿰뚫어 주지!" },
    idle    = { "나이 탓하며 뒤로 물러설 생각은 추호도 없소.", "오늘도 활시위를 열 번 당겨 몸을 풀었소." },
  },
  luxun = {
    farm    = { "농사와 수리를 함께 다스려야 오랜 전쟁을 버팁니다.", "묵묵히 백성을 돌보는 것이 명장의 기본입니다." },
    trade   = { "강줄기를 따라 상업을 키우면 재정이 저절로 두터워집니다.", "균형 잡힌 교역이 강동의 생명선입니다." },
    recruit = { "병사의 피로를 먼저 살핀 뒤 천천히 정예화하십시오.", "급하게 모은 군사는 불길 하나에 흩어집니다." },
    fortify = { "험준한 지형을 살려 얇지만 단단한 방어선을 세우겠습니다.", "적을 끌어들여 지치게 하는 것이 상책입니다." },
    search  = { "젊고 겸손한 선비 가운데 큰 재목이 숨어 있습니다.", "명성보다 실질적인 역량을 살피십시오." },
    battle  = { "적이 오만해져 숲에 진을 쳤으니, 이제 불을 놓을 때입니다.", "냉정하게 기다리면 기회는 반드시 옵니다." },
    idle    = { "겉으로 드러내지 않아도 천하의 흐름은 읽히고 있습니다.", "조용히 책을 읽으며 다음 수를 준비합니다." },
  },
  ganning = {
    farm    = { "크하, 내게 농사를? 좋다, 시원하게 끝내 버리지!", "배를 채워야 강 위에서도 기운이 나지." },
    trade   = { "장강 물길은 내가 손바닥처럼 꿰고 있소!", "좋은 물건과 좋은 배를 거래해 두시오." },
    recruit = { "겁 없는 녀석들만 데려와라! 백 기면 적진 만 명도 뚫는다!", "사내라면 한 번쯤 큰 판을 벌여야지!" },
    fortify = { "강가의 목책과 수채를 튼튼히 세워 두마.", "방울 소리가 울리면 적이 밤잠도 못 잘 거다!" },
    search  = { "패기 넘치는 물귀신 같은 녀석들이 있으면 부르시오!", "의리 있는 친구는 언제나 환영이오." },
    battle  = { "금령의 방울 소리 들리느냐! 감녕이 적진을 가른다!", "야습으로 단숨에 적의 기세를 꺾어 주마!" },
    idle    = { "오늘 밤 달빛이 좋구나. 물길이라도 한 바퀴 돌까!", "방울 하나만 울려도 기분이 상쾌해지는군." },
  },
  jiangwei = {
    farm    = { "북벌을 이어 가려면 둔전의 뿌리가 흔들려선 안 됩니다.", "승상께서 남기신 뜻대로 농정을 꼼꼼히 챙기겠습니다." },
    trade   = { "서촉의 물산을 유통해 군비를 차근차근 채우겠습니다.", "재정이 투명해야 백성이 원망하지 않습니다." },
    recruit = { "문무를 겸비한 정예 병력을 키워 반드시 중원을 되찾겠습니다.", "조련과 규율을 늦추지 않겠습니다." },
    fortify = { "험한 고개 하나만 지켜도 대군을 막아 낼 수 있습니다.", "성벽과 봉수를 꼼꼼히 점검했습니다." },
    search  = { "뜻을 함께할 젊은 장수와 책사를 널리 찾겠습니다.", "한실의 불씨를 지킬 인재가 필요합니다." },
    battle  = { "승상의 병법 스물네 편이 지금 내 가슴에 살아 있습니다!", "어려운 전황일수록 한 걸음 더 나아가겠습니다!" },
    idle    = { "밤하늘의 별을 볼 때마다 승상의 얼굴이 떠오릅니다.", "아직 끝난 싸움이 아닙니다." },
  },
  zhangliao = {
    farm    = { "둔전을 튼튼히 해 두어야 먼 전선에서도 흔들리지 않는다.", "백성의 수고를 헛되이 하지 마라." },
    trade   = { "물자를 엄격히 관리해 군량과 무기를 넉넉히 유지하라.", "정당한 상거래는 언제나 장려할 만하다." },
    recruit = { "장료와 함께라면 소수로도 대군을 떨게 할 수 있다!", "담력과 규율을 함께 갖춘 병사를 선발하겠다." },
    fortify = { "합비의 성문을 지키듯, 한 치도 물러서지 않겠다.", "수비하면서도 언제든 역공할 준비를 갖춰라." },
    search  = { "용기와 절개를 겸비한 무장이 있다면 천거해라.", "실력을 갖춘 자라면 출신을 따지지 않는다." },
    battle  = { "장료가 왔다! 울던 아이도 울음을 그치리라!", "적의 선봉을 베어 전군의 기세를 끌어올리자!" },
    idle    = { "관우와의 신의는 평생 잊지 않을 것이다.", "평온할수록 칼날을 더욱 날카롭게 갈아 둔다." },
  },  -- v0.9.2 expanded famous officers (21..32 -> total 32 officers, 8+ lines each)
  caopi = {
    farm    = { "질서와 법령이 바로 서야 조세와 수확이 고르게 들어온다.", "묵묵히 백성을 안정시키는 것이 제왕의 도리다." },
    trade   = { "교역을 장려하고 문화를 일으켜 위나라의 품격을 높이라.", "재정이 단단해야 변방의 사신들도 예를 갖춘다." },
    recruit = { "기강과 학식을 겸비한 인재와 정예병을 함께 길러라.", "흔들리지 않는 근위대를 편성하겠다." },
    fortify = { "낙양과 허창의 성벽을 높여 왕실의 권위를 세우라.", "궁성과 전선을 모두 치밀하게 다스려야 한다." },
    search  = { "시와 문장에 밝고 실무에도 능한 선비를 등용하라.", "구품중정의 뜻에 맞게 인재를 살펴라." },
    battle  = { "적의 흔들림을 노려 단호하게 명을 내리겠다.", "권위는 곧 승리의 무게에서 나온다." },
    idle    = { "부왕의 그늘을 넘어 내 시대를 열어야 한다.", "좋은 시 한 수가 천 명의 군사를 대신하기도 하지." },
  },
  caoren = {
    farm    = { "성 안팎의 둔전을 챙겨 긴 농성에도 버틸 수 있게 하라.", "군량이 넉넉하면 적의 포위도 두렵지 않다." },
    trade   = { "무기와 약재부터 넉넉히 들여와 수비력을 높이라.", "전선 도시일수록 물자 순환이 중요하다." },
    recruit = { "끝까지 성문을 지킬 듬직한 병사들을 뽑아 두겠다.", "공격보다 어려운 것이 흔들리지 않는 수비다." },
    fortify = { "이 조인이 지키는 성은 개미 한 마리도 넘지 못한다!", "성벽과 해자를 두 겹으로 점검해 두라." },
    search  = { "침착하고 묵직한 무장이 있다면 내게 보내라.", "말만 앞서는 자는 전선에 세우지 않겠다." },
    battle  = { "기세가 오른 적일수록 단단한 방패로 받아 꺾는다!", "아군을 믿고 진형을 단단히 지켜라!" },
    idle    = { "화려한 공적보다 주공의 등을 지키는 일이 더 귀하다.", "오늘도 성벽 위에서 바람을 확인했다." },
  },
  xuhuang = {
    farm    = { "군율이 선 둔전은 백성과 병사 모두에게 이롭다.", "과장 없이 꾸준하게 곡식을 쌓아라." },
    trade   = { "필요한 군수품만 정확히 헤아려 거래하라.", "낭비를 막는 것이 큰 승리의 시작이다." },
    recruit = { "진법과 대열을 완벽히 익힐 병사들만 엄선하겠다.", "한 몸처럼 움직이는 군대가 무적이다." },
    fortify = { "주아부의 병법처럼 조용하고 빈틈없이 보루를 쌓아라.", "적이 틈을 찾지 못하게 완벽히 막겠다." },
    search  = { "절도 있고 성실한 무관을 천거하고 싶다.", "실력은 결국 위기 속에서 드러나는 법이다." },
    battle  = { "대부 도끼를 휘둘러 적의 중심 진형을 가르겠다!", "군령을 어기지 않고 정면에서 승리하리라!" },
    idle    = { "관우와 나눈 우정은 변치 않으나 전장에서는 전력을 다한다.", "묵묵히 책임을 다하는 것이 나의 길이다." },
  },
  zhanghe = {
    farm    = { "지형을 잘 읽고 밭과 수로를 배치하면 수확이 안정됩니다.", "앞날을 내다보는 준비가 최고의 전략입니다." },
    trade   = { "물자가 원활히 돌도록 길목을 정비해 두십시오.", "군수와 교역은 한 몸처럼 맞물려 돌아갑니다." },
    recruit = { "임기응변에 능한 유연한 병사들을 양성하겠습니다.", "변화하는 전황에 맞서는 훈련이 우선입니다." },
    fortify = { "지세의 높낮이를 활용해 견고한 진지를 구축했습니다.", "적의 기습로를 미리 차단해 두어야 합니다." },
    search  = { "고정관념에 갇히지 않는 현명한 장수를 찾고 싶습니다.", "시대를 읽는 눈이 가장 귀합니다." },
    battle  = { "물처럼 흐르며 적의 빈틈을 노리는 것이 내 병법입니다!", "지형과 속도로 상대를 제압하겠다!" },
    idle    = { "좋은 주군 아래에서 비로소 재주가 빛을 발하는 법이지요.", "오늘도 적의 움직임을 차분히 분석했습니다." },
  },
  jiaxu = {
    farm    = { "조용히 식량을 비축해 두면 큰일이 났을 때 살아남습니다.", "드러내지 않고 실속만 챙기십시오." },
    trade   = { "비밀리에 물자를 움직여 적의 눈을 피하십시오.", "이익이 되는 일이라면 말없이 진행하면 됩니다." },
    recruit = { "쓸모 있는 자만 조용히 모아 두십시오. 과시는 금물입니다.", "무리가 커질수록 적의 경계도 커지는 법입니다." },
    fortify = { "살아남는 것이 첫째, 이기는 것은 그다음입니다.", "은밀한 퇴로와 견고한 성문을 함께 갖추십시오." },
    search  = { "겉으로 이름을 내는 자보다 숨어 지내는 실리파를 찾으십시오.", "위험을 읽을 줄 아는 자가 귀합니다." },
    battle  = { "적이 스스로 무너지게 만드는 것이 가장 안전한 계책입니다.", "방심한 순간을 단 한 번에 찌르십시오." },
    idle    = { "오래 사는 자가 결국 천하의 끝을 봅니다.", "지혜로운 자는 쓸데없는 적을 만들지 않습니다." },
  },
  pangtong = {
    farm    = { "평범한 농정으로는 부족하오. 과감한 개간이 필요하오.", "큰 판을 벌이려면 군량부터 넉넉해야지." },
    trade   = { "물길과 상단을 엮어 한 번에 큰 이익을 거두시지요.", "재물도 흐름을 타면 몇 배로 불어나는 법이오." },
    recruit = { "기이한 재주를 가진 사내들도 받아들일 줄 알아야 하오.", "연환의 계처럼 병력도 서로 엮으면 강해지오." },
    fortify = { "성을 지키는 것도 좋지만 기습할 거점부터 확보하시오.", "때론 과감한 진격이 최선의 수비라오." },
    search  = { "봉추의 눈에 드는 인재가 어디 숨어 있을지 찾아보겠소.", "와룡과 견줄 만한 인재도 분명 있을 것이오." },
    battle  = { "남들이 상상 못 할 기책으로 단번에 승부를 가르지요!", "호기롭게 나아갈 때 천하가 열리오!" },
    idle    = { "겉모습이 못나도 마음속엔 천하의 그림이 담겨 있소.", "술 한 병이면 밤새 병법을 논할 수 있지." },
  },
  fazheng = {
    farm    = { "실리를 먼저 챙기고 낭비를 과감히 잘라 내십시오.", "촉의 풍요로운 들판을 제대로 활용할 때입니다." },
    trade   = { "은혜는 분명히 갚고, 원한도 잊지 않는 공정한 장터를 여십시오.", "재정이 강해야 큰 결정도 흔들리지 않습니다." },
    recruit = { "싸울 의지가 있는 자들을 중심으로 정예를 편성하십시오.", "기회 왔을 때 망설이지 않을 군사가 필요합니다." },
    fortify = { "중요한 길목만 틀어막아도 적의 발을 묶을 수 있습니다.", "전선과 후방을 냉정히 구분해 방비하십시오." },
    search  = { "야망과 능력을 함께 갖춘 인재를 적재적소에 쓰십시오.", "사람을 쓰는 데는 과감함이 필요합니다." },
    battle  = { "적의 오만함이 보입니다! 지금 정군산을 치십시오!", "망설이면 기회는 두 번 오지 않습니다!" },
    idle    = { "제갈량과 뜻이 달라도 주공을 위하는 마음은 같소.", "냉정한 조언이 때론 달콤한 말보다 귀한 법." },
  },
  lusu = {
    farm    = { "넉넉한 곡식을 나누어 주어야 주변 세력도 신뢰를 보냅니다.", "백성의 살림이 펴야 나라의 근간이 튼튼해집니다." },
    trade   = { "강동의 배로 천하의 물산을 이어 주면 큰 복이 옵니다.", "교역은 전쟁보다 훨씬 많은 사람을 살립니다." },
    recruit = { "동맹과 신의를 먼저 다진 뒤 군세를 키워 나가십시오.", "무리한 징병은 민심을 해칠 뿐입니다." },
    fortify = { "적에게도 우리에게도 틈이 없도록 단단히 대비해 두겠습니다.", "평화를 지키기 위해서라도 방비는 필요합니다." },
    search  = { "큰 그릇을 지닌 현자가 있다면 내 집의 곡식이라도 나누어 모시겠소.", "친구를 아끼는 마음이 곧 인재를 부릅니다." },
    battle  = { "대국을 잃지 말고 동맹과의 균형을 지켜야 합니다.", "차분히 힘을 모아 때를 기다리십시오." },
    idle    = { "주유와 공명 사이에서 다리를 놓는 일이 쉽진 않군요.", "서로 손잡는 것이 강동의 살길이라 믿습니다." },
  },
  lvmeng = {
    farm    = { "학문을 닦아 보니 농정과 수리의 이치가 한눈에 보이는군요.", "꾸준히 배우고 준비하는 자가 강해집니다." },
    trade   = { "장강 상인들의 정보를 모으면 군량과 첩보를 함께 얻습니다.", "기강이 선 상업이 나라를 부강하게 만듭니다." },
    recruit = { "정예 수군과 육군을 함께 훈련시켜 만전을 기하겠습니다.", "괄목상대할 군대를 만들어 보이겠습니다." },
    fortify = { "봉수대와 강변 초소를 새로 정비해 감시망을 촘촘히 했습니다.", "적의 허점을 노릴 수 있는 방비를 갖추었습니다." },
    search  = { "젊고 배움에 열심인 인재를 크게 발탁해 주십시오.", "육손 같은 인재가 강동의 미래입니다." },
    battle  = { "보이지 않게 다가가 단 한 번에 요충지를 접수하겠습니다!", "철저한 준비 앞에서는 운도 따르는 법입니다." },
    idle    = { "칼을 쥔 장수도 책을 놓아서는 안 됩니다.", "어제의 나와는 다른 사람이 되려 노력합니다." },
  },
  diaochan = {
    farm    = { "백성들의 근심이 덜어지면 성 안의 공기도 부드러워집니다.", "풍요로운 계절이 오기를 조용히 기도하겠습니다." },
    trade   = { "고운 비단과 향료가 오가는 장터는 사람의 마음을 열지요.", "재물보다 귀한 것은 오가는 정보랍니다." },
    recruit = { "장수들의 마음을 다독여 주는 것도 보이지 않는 힘이에요.", "지친 병사들에게 따뜻한 말 한마디를 전하겠습니다." },
    fortify = { "아름다운 정원 뒤에도 조용히 성문을 살피는 눈이 있어야지요.", "방심은 언제나 평화로운 순간에 찾아옵니다." },
    search  = { "마음속 깊은 뜻을 품은 선비라면 제가 알아보겠습니다.", "숨겨진 이야기에 귀를 기울여 보십시오." },
    battle  = { "칼과 창이 닿기 전에 마음부터 흔들면 승부는 이미 정해집니다.", "달빛처럼 은밀히 돕겠습니다." },
    idle    = { "난세에 태어난 이 한 몸, 그래도 누군가의 뜻을 지킬 수 있다면.", "밤바람이 오늘은 유난히 서늘하군요." },
  },
  dongzhuo = {
    farm    = { "백성의 곡식이든 귀족의 창고든 모두 내 곳간으로 모아라!", "군량이 부족하면 주변 고을에서 거두어 오면 그만이다!" },
    trade   = { "오수전을 녹여 새 돈을 찍고 보물을 가득 채워라!", "금과 비단이 넘치는 자가 곧 천하의 주인이다!" },
    recruit = { "서량의 거친 전사들을 불러 모아라! 겁쟁이는 필요 없다!", "내 위세 앞에 떨지 않는 자가 누가 있느냐!" },
    fortify = { "미오성을 철옹성으로 쌓아 수십 년 치 식량을 넣어 두라!", "감히 나를 넘보는 놈들은 모두 베어 버리겠다!" },
    search  = { "힘세고 거침없는 사내라면 얼마든지 써 주마!", "내게 복종하는 자만 곁에 두겠다." },
    battle  = { "짓밟아라! 반역하는 제후들을 한 명도 남기지 마라!", "힘이 곧 정의요 하늘의 뜻이다!" },
    idle    = { "크하하, 천자를 쥔 이 몸이 두려워할 것이 무엇이냐!", "배신하는 놈은 내 손으로 직접 처단할 것이다." },
  },
  yuanshao = {
    farm    = { "하북의 너른 들판에서 나오는 곡식이야말로 사세삼공의 근본이다!", "풍요로운 군량으로 대군의 위엄을 세우라." },
    trade   = { "명문에 걸맞게 교역과 예법을 함께 장려하라.", "천하의 선비들이 기꺼이 업성으로 모여들 것이다." },
    recruit = { "사세삼공의 깃발 아래 십만 대군을 모아라!", "규모와 기세가 곧 승리의 징표다." },
    fortify = { "업성의 높은 성벽은 누구도 쉽게 넘지 못한다.", "장군들과 의논해 신중히 방비를 결정하겠소." },
    search  = { "덕망과 명성을 겸비한 명사의 자제를 등용하라.", "예의를 갖추면 천하의 인재가 올 것이다." },
    battle  = { "하북의 대군이 강을 건넌다! 위엄을 보여 주어라!", "모두의 의견을 들은 뒤 출진하겠다." },
    idle    = { "조조 따위가 감히 나 원본초에게 맞서려 들다니!", "명문의 격식은 어떤 순간에도 흔들려선 안 된다." },
  },

}

-- v0.9.1 Trait-driven random monologues (6 axes)
M.TRAIT_MONOLOGUES = {
  ambition    = { "더 큰 무대가 기다리고 있소. 언제까지 이 자리에 머무를 수는 없지.", "천하의 흐름은 대담하게 쥐는 자에게 기울게 마련이오." },
  valour      = { "몸이 근질근질하구나! 언제쯤 다시 전장에 나설 수 있겠소?", "사내대장부가 칼을 쥐었으면 뜻은 높고 걸음은 거침없어야지." },
  cunning     = { "보이는 수가 다가 아닙니다. 한 수 더 앞을 내다보십시오.", "적의 움직임 뒤에 숨은 의도를 읽으면 길이 열립니다." },
  benevolence = { "백성의 한숨 소리가 들리지 않습니까? 조금 더 따뜻이 살펴 주십시오.", "전쟁보다 사람을 살리는 일이 더 큰 승리입니다." },
  romantic    = { "달빛 아래 거문고 한 가락이면 시름도 잠시 잊히겠군요.", "풍류와 의리가 없는 천하라면 얻은들 무슨 의미가 있겠소." },
  caution     = { "서두르다가 그르치는 일을 수없이 보았습니다. 한 번 더 점검하십시오.", "돌다리도 두드려 보고 건너는 것이 장기전의 비결입니다." },
}

-- v0.9.1 Seasonal & war-state ambient lines
M.SEASON_LINES = {
  ["봄"]   = { "봄바람이 불어오니 파종과 징병을 함께 살필 때입니다.", "얼었던 강이 녹아 행군로가 열리고 있습니다." },
  ["여름"] = { "무더위가 심합니다. 병사들의 식수와 휴식을 챙기십시오.", "장마에 대비해 성벽과 제방을 점검해야 합니다." },
  ["가을"] = { "결실의 계절입니다. 곳간을 채우고 군비를 정비할 호기입니다.", "서늘한 바람이 불어 원정을 떠나기 좋은 철이군요." },
  ["겨울"] = { "한겨울 추위가 매섭습니다. 무리한 원정보다 내실이 우선입니다.", "눈보라가 치니 보급선과 난방에 각별히 신경 쓰십시오." },
}

M.WAR_LINES = {
  "전선이 열려 있습니다. 방어와 보급의 균형을 잃지 마십시오.",
  "적의 첩자가 근처를 맴돌고 있습니다. 경계를 강화하십시오.",
  "오래된 전쟁으로 병사들이 지쳐 갑니다. 포상과 휴식을 고려하십시오.",
}

-- General ambient Korean domestic reactions (high variety, used when officer has no unique line)
M.AMBIENT_DOMESTIC = {
  "전하, 금년 작황이 고르지 못하니 미리 대비하셔야 합니다.",
  "백성들이 안도하며 생업에 힘쓰고 있습니다.",
  "인근 상인들의 왕래가 늘어 장터가 활기를 띠고 있습니다.",
  "성벽 일부에 균열이 보입니다. 손볼 때가 되었습니다.",
  "병사들의 사기가 높아 훈련에 열심입니다.",
  "초야에 뜻 있는 선비가 있다는 소문을 들었습니다.",
  "가뭄 조짐이 보입니다. 수리 시설을 살펴보십시오.",
  "장부의 지출을 아껴 군비에 보태는 것이 좋겠습니다.",
}

-- Helper: find dominant trait axis
local function dominant_axis(traits)
  if type(traits) ~= "table" then return nil end
  local best_ax, best_v = nil, -1
  for _, ax in ipairs({ "ambition", "valour", "cunning", "benevolence", "romantic", "caution" }) do
    local v = tonumber(traits[ax]) or 0
    if v > best_v then best_ax, best_v = ax, v end
  end
  return best_ax
end

-- Pick a context line deterministically or via rng_fn() -> [0,1)
-- Priority: unique officer line -> trait monologue -> seasonal/war line -> ambient pool
function M.pick_line(officer_id, context, rng_fn, traits, opts)
  local r = rng_fn and rng_fn() or 0.5
  -- Quiet officers (high caution or low romantic) sometimes stay silent
  local silent_prob = 0.14
  if traits then
    silent_prob = 0.08 + ((traits.caution or 6) - 6) * 0.025 - ((traits.romantic or 6) - 6) * 0.015
    if silent_prob < 0.03 then silent_prob = 0.03 elseif silent_prob > 0.35 then silent_prob = 0.35 end
  end
  if r < silent_prob then
    return nil -- silent reaction
  end
  local cl = officer_id and M.CHAR_LINES[officer_id]
  local pool = nil
  if cl and (cl[context] or cl.idle) then
    pool = cl[context] or cl.idle
  else
    local r2 = rng_fn and rng_fn() or r
    local dom = dominant_axis(traits)
    if dom and M.TRAIT_MONOLOGUES[dom] and r2 < 0.45 then
      pool = M.TRAIT_MONOLOGUES[dom]
    elseif opts and opts.season and M.SEASON_LINES[opts.season] and r2 < 0.72 then
      pool = M.SEASON_LINES[opts.season]
    elseif opts and opts.at_war and r2 < 0.88 then
      pool = M.WAR_LINES
    else
      pool = M.AMBIENT_DOMESTIC
    end
  end
  if not pool or #pool == 0 then return nil end
  local idx = math.floor((rng_fn and rng_fn() or r) * #pool) + 1
  if idx < 1 then idx = 1 elseif idx > #pool then idx = #pool end
  return pool[idx]
end

return M
