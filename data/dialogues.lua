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
      { who = "liubei",     mood = "calm",  text = "유선이 도울 만하지 못하면, 그대가 직접 나라를 맡아도 좋소." },
      { who = "zhugeliang", mood = "solemn", text = "그 말씀만은 거두어 주십시오. 신은 죽는 날까지 충절만 지키겠습니다." },
    },
    choices = {
      { text = "유지를 받들어 내정을 다진다", effect = { loyal = 15, legitimacy = 6 } },
      { text = "복수를 위한 군비를 모은다",   effect = { troops = 1000, ambition = 1 } },
      { text = "[신중] 후계와 법도를 굳힌다", cond = { min_trait = { axis = "caution", val = 8 } }, effect = { loyal = 12, legitimacy = 8, defi = 5 } },
    },
  },
  {
    id = "dong_luoyang", title = "동탁의 낙양 입성", year = 189, who = { "dongzhuo", "lubu" },
    cond = { min_year = 189, max_year = 195 },
    lines = {
      { who = "dongzhuo", mood = "cruel", text = "천자를 쥔 자가 곧 천하의 주인이다! 누가 감히 거역하리요?" },
      { who = "lubu",     mood = "proud", text = "방천화극이 있는 한 어떤 반동탁군도 두렵지 않습니다." },
      { who = "dongzhuo", mood = "laugh", text = "크하하! 그대만 내 곁에 있다면 제후들은 모두 양 떼에 불과하다." },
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
      { who = "yuanshao", mood = "shock", text = "무엇이라? 군량 창고가 불탄다고? 이럴 수가!" },
    },
    choices = {
      { text = "군량 기습을 단행한다", effect = { gold = 600, cunning = 1 } },
      { text = "견고한 방어전을 펼친다", effect = { defi = 8, farm = 4 } },
      { text = "[책략] 허유를 내통시켜 승부를 가른다", cond = { min_trait = { axis = "cunning", val = 9 } }, effect = { gold = 800, troops = 600, legitimacy = 3 } },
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
      { who = "liubiao", mood = "sigh", text = "남은 형주의 안위가 오직 현덕 공의 손에 달려 있소." },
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
      { who = "sunce",  mood = "grin", text = "오늘 밤은 창을 내려놓고 강바람이나 실컷 마셔 보자!" },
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
      { who = "huanggai", mood = "fierce",   text = "피와 눈물쯤이야 아무것도 아닙니다. 조조의 배에 불을 붙이겠습니다!" },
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
      { who = "zhugeliang", mood = "calm",   text = "바람은 잠시뿐입니다. 지체 없이 적벽을 불바다로 만드십시오." },
    },
    choices = {
      { text = "즉시 화공 개시", effect = { troops = 1000, morale = 8 } },
      { text = "예비 병력 확보", effect = { defi = 5, gold = 300 } },
      { text = "[책략] 화공 후 퇴로 매복까지 완성", cond = { min_trait = { axis = "cunning", val = 8 } }, effect = { troops = 1200, morale = 10, gold = 250 } },
    },
  },
  {
    id = "huarong_path", title = "화용도의 의리", year = 208, who = { "guanyu", "caocao" },
    cond = { min_year = 196 },
    lines = {
      { who = "caocao", mood = "plead",  text = "장군, 지난날 오관육장의 은혜를 기억하시나요?" },
      { who = "guanyu", mood = "torn",   text = "아아... 군령과 은의 사이에서 마음이 찢어지는구나." },
      { who = "guanyu", mood = "solemn", text = "이번 한 번만 길을 비켜 주겠소. 다음엔 칼끝으로만 대하리다." },
    },
    choices = {
      { text = "은의를 갚고 놓아준다", effect = { benevolence = 2, romantic = 1 } },
      { text = "군령을 우선한다",       effect = { caution = 1, gold = 500 } },
      { text = "[인덕] 의리로 천하의 민심을 얻는다", cond = { min_trait = { axis = "benevolence", val = 8 } }, effect = { legitimacy = 6, morale = 8, loyal = 5 } },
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

  -- v0.9.3 expanded famous scenes (63..92 -> total 92 scenes)
  {
    id = "guandu_aftermath", title = "관도대전 이후의 북방", year = 202, who = { "caocao", "xunyu" },
    cond = { min_year = 195, max_year = 212, city_owner = "ye" },
    lines = {
      { who = "caocao", mood = "calm", text = "원소의 세력을 꺾었으니 이제 하북의 민심을 추슬러야 한다." },
      { who = "xunyu", mood = "wise", text = "과거의 편지를 태워 버리시면 모든 신하가 안도하고 충성할 것입니다." },
    },
    choices = {
      { text = "서신을 불태워 포용한다", effect = { legitimacy = 5, benevolence = 1, loyal = 6 } },
      { text = "기강을 엄히 세운다", effect = { caution = 1, gold = 400 } },
    },
  },
  {
    id = "guandu_pursuit", title = "백랑산의 원정", year = 207, who = { "caocao", "guojia" },
    cond = { min_year = 196, max_year = 215 },
    lines = {
      { who = "guojia", mood = "sharp", text = "짐을 가볍게 하고 질주하면 적들이 미처 대비하지 못합니다." },
      { who = "caocao", mood = "bold", text = "봉효의 뜻대로 번개처럼 북방을 평정하리라!" },
    },
    choices = {
      { text = "속전속결 기습을 단행한다", effect = { troops = 900, morale = 6 } },
      { text = "보급선을 안정시키고 진군한다", effect = { farm = 5, caution = 1 } },
    },
  },
  {
    id = "chibi_aftermath", title = "적벽 화공의 후폭풍", year = 209, who = { "zhouyu", "sunquan" },
    cond = { min_year = 197, max_year = 216 },
    lines = {
      { who = "zhouyu", mood = "sharp", text = "조조가 북으로 물러났으니 지금이 형주와 서촉을 엿볼 기회입니다." },
      { who = "sunquan", mood = "calm", text = "무리하게 전선을 넓히지 말고 강동의 뿌리를 더 깊이 내려야 하오." },
    },
    choices = {
      { text = "형주 전선을 적극 압박한다", effect = { troops = 800, valour = 1 } },
      { text = "교역과 수군 확충에 힘쓴다", effect = { trade = 7, gold = 400 } },
    },
  },
  {
    id = "chibi_cao_escape", title = "남군으로의 퇴각", year = 208, who = { "caocao", "caoren" },
    cond = { min_year = 196, max_year = 215 },
    lines = {
      { who = "caocao", mood = "tired", text = "적벽의 불길이 컸지만 북방의 근간은 아직 살아 있다." },
      { who = "caoren", mood = "firm", text = "소생이 남군을 지키겠으니 주공께서는 허창으로 돌아가십시오." },
    },
    choices = {
      { text = "남군 수비군을 굳건히 한다", effect = { defi = 8, morale = 4 } },
      { text = "북방 내정을 신속히 추스른다", effect = { farm = 6, gold = 400 } },
    },
  },
  {
    id = "jingzhou_dispute", title = "손권과 형주 쟁탈", year = 215, who = { "sunquan", "guanyu" },
    cond = { min_year = 198, max_year = 224 },
    lines = {
      { who = "sunquan", mood = "stern", text = "형주 반환의 약속을 미루는 것은 동맹의 신의를 저버리는 일이오." },
      { who = "guanyu", mood = "proud", text = "서촉의 땅이 완전히 안정된 뒤에 다시 논의해도 늦지 않소!" },
    },
    choices = {
      { text = "강경히 형주 소유를 주장한다", effect = { ambition = 1, troops = 700 } },
      { text = "동맹을 위해 경계선을 합의한다", effect = { legitimacy = 4, trade = 5 } },
    },
  },
  {
    id = "jingzhou_supply", title = "형주 군량 수송", year = 219, who = { "guanyu", "lvmeng" },
    cond = { min_year = 199, max_year = 226 },
    lines = {
      { who = "lvmeng", mood = "calm", text = "관우가 번성에 집중한 틈을 타 후방 보급로를 조용히 끊을 수 있습니다." },
      { who = "guanyu", mood = "stern", text = "미방과 부사인이 지키고 있으니 후방에 틈이 있을 리 없다!" },
    },
    choices = {
      { text = "후방 보안과 감찰을 강화한다", effect = { caution = 1, defi = 6 } },
      { text = "전선 공세에 총력을 기울인다", effect = { troops = 900, morale = 5 } },
    },
  },
  {
    id = "shouchun_standoff", title = "수춘의 대치", year = 252, who = { "simayi", "sunquan" },
    cond = { min_year = 200, max_year = 260 },
    lines = {
      { who = "simayi", mood = "calm", text = "동흥과 수춘의 수로를 둘러싼 싸움은 인내의 싸움이다." },
      { who = "sunquan", mood = "firm", text = "장강 북안의 교두보를 절대 내어 줄 수 없다!" },
    },
    choices = {
      { text = "보루와 제방을 견고히 다진다", effect = { defi = 8, farm = 5 } },
      { text = "기습으로 수로를 차단한다", effect = { troops = 800, cunning = 1 } },
    },
  },
  {
    id = "shouchun_revolt", title = "제갈각과 수춘 공방", year = 253, who = { "zhugejin", "simashi" },
    cond = { min_year = 204, max_year = 262 },
    lines = {
      { who = "simashi", mood = "cold", text = "적의 기세가 거세지만 긴 포위는 반드시 군량난을 부른다." },
      { who = "zhugejin", mood = "worried", text = "무리한 북벌은 강동의 국력을 소모할 뿐이오..." },
    },
    choices = {
      { text = "수비로 적의 피로를 유도한다", effect = { caution = 1, defi = 8 } },
      { text = "군세를 집중해 역공한다", effect = { troops = 900, valour = 1 } },
    },
  },
  {
    id = "nanman_campaign", title = "남만 정벌의 시작", year = 225, who = { "zhugeliang", "zhaoyun" },
    cond = { min_year = 200, max_year = 236 },
    lines = {
      { who = "zhugeliang", mood = "calm", text = "북벌에 앞서 남방의 등 뒤를 안정시켜 두어야 합니다." },
      { who = "zhaoyun", mood = "loyal", text = "험한 정글과 독천도 신이 앞장서 길을 열겠습니다." },
    },
    choices = {
      { text = "마음을 얻는 화친책을 펼친다", effect = { benevolence = 1, legitimacy = 5 } },
      { text = "단호한 무력으로 제압한다", effect = { troops = 800, morale = 5 } },
    },
  },
  {
    id = "nanman_poison_river", title = "독천의 시련", year = 225, who = { "zhugeliang", "menghuo" },
    cond = { min_year = 200, max_year = 236 },
    lines = {
      { who = "menghuo", mood = "grin", text = "이 골짜기의 뜨거운 물과 독기를 어찌 견딜 수 있겠느냐!" },
      { who = "zhugeliang", mood = "calm", text = "현지의 약초와 지혜를 빌리면 어떤 난관도 넘을 수 있습니다." },
    },
    choices = {
      { text = "현지인과 소통해 해독한다", effect = { benevolence = 1, farm = 5 } },
      { text = "우회로로 병력을 보존한다", effect = { caution = 1, defi = 5 } },
    },
  },
  {
    id = "sunce_jiangdong", title = "손책의 강동 평정", year = 195, who = { "sunce", "taishici" },
    cond = { min_year = 190, max_year = 204 },
    lines = {
      { who = "sunce", mood = "fierce", text = "신정에서 나와 겨룬 그 무용을 잊지 못하오. 내 곁에서 함께합시다!" },
      { who = "taishici", mood = "proud", text = "장부의 뜻을 알아봐 주시니 목숨을 바쳐 따르겠습니다!" },
    },
    choices = {
      { text = "대등한 호걸로 예우한다", effect = { loyal = 10, valour = 1 } },
      { text = "수군 선봉을 맡긴다", effect = { troops = 900, morale = 5 } },
    },
  },
  {
    id = "xuchang_emperor", title = "허창 천도", year = 196, who = { "caocao", "xunyu" },
    cond = { min_year = 191, max_year = 206 },
    lines = {
      { who = "xunyu", mood = "wise", text = "천자를 허창으로 모시면 천하의 대의명분이 주공께 모입니다." },
      { who = "caocao", mood = "grin", text = "천자를 받들어 제후에게 호령한다니, 이보다 큰 무기가 어디 있겠느냐!" },
    },
    choices = {
      { text = "정통성을 높이는 조치를 편다", effect = { legitimacy = 8, gold = 300 } },
      { text = "둔전과 군비를 먼저 확충한다", effect = { farm = 7, troops = 700 } },
    },
  },
  {
    id = "liaodong_expedition", title = "요동 원정", year = 238, who = { "simayi", "dengai" },
    cond = { min_year = 202, max_year = 250 },
    lines = {
      { who = "simayi", mood = "cold", text = "백일 안에 공손연의 숨통을 끊어 북방의 후환을 없앤다." },
      { who = "dengai", mood = "calm", text = "보급과 진군의 속도를 맞추어 완벽히 포위하겠습니다." },
    },
    choices = {
      { text = "전격전으로 평정한다", effect = { troops = 900, gold = 400 } },
      { text = "안정적 보급으로 압박한다", effect = { farm = 6, caution = 1 } },
    },
  },
  {
    id = "hefei_castle", title = "합비신성 축성", year = 233, who = { "manchong", "sunquan" },
    cond = { min_year = 200, max_year = 246 },
    lines = {
      { who = "manchong", mood = "calm", text = "강변에서 조금 물러나 새 성을 쌓으면 수군의 기습이 무력화됩니다." },
      { who = "sunquan", mood = "annoyed", text = "새 성곽 때문에 배를 대고 공격하기가 까다로워졌구나..." },
    },
    choices = {
      { text = "견고한 내륙 요새를 세운다", effect = { defi = 10, caution = 1 } },
      { text = "수변 순찰을 강화한다", effect = { troops = 700, morale = 5 } },
    },
  },
  {
    id = "chencang_siege", title = "진창의 혈전", year = 228, who = { "zhugeliang", "zhanghe" },
    cond = { min_year = 200, max_year = 238 },
    lines = {
      { who = "zhugeliang", mood = "firm", text = "공성기를 총동원해도 진창 성문이 쉽게 열리지 않는구나." },
      { who = "zhanghe", mood = "calm", text = "원군이 도착할 때까지만 버티면 제갈량은 물러설 수밖에 없다." },
    },
    choices = {
      { text = "공성 공세를 강화한다", effect = { troops = 800, valour = 1 } },
      { text = "군량 소모를 줄이고 철군한다", effect = { farm = 6, caution = 1 } },
    },
  },
  {
    id = "dianwei_sacrifice", title = "완성의 충혼", year = 197, who = { "dianwei", "caocao" },
    cond = { min_year = 190, max_year = 204 },
    lines = {
      { who = "dianwei", mood = "fierce", text = "주공께서 무사히 빠져나가실 때까지 이 성문은 아무도 못 넘는다!" },
      { who = "caocao", mood = "tears", text = "내 아들보다 악래 전위를 잃은 슬픔이 더 크구나..." },
    },
    choices = {
      { text = "전위의 충절을 전군에 기린다", effect = { loyal = 10, morale = 8 } },
      { text = "호위 체계를 전면 개편한다", effect = { defi = 7, caution = 1 } },
    },
  },
  {
    id = "xuchu_tigers", title = "호후의 위엄", year = 211, who = { "xuchu", "machao" },
    cond = { min_year = 196, max_year = 224 },
    lines = {
      { who = "xuchu", mood = "fierce", text = "웃통을 벗고 싸워서라도 마초 네놈과 끝장을 보겠다!" },
      { who = "machao", mood = "awe", text = "그야말로 미친 호랑이로구나! 만만치 않은 상대다!" },
    },
    choices = {
      { text = "기세로 정면 승부를 벌인다", effect = { valour = 1, morale = 8 } },
      { text = "진형을 유지하며 엄호한다", effect = { defi = 6, caution = 1 } },
    },
  },
  {
    id = "chengpu_veteran", title = "노장의 조언", year = 208, who = { "chengpu", "zhouyu" },
    cond = { min_year = 195, max_year = 218 },
    lines = {
      { who = "chengpu", mood = "humble", text = "젊은 도독의 재주를 이제야 알겠소. 이 늙은 몸이 기꺼이 따르겠소." },
      { who = "zhouyu", mood = "warm", text = "노장군의 깊은 경험이 있어 강동이 흔들리지 않습니다." },
    },
    choices = {
      { text = "신구의 조화를 다진다", effect = { loyal = 8, morale = 6 } },
      { text = "전열을 재편해 출진한다", effect = { troops = 700 } },
    },
  },
  {
    id = "huanggai_oath", title = "노장의 화선", year = 208, who = { "huanggai", "zhouyu" },
    cond = { min_year = 195, max_year = 216 },
    lines = {
      { who = "huanggai", mood = "resolute", text = "기름과 땔감을 실은 배들이 동남풍을 타고 곧 불을 뿜습니다!" },
      { who = "zhouyu", mood = "fierce", text = "신호를 울려라! 오늘 밤 장강의 물결을 뒤집자!" },
    },
    choices = {
      { text = "화선을 일제히 돌진시킨다", effect = { troops = 900, morale = 8 } },
      { text = "예비 수군으로 측면을 지킨다", effect = { defi = 6, caution = 1 } },
    },
  },
  {
    id = "pangde_coffin", title = "관을 진 출진", year = 219, who = { "pangde", "guanyu" },
    cond = { min_year = 198, max_year = 226 },
    lines = {
      { who = "pangde", mood = "resolute", text = "내 시신을 담을 관을 준비해 두었다. 물러설 생각은 없다!" },
      { who = "guanyu", mood = "respect", text = "무서운 결기를 지닌 적장이구나. 경계를 늦추지 마라!" },
    },
    choices = {
      { text = "결사의 사기를 북돋운다", effect = { morale = 9, valour = 1 } },
      { text = "안전한 진지로 수비전을 편다", effect = { defi = 7, caution = 1 } },
    },
  },
  {
    id = "tianfeng_warning", title = "전풍의 직언", year = 200, who = { "tianfeng", "yuanshao" },
    cond = { min_year = 192, max_year = 206 },
    lines = {
      { who = "tianfeng", mood = "urgent", text = "지금 허창이 비어 있으니 급히 치는 것이 아니라 지구전이 맞습니다!" },
      { who = "yuanshao", mood = "angry", text = "출진 직전에 사기를 꺾는 불길한 소리만 늘어놓느냐!" },
    },
    choices = {
      { text = "쓴소리를 받아들여 대비한다", effect = { caution = 1, farm = 6 } },
      { text = "기세대로 출진을 밀어붙인다", effect = { troops = 800, ambition = 1 } },
    },
  },
  {
    id = "jushou_strategy", title = "저수의 계책", year = 200, who = { "jushou", "yuanshao" },
    cond = { min_year = 192, max_year = 206 },
    lines = {
      { who = "jushou", mood = "calm", text = "강을 건너지 말고 수비를 굳히면 조조의 군량이 먼저 바닥납니다." },
      { who = "yuanshao", mood = "impatient", text = "대군을 이끌고도 겁을 먹어 앉아만 있으란 말이냐!" },
    },
    choices = {
      { text = "군량 보급을 튼튼히 지킨다", effect = { farm = 7, defi = 6 } },
      { text = "적의 정면으로 밀어붙인다", effect = { troops = 800, morale = 4 } },
    },
  },
  {
    id = "sunquan_defense", title = "강동의 균형", year = 217, who = { "sunquan", "lusu" },
    cond = { min_year = 197, max_year = 228 },
    lines = {
      { who = "sunquan", mood = "calm", text = "북쪽의 위와 서쪽의 촉 사이에서 강동의 실리를 잃어서는 안 되오." },
      { who = "lusu", mood = "wise", text = "때로는 한 걸음 양보하는 것이 열 걸음을 얻는 길입니다." },
    },
    choices = {
      { text = "외교와 교역으로 국력을 키운다", effect = { trade = 7, gold = 400 } },
      { text = "수군 정예를 더욱 강화한다", effect = { troops = 800 } },
    },
  },
  {
    id = "jiangwei_taozhou", title = "강유의 북벌 재개", year = 255, who = { "jiangwei", "dengai" },
    cond = { min_year = 204, max_year = 264 },
    lines = {
      { who = "jiangwei", mood = "fierce", text = "도서의 대승처럼 다시 한 번 중원을 흔들어 보이겠다!" },
      { who = "dengai", mood = "calm", text = "서촉의 국력이 한계에 다다랐으니 방어하며 기회를 보겠다." },
    },
    choices = {
      { text = "과감한 공세를 펼친다", effect = { troops = 800, valour = 1 } },
      { text = "둔전과 보급을 보충한다", effect = { farm = 7, caution = 1 } },
    },
  },
  {
    id = "zhonghui_dengai", title = "촉 평정의 경쟁", year = 263, who = { "zhonghui", "dengai" },
    cond = { min_year = 205, max_year = 266 },
    lines = {
      { who = "dengai", mood = "proud", text = "음평의 험로를 넘어 성도 앞에 가장 먼저 닿은 것은 나다!" },
      { who = "zhonghui", mood = "sharp", text = "공적을 독차지하려는 그 오만함을 결코 가만두지 않겠다." },
    },
    choices = {
      { text = "장수 간의 화합을 중재한다", effect = { loyal = 8, legitimacy = 4 } },
      { text = "경쟁을 통해 성과를 높인다", effect = { gold = 500, ambition = 1 } },
    },
  },
  {
    id = "sima_patience", title = "사마의의 은인자중", year = 244, who = { "simayi", "caoshuang" },
    cond = { min_year = 203, max_year = 252 },
    lines = {
      { who = "caoshuang", mood = "arrogant", text = "사마의는 이제 늙어 병상에 누운 무능한 노인일 뿐이다." },
      { who = "simayi", mood = "cold", text = "눈앞의 사치에 취한 자들은 제 발밑의 벼랑을 보지 못하는 법." },
    },
    choices = {
      { text = "은밀히 세력을 결집한다", effect = { cunning = 1, gold = 500 } },
      { text = "안정을 위해 순종을 택한다", effect = { caution = 1, defi = 5 } },
    },
  },
  {
    id = "xunyou_counsel", title = "순유의 숨은 계책", year = 200, who = { "xunyou", "caocao" },
    cond = { min_year = 192, max_year = 216 },
    lines = {
      { who = "xunyou", mood = "calm", text = "큰 소리를 내지 않아도 정확한 수 하나면 전황이 바뀝니다." },
      { who = "caocao", mood = "respect", text = "공달의 열두 가지 기책이 나를 여기까지 이끌었구나." },
    },
    choices = {
      { text = "치밀한 전략을 채택한다", effect = { cunning = 1, trade = 5 } },
      { text = "병력을 신속히 재배치한다", effect = { troops = 700 } },
    },
  },
  {
    id = "diaochan_moon", title = "월하의 탄식", year = 192, who = { "diaochan", "lubu" },
    cond = { min_year = 189, max_year = 199 },
    lines = {
      { who = "diaochan", mood = "sad", text = "구름이 달을 가릴 때처럼, 이 난세에도 작은 빛은 남아 있을까요?" },
      { who = "lubu", mood = "soft", text = "그대의 걱정만은 내가 방천화극으로 반드시 지켜 주겠다." },
    },
    choices = {
      { text = "낭만과 결속을 다진다", effect = { romantic = 1, loyal = 8 } },
      { text = "냉정히 권력을 추구한다", effect = { ambition = 1, gold = 400 } },
    },
  },
  {
    id = "liubei_hanzhong_king", title = "한중왕 즉위", year = 219, who = { "liubei", "zhugeliang" },
    cond = { min_year = 199, max_year = 226 },
    lines = {
      { who = "zhugeliang", mood = "solemn", text = "조조가 위왕에 올랐으니 주공께서도 한중왕의 명분을 세우셔야 합니다." },
      { who = "liubei", mood = "solemn", text = "한실의 불씨를 지킬 책임이 무겁구나. 최선을 다하겠소." },
    },
    choices = {
      { text = "왕업의 정통성을 선포한다", effect = { legitimacy = 8, morale = 8 } },
      { text = "군량과 백성 구휼을 우선한다", effect = { benevolence = 1, farm = 7 } },
    },
  },
  {
    id = "sunquan_wu_emp", title = "동오의 대업", year = 229, who = { "sunquan", "luxun" },
    cond = { min_year = 202, max_year = 250 },
    lines = {
      { who = "sunquan", mood = "proud", text = "이제 강동의 깃발 아래 천하 삼분의 한 축을 온전히 세웠소!" },
      { who = "luxun", mood = "calm", text = "내실을 다지며 백성을 편안히 하는 것이 오래가는 제국의 길입니다." },
    },
    choices = {
      { text = "상업과 수군을 크게 일으킨다", effect = { trade = 8, gold = 500 } },
      { text = "제국의 정통성을 공고히 한다", effect = { legitimacy = 8, morale = 6 } },
    },
  },

  -- ---- MC8: 소설 유명 장면 22종 추가 ----
  {
    id = "fancheng_night_battle", title = "번성 야전", year = 219, who = { "guanyu", "caoren" },
    cond = { min_year = 200, max_year = 225 },
    lines = {
      { who = "guanyu", mood = "fierce", text = "어둠이 짙고 안개가 자욱하니, 바로 성문을 들이칠 호기다!" },
      { who = "caoren", mood = "wary",   text = "관우의 공세가 맹렬하다! 횃불을 밝혀 성벽을 빈틈없이 지켜라!" },
      { who = "guanyu", mood = "proud",  text = "한밤중의 함성이 북녘 하늘까지 울려 퍼지게 하라." },
    },
    choices = {
      { text = "야습을 강행해 기세를 꺾는다", effect = { morale = 7, troops = 600 } },
      { text = "포위망을 굳히며 수공을 기다린다", effect = { caution = 1, defi = 6 } },
    },
  },
  {
    id = "sishui_huaxiong", title = "사수관 온주참화웅", year = 190, who = { "guanyu", "huaxiong", "caocao" },
    cond = { min_year = 189, max_year = 200 },
    lines = {
      { who = "caocao",   mood = "respect", text = "이 뜨거운 술을 마시고 나가십시오, 운장!" },
      { who = "guanyu",   mood = "calm",    text = "술은 그대로 두십시오. 잠시 다녀와서 마시겠습니다." },
      { who = "huaxiong", mood = "shock",   text = "어디서 온 무명의 마궁수냐! 아, 악!" },
    },
    choices = {
      { text = "관우의 용맹을 전군에 널리 알린다", effect = { morale = 8, legitimacy = 3 } },
      { text = "이 틈을 타 사수관 총공세를 명한다", effect = { troops = 700, valour = 1 } },
    },
  },
  {
    id = "guanyu_guoyu_mistake", title = "관우의 수유현 과오 고백", year = 219, who = { "guanyu", "guanping" },
    cond = { min_year = 205, max_year = 225 },
    lines = {
      { who = "guanyu",   mood = "solemn", text = "방비에 소홀했고 자만심이 눈을 가렸구나. 나의 허물을 어찌 숨기겠느냐." },
      { who = "guanping", mood = "sad",    text = "아버님, 지금이라도 군령을 바로잡아 후방의 균열을 막아야 합니다." },
      { who = "guanyu",   mood = "calm",   text = "옳다. 패착을 인정하는 것에서 다시 싸울 힘이 시작된다." },
    },
    choices = {
      { text = "군율을 추스르고 형주 수비에 전념한다", effect = { caution = 1, defi = 8 } },
      { text = "정예만 이끌고 정면 돌파를 감행한다", effect = { valour = 1, morale = 5 } },
    },
  },
  {
    id = "pangde_water_coffin", title = "방덕의 수중관 결전", year = 219, who = { "pangde", "guanyu" },
    cond = { min_year = 205, max_year = 225 },
    lines = {
      { who = "pangde", mood = "fierce", text = "물이 차올라도 한 발짝도 물러서지 않겠다! 관우의 목을 베거나 내가 죽거나 둘뿐이다!" },
      { who = "guanyu", mood = "respect", text = "진정한 장부의 기개구나. 생포하여 뜻을 묻고 싶을 정도다." },
      { who = "pangde", mood = "proud",  text = "위나라의 장수는 결코 굽히지 않는다!" },
    },
    choices = {
      { text = "제방을 터뜨려 적진을 완전히 가둔다", effect = { cunning = 1, morale = 6 } },
      { text = "방덕의 절개를 기려 장중히 맞선다", effect = { benevolence = 1, legitimacy = 3 } },
    },
  },
  {
    id = "ganning_baima_raid", title = "감녕의 백기 야습", year = 213, who = { "ganning", "sunquan" },
    cond = { min_year = 200, max_year = 230 },
    lines = {
      { who = "ganning", mood = "grin",  text = "주공, 백 명의 결사대와 거위 깃털만 주십시오. 적의 잠든 영채를 뒤집어 놓고 오겠습니다!" },
      { who = "sunquan", mood = "proud", text = "조조에게 장료가 있다면 내게는 흥패가 있구나!" },
      { who = "ganning", mood = "fierce", text = "단 한 명도 잃지 않고 돌아오겠습니다!" },
    },
    choices = {
      { text = "전군에 북을 울려 야습을 엄호한다", effect = { morale = 8, valour = 1 } },
      { text = "귀환할 퇴로와 수군을 단단히 배치한다", effect = { caution = 1, defi = 6 } },
    },
  },
  {
    id = "zhuge_six_qishan", title = "제갈량 육출기산", year = 234, who = { "zhugeliang", "jiangwei" },
    cond = { min_year = 210, max_year = 240 },
    lines = {
      { who = "zhugeliang", mood = "solemn", text = "여섯 번째 기산 출병이다. 몸은 고단하나 선제의 유지를 어찌 저버리겠는가." },
      { who = "jiangwei",   mood = "loyal",  text = "승상, 신이 선봉에 서서 반드시 관중의 문을 열어 젖히겠습니다." },
      { who = "zhugeliang", mood = "calm",   text = "서두르지 말고 보급선부터 굳혀라. 이번 싸움은 긴 싸움이다." },
    },
    choices = {
      { text = "둔전을 펼쳐 장기 북벌 태세를 갖춘다", effect = { farm = 8, caution = 1 } },
      { text = "기병을 앞세워 관중을 급습한다", effect = { troops = 900, morale = 5 } },
    },
  },
  {
    id = "simayi_grave_silence", title = "사마의, 제갈량의 진영을 살피다", year = 234, who = { "simayi", "zhanghe" },
    cond = { min_year = 210, max_year = 240 },
    lines = {
      { who = "simayi",  mood = "wary",  text = "버려진 진영과 수레, 쌓인 풀을 보라. 제갈량은 진정 천하의 기재였구나." },
      { who = "zhanghe", mood = "shock", text = "이미 물러간 뒤인데도 이토록 법도가 정연할 수 있단 말입니까?" },
      { who = "simayi",  mood = "calm",  text = "죽은 공명이 산 중달을 쫓아낸다는 말이 헛되지 않겠군." },
    },
    choices = {
      { text = "추격을 멈추고 관중 방어를 강화한다", effect = { caution = 1, defi = 8 } },
      { text = "병법을 배우며 군율을 전면 정비한다", effect = { cunning = 1, morale = 5 } },
    },
  },
  {
    id = "wuzhang_defense", title = "오장원 방어전", year = 234, who = { "zhugeliang", "simayi" },
    cond = { min_year = 210, max_year = 245 },
    lines = {
      { who = "zhugeliang", mood = "calm",  text = "오장원의 높은 지형을 잡고 진을 굳혀라. 사마의가 섣불리 오르지 못할 것이다." },
      { who = "simayi",     mood = "sharp", text = "높은 언덕을 끼고 버티는구나. 보급이 마를 때까지 꼼짝도 하지 않겠다." },
      { who = "zhugeliang", mood = "sigh",  text = "한 번만 더 결전을 허락한다면 승부를 가릴 수 있으련만..." },
    },
    choices = {
      { text = "수비를 굳히며 적의 빈틈을 기다린다", effect = { defi = 10, caution = 1 } },
      { text = "야간 화공으로 적진에 혼란을 준다", effect = { morale = 6, gold = -150 } },
    },
  },
  {
    id = "xiangfan_siege", title = "양양·번성 포위전", year = 219, who = { "guanyu", "caoren", "lvmeng" },
    cond = { min_year = 200, max_year = 225 },
    lines = {
      { who = "guanyu", mood = "proud", text = "번성만 떨어지면 허도까지 거침없이 진격할 수 있다!" },
      { who = "caoren", mood = "fierce", text = "성벽이 무너져도 목숨으로 막겠다! 한 치도 물러서지 마라!" },
      { who = "lvmeng", mood = "wary",  text = "관우가 북쪽만 바라보는 지금이 형주를 취할 유일한 때다." },
    },
    choices = {
      { text = "후방 형주 경계를 먼저 강화한다", effect = { caution = 1, defi = 7 } },
      { text = "총공세로 번성 함락을 밀어붙인다", effect = { morale = 8, troops = 500 } },
    },
  },
  {
    id = "changban_zhangfei_bridge", title = "장판교의 호통", year = 208, who = { "zhangfei", "caocao" },
    cond = { min_year = 195, max_year = 220 },
    lines = {
      { who = "zhangfei", mood = "furious", text = "나는 연인 장익덕이다! 목숨을 건질 자는 감히 다가오지 마라!" },
      { who = "caocao",   mood = "wary",    text = "숲속의 먼지가 심상치 않다. 제갈량의 복병이 틀림없구나! 멈추어라!" },
      { who = "zhangfei", mood = "grin",    text = "하하! 다리 위에서 크게 외친 한마디에 대군이 주춤하는구나!" },
    },
    choices = {
      { text = "다리를 끊어 추격의 싹을 자른다", effect = { defi = 8, morale = 6 } },
      { text = "기세를 몰아 역습을 준비한다", effect = { valour = 1, troops = 600 } },
    },
  },
  {
    id = "hefei_zhangliao_legend", title = "소요진의 위명", year = 215, who = { "zhangliao", "sunquan" },
    cond = { min_year = 200, max_year = 230 },
    lines = {
      { who = "zhangliao", mood = "fierce", text = "팔백 기병으로 십만 대군의 허리를 꿰뚫겠다! 나를 따르라!" },
      { who = "sunquan",   mood = "shock",  text = "장료의 기세가 번개 같구나! 다리 건너로 급히 물러서라!" },
      { who = "zhangliao", mood = "proud",  text = "오늘부터 강동의 아이들은 내 이름만 들어도 울음을 그치리라!" },
    },
    choices = {
      { text = "정예 기병을 더욱 단련한다", effect = { morale = 10, valour = 1 } },
      { text = "성벽을 보강해 장기 방어에 대비한다", effect = { defi = 8, caution = 1 } },
    },
  },
  {
    id = "hanzhong_dingjunshan", title = "정군산의 승전", year = 219, who = { "huangzhong", "fazheng" },
    cond = { min_year = 200, max_year = 225 },
    lines = {
      { who = "fazheng",    mood = "sharp",  text = "지금이 적진의 해이해진 틈입니다! 산 위에서 단숨에 쏟아져 내리십시오!" },
      { who = "huangzhong", mood = "fierce", text = "늙었다고 비웃는 자들에게 이 늙은이의 큰 칼맛을 보여 주마!" },
      { who = "fazheng",    mood = "joy",    text = "정군산을 취했으니 한중의 패권이 우리 손에 떨어졌습니다!" },
    },
    choices = {
      { text = "승세를 몰아 한중 전역을 평정한다", effect = { morale = 9, legitimacy = 4 } },
      { text = "노장 황충을 크게 포상한다", effect = { loyal = 10, popularity = 4 } },
    },
  },
  {
    id = "xiapi_water_flood", title = "하비 수공", year = 198, who = { "caocao", "guojia", "lubu" },
    cond = { min_year = 190, max_year = 210 },
    lines = {
      { who = "guojia", mood = "calm",    text = "기수와 사수의 물길을 틀어 하비성을 잠그면 여포도 제 풀에 꺾일 것입니다." },
      { who = "caocao", mood = "smile",   text = "봉효의 계책이 하늘의 뜻과 맞닿아 있구나. 즉시 물길을 열라!" },
      { who = "lubu",   mood = "furious", text = "성 안이 물바다가 되었구나! 술과 여자 때문에 때를 놓쳤도다!" },
    },
    choices = {
      { text = "수공을 끝까지 밀어붙여 항복을 받는다", effect = { cunning = 1, morale = 6 } },
      { text = "병력 손실을 줄이며 포위를 유지한다", effect = { caution = 1, farm = 5 } },
    },
  },
  {
    id = "guandu_xuyou_defection", title = "허유의 투항과 계책", year = 200, who = { "caocao", "xuyou", "yuanshao" },
    cond = { min_year = 194, max_year = 212 },
    lines = {
      { who = "xuyou",  mood = "proud", text = "맹덕이여, 원소의 군량이 어디에 쌓여 있는지 알고 있소?" },
      { who = "caocao", mood = "joy",   text = "자원이 왔으니 천하가 내 것이로구나! 신발도 못 신고 뛰어나왔소!" },
      { who = "yuanshao", mood = "wary", text = "허유가 떠난 것은 아쉽지만 오소의 수비가 설마 무너지겠느냐." },
    },
    choices = {
      { text = "즉시 오소 기습에 모든 정예를 투입한다", effect = { morale = 9, cunning = 1 } },
      { text = "허유의 진언을 검증한 뒤 신중히 움직인다", effect = { caution = 1, defi = 5 } },
    },
  },
  {
    id = "sunquan_ruxukou_rain", title = "유수구의 빗속 대치", year = 213, who = { "sunquan", "caocao" },
    cond = { min_year = 200, max_year = 230 },
    lines = {
      { who = "caocao",  mood = "respect", text = "아들을 낳으려면 마땅히 손중모와 같아야 하는구나!" },
      { who = "sunquan", mood = "calm",    text = "빗줄기 속에서도 강동의 수군 진형은 단 한 치도 흔들리지 않소." },
      { who = "caocao",  mood = "sigh",    text = "저렇게 단단한 진영은 섣불리 넘보기 어렵다. 물러날 때를 보자." },
    },
    choices = {
      { text = "수군 방비를 강화해 화친을 이끌어낸다", effect = { defi = 8, legitimacy = 3 } },
      { text = "강을 건너 반격의 기회를 노린다", effect = { morale = 6, valour = 1 } },
    },
  },
  {
    id = "fazheng_yizhou_scheme", title = "법정의 익주 취략", year = 214, who = { "fazheng", "liubei" },
    cond = { min_year = 200, max_year = 225 },
    lines = {
      { who = "fazheng", mood = "sharp", text = "익주는 하늘이 내린 땅이나 주인이 유약합니다. 지금 결단하셔야 합니다." },
      { who = "liubei",  mood = "solemn", text = "같은 종실의 땅을 취하자니 천하의 비난이 두렵구려." },
      { who = "fazheng", mood = "calm",  text = "인의는 대업을 이룬 뒤에 베푸는 것이 가장 크게 빛나는 법입니다." },
    },
    choices = {
      { text = "법정의 계책을 받아들여 과감히 출병한다", effect = { cunning = 1, troops = 800 } },
      { text = "민심을 얻은 뒤 평화롭게 귀순을 받는다", effect = { benevolence = 2, popularity = 5 } },
    },
  },
  {
    id = "dengzhi_wu_shu_pact", title = "등지의 오촉 동맹 담판", year = 223, who = { "dengzhi", "sunquan" },
    cond = { min_year = 205, max_year = 240 },
    lines = {
      { who = "sunquan", mood = "sharp", text = "그대의 말대로라면 우리 동오가 촉한과 손을 잡아야 할 까닭이 무엇이오?" },
      { who = "dengzhi", mood = "calm",  text = "서로 돕지 않으면 위나라가 각개격파할 것입니다. 천하를 가르는 계산입니다." },
      { who = "sunquan", mood = "smile", text = "과연 공명이 보낸 사신답구나! 옛 맹약을 다시 잇겠소." },
    },
    choices = {
      { text = "동맹을 공고히 해 공동 전선을 세운다", effect = { legitimacy = 5, gold = 200 } },
      { text = "교역을 열어 국고를 먼저 채운다", effect = { trade = 8, gold = 350 } },
    },
  },
  {
    id = "lusu_jingzhou_loan", title = "노숙의 형주 중재", year = 210, who = { "lusu", "zhouyu", "zhugeliang" },
    cond = { min_year = 198, max_year = 222 },
    lines = {
      { who = "zhouyu",     mood = "furious", text = "유비에게 형주를 빌려주면 호랑이에게 날개를 달아 주는 꼴이오!" },
      { who = "lusu",       mood = "calm",    text = "조조가 북쪽에서 눈을 빛내고 있습니다. 동맹을 깨뜨려선 안 됩니다." },
      { who = "zhugeliang", mood = "smile",   text = "자경의 큰 안목이야말로 강동과 촉한을 함께 살리는 길입니다." },
    },
    choices = {
      { text = "노숙의 중재안을 받아들여 대의를 지킨다", effect = { benevolence = 1, legitimacy = 4 } },
      { text = "군사적 압박을 유지하며 실리를 챙긴다", effect = { gold = 300, caution = 1 } },
    },
  },
  {
    id = "taishici_shending", title = "신정령의 호적수", year = 195, who = { "taishici", "sunce" },
    cond = { min_year = 189, max_year = 210 },
    lines = {
      { who = "sunce",    mood = "grin",  text = "실로 막상막하의 호적수로구나! 오늘 이 싸움이 평생 잊지 못할 것이다!" },
      { who = "taishici", mood = "proud", text = "내 창끝을 이토록 정면으로 받아 낸 자는 그대가 처음이오!" },
      { who = "sunce",    mood = "joy",   text = "훗날 강동을 함께 일으킬 뜻이 있다면 내 손을 잡으시오!" },
    },
    choices = {
      { text = "호적수의 기개를 기려 예를 갖춘다", effect = { loyal = 8, morale = 6 } },
      { text = "전군의 무예를 크게 북돋운다", effect = { valour = 1, troops = 500 } },
    },
  },
  {
    id = "xiahoudun_arrow_eye", title = "하후돈의 발시담정", year = 198, who = { "xiahoudun", "caocao" },
    cond = { min_year = 190, max_year = 215 },
    lines = {
      { who = "xiahoudun", mood = "furious", text = "아버지의 정혈과 어머니의 피로 받은 몸을 어찌 버리겠느냐!" },
      { who = "caocao",    mood = "moved",   text = "원양의 용맹이 천하를 울리는구나. 어서 상처를 치료하고 몸을 추스르라!" },
      { who = "xiahoudun", mood = "fierce",  text = "한쪽 눈을 잃었어도 조공의 적은 단 하나도 놓치지 않겠다!" },
    },
    choices = {
      { text = "전군의 사기를 끌어올린다", effect = { morale = 9, valour = 1 } },
      { text = "후방에서 회복과 내정을 맡긴다", effect = { loyal = 8, farm = 4 } },
    },
  },
  {
    id = "caoren_jiangling_hold", title = "조인의 강릉 사수", year = 209, who = { "caoren", "zhouyu" },
    cond = { min_year = 198, max_year = 225 },
    lines = {
      { who = "zhouyu", mood = "sharp",  text = "조인이 저리 끈질기게 버틸 줄이야. 공성전을 서둘러라!" },
      { who = "caoren", mood = "fierce", text = "적벽의 패배를 딛고 이 강릉성만큼은 반드시 지켜 내겠다!" },
      { who = "caoren", mood = "calm",   text = "병사들을 추슬러 수비선을 정비하라. 버티는 자가 이긴다." },
    },
    choices = {
      { text = "성벽을 끝까지 사수한다", effect = { defi = 10, morale = 5 } },
      { text = "정예를 내보내 포위진을 흔든다", effect = { valour = 1, troops = 500 } },
    },
  },
  {
    id = "yuanshu_false_emperor", title = "원술의 참칭과 몰락", year = 197, who = { "yuanshu", "sunce" },
    cond = { min_year = 192, max_year = 205 },
    lines = {
      { who = "yuanshu", mood = "proud", text = "옥새가 내 손에 있으니 하늘의 뜻이 이미 중가에 내렸노라!" },
      { who = "sunce",   mood = "cold",  text = "대의를 저버린 참칭은 사방의 적만 불러올 뿐입니다. 이제 인연을 끊겠습니다!" },
      { who = "yuanshu", mood = "angry", text = "감히 내게 맞서는 자가 누구냐! 전군, 방어 태세를 갖추라!" },
    },
    choices = {
      { text = "사방의 비난을 무시하고 세를 과시한다", effect = { gold = 300, legitimacy = -6 } },
      { text = "군비를 거두어 수춘 방어에 집중한다", effect = { defi = 7, caution = 1 } },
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
  -- v0.9.3 expanded famous officers (33..42 -> total 42 officers, 14 lines each)
  sunjian = {
    farm    = { "강동의 호랑이도 군량이 차 있어야 포효하는 법이다.", "백성의 수고를 아끼며 곳간을 채워라." },
    trade   = { "좋은 무기와 준마를 사들여 선봉을 더욱 날카롭게 하라.", "물자의 흐름을 잡는 자가 남방을 쥔다." },
    recruit = { "두려움 없는 강동의 용사들이여, 내 뒤를 따르라!", "정예의 기백으로 반역도를 쓸어버리겠다." },
    fortify = { "성벽을 높이 쌓고 야간 경계를 더욱 엄히 하라.", "선제 공격과 견고한 수비가 한 몸이다." },
    search  = { "의리 있고 담대한 무장이 있다면 즉시 데려오너라.", "큰 뜻을 함께할 호걸이 필요하다." },
    battle  = { "강동의 맹호가 앞장선다! 길을 비켜라!", "한 걸음도 물러서지 않고 정면으로 부순다!" },
    idle    = { "아들들이 훌륭히 자라 주어야 가문이 오래가겠지.", "옥새의 빛이 난세의 앞날을 비추는구나." },
  },
  sunce = {
    farm    = { "흥, 군량만 넉넉하면 내 곧장 강동을 다 쓸어 버리겠다!", "빠르게 모으고 빠르게 움직이는 게 내 방식이다." },
    trade   = { "강동의 배들이 넘쳐나니 장사도 시원시원하게 열어라!", "재물이 돌면 젊은이들의 사기도 오른다." },
    recruit = { "나 소패왕 손책과 함께 천하를 달려 보자!", "겁쟁이는 빼고 패기 넘치는 놈만 남아라!" },
    fortify = { "성을 쌓는 동안에도 정찰병은 계속 내보내라.", "방비도 좋지만 기세를 잃지 마라." },
    search  = { "주유처럼 마음 맞는 친구를 더 찾고 싶구나!", "재주 있는 자라면 적장이었어도 품어 주겠다." },
    battle  = { "소패왕이 간다! 적진을 단숨에 갈라 버려라!", "누구든 내 앞을 막으면 창끝에 꿰어 주마!" },
    idle    = { "공근과 함께라면 못 이룰 꿈이 없지!", "세월이 빠르구나. 더 크게 움직여야 한다." },
  },
  taishici = {
    farm    = { "신의를 지키는 군대는 백성과 함께 농사를 돌봅니다.", "넉넉한 양식이 의로운 전쟁의 뿌리입니다." },
    trade   = { "정당한 교역으로 화살과 갑옷을 넉넉히 준비하겠습니다.", "속임수 없는 거래가 신뢰를 낳습니다." },
    recruit = { "충성스럽고 담대한 병사를 길러 선봉에 세우겠습니다.", "약속을 목숨처럼 여기는 자를 뽑으십시오." },
    fortify = { "성문과 망루의 사각지대를 직접 점검했습니다.", "빈틈없는 수비야말로 궁장의 기본입니다." },
    search  = { "어려운 때에도 뜻을 굽히지 않는 선비를 찾겠습니다.", "진정한 무인은 말보다 행동으로 보여 줍니다." },
    battle  = { "대장부가 세상에 태어나 삼척검을 쥐고 큰 공을 세우리라!", "화살 한 발, 창 한 번에 혼을 실어 싸우겠습니다!" },
    idle    = { "어머니께 부끄럽지 않은 아들이 되고 싶습니다.", "손책 공과 나눈 신의를 평생 지키겠습니다." },
  },
  huanggai = {
    farm    = { "이 늙은 몸도 곡식 한 톨 허투루 쓰지 않도록 살피겠소.", "군량이 든든해야 수군도 먼 바다로 나가지." },
    trade   = { "기름과 땔감, 밧줄까지 빠짐없이 챙겨 두시오.", "화공은 미리 준비한 자만 성공하는 법이오." },
    recruit = { "강동의 뱃사람들을 불러 정예 수군으로 단련하겠소!", "늙었어도 젊은이들 못지않게 구슬땀을 흘리리다." },
    fortify = { "강변의 목책과 배수구를 꼼꼼히 정비해 두었소.", "밤안개가 짙을수록 경계를 더 세워야 하오." },
    search  = { "묵묵히 제 몫을 다하는 충직한 장수가 최고요.", "말만 번지르르한 자는 믿지 마시오." },
    battle  = { "기름 실은 배들이 불을 뿜는다! 적선을 태워 버려라!", "이 노장의 마지막 불꽃을 똑똑히 보아라!" },
    idle    = { "손견 공 때부터 지켜 온 강동이다. 끝까지 지키겠소.", "등에 난 상처도 강동을 위한다면 영광이지." },
  },
  chengpu = {
    farm    = { "오랜 세월 싸워 보니 군량과 백성이 결국 최후의 승부요.", "급할수록 차분하게 농정을 다지시오." },
    trade   = { "장비를 아끼고 제때 보충하는 것이 명장의 덕목이오.", "사치스러운 지출은 과감히 줄이시오." },
    recruit = { "경험 많은 병사와 신병을 고르게 섞어 훈련시키시오.", "기율이 서야 위기에서 흔들리지 않소." },
    fortify = { "노장의 경험으로 성벽의 약한 곳을 미리 보강했소.", "한 치의 방심도 허락하지 않겠소." },
    search  = { "젊은 영재들에게 길을 열어 주는 것도 내 몫이지.", "주유 같은 인재가 있어 마음이 든든하오." },
    battle  = { "강동의 기둥인 내가 흔들릴 것 같으냐!", "오랜 전장의 감각으로 승기를 잡겠소!" },
    idle    = { "젊은 장수들과 호흡을 맞추는 것도 즐거운 일이군.", "강동의 평화가 오래 이어지기를 바라오." },
  },
  dianwei = {
    farm    = { "밥만 배부르면 성문 열 개라도 거뜬히 지키겠다!", "병사들이 잘 먹어야 힘도 나는 법이지." },
    trade   = { "무거운 쌍극을 고칠 쇠만 넉넉히 구해 주시오.", "돈 계산은 복잡하지만 힘쓰는 일이라면 맡기시오." },
    recruit = { "힘세고 겁 없는 사내들은 모두 내 뒤로 줄 서라!", "주공을 지키는 일에는 목숨도 아깝지 않다!" },
    fortify = { "성문 앞은 내가 지키겠다. 아무도 걱정 말고 쉬어라.", "두꺼운 문짝 하나면 충분하다!" },
    search  = { "주먹 좀 쓰고 의리 있는 친구라면 언제든 환영이다.", "거짓말쟁이만 아니면 다 좋다." },
    battle  = { "주공께 손대려는 놈은 먼저 내 쌍극을 넘어 보아라!", "으아아! 전위가 길을 연다!" },
    idle    = { "오늘은 주공의 막사 앞을 밤새 지켜야겠군.", "배고프면 힘 빠지니 고기 한 점만 더 주면 좋겠는데." },
  },
  xuchu = {
    farm    = { "밭 갈고 소 몰던 힘으로 곡식 가마니는 거뜬하오!", "배고픈 병사는 싸울 수 없는 법이지." },
    trade   = { "필요한 무구만 튼튼하게 구해 오면 그만이오.", "쓸데없는 사치는 질색이오." },
    recruit = { "우직하고 충직한 사내들만 모아 호위대를 꾸리겠소.", "잔꾀 부리는 놈은 필요 없소." },
    fortify = { "성벽이 무너져도 내가 서 있으면 못 들어온다!", "단단하게 쌓아 두었으니 안심하시오." },
    search  = { "묵직하고 믿을 만한 힘장사가 있으면 데려오시오.", "주공을 배신하지 않을 사람만 고르시오." },
    battle  = { "호후 허저가 왔다! 덤빌 놈은 앞으로 나와라!", "주공의 곁은 한 치도 비워 두지 않겠다!" },
    idle    = { "오늘도 갑옷을 닦고 주공의 명령을 기다리오.", "말이 많아 봐야 실수만 늘 뿐이지." },
  },
  pangde = {
    farm    = { "장병의 양식을 챙기는 일은 전쟁의 절반이라 할 수 있습니다.", "엄격하고 공정하게 배분하십시오." },
    trade   = { "기병의 말굽과 갑옷을 보수할 자재부터 들여오십시오.", "실속 있는 교역이 군세를 지탱합니다." },
    recruit = { "결사의 각오를 지닌 정예만 선발하겠습니다.", "약한 마음은 전장에서 가장 먼저 무너집니다." },
    fortify = { "물러설 곳을 없애고 성채를 철옹성으로 다지겠습니다.", "밤낮으로 경계를 늦추지 않겠습니다." },
    search  = { "절개를 지킬 줄 아는 굳센 무장을 천거합니다.", "이름값보다 신의를 보십시오." },
    battle  = { "관을 지고 나온 이 몸, 죽더라도 물러서지 않는다!", "백마의 기세로 적장의 방패를 가르리라!" },
    idle    = { "충성 한 글자만 지키면 두려울 것이 없습니다.", "오늘도 칼날을 갈며 출진을 기다립니다." },
  },
  tianfeng = {
    farm    = { "군량이 부족하면 아무리 많은 군사도 하루를 못 버팁니다.", "농본을 굳게 세우고 지구전을 준비하십시오." },
    trade   = { "재정을 투명하게 운영하고 낭비를 막아야 합니다.", "나라의 곳간을 함부로 열지 마십시오." },
    recruit = { "병사 수보다 지휘의 일관성과 기강이 먼저입니다.", "무리한 징병은 민심을 잃는 지름길입니다." },
    fortify = { "강을 등지고 수비를 굳히면 적이 먼저 지쳐 쓰러집니다.", "성급한 출병은 반드시 화를 부릅니다." },
    search  = { "쓴소리를 두려워하지 않고 받아들이는 주군이 되어야 합니다.", "진정한 충신은 듣기 좋은 말만 하지 않습니다." },
    battle  = { "적의 기세가 꺾일 때까지 기다렸다가 치는 것이 정석입니다.", "감정으로 움직이지 말고 이치로 싸우십시오." },
    idle    = { "충언이 귀에 거슬려도 끝내 말해야 하는 것이 신하의 도리입니다.", "앞날이 자꾸만 염려되는군요." },
  },
  jushou = {
    farm    = { "풍요로운 들판을 잘 지키면 대업을 이룰 밑천이 됩니다.", "장기전을 바라보며 곡식을 쌓으십시오." },
    trade   = { "교역로가 막히지 않게 지키고 군수를 원활히 돌리십시오.", "물자의 흐름을 읽어야 전황이 보입니다." },
    recruit = { "안팎의 균형을 맞추어 병력을 차근차근 양성하십시오.", "조급함은 병법의 가장 큰 적입니다." },
    fortify = { "요충지 보루를 겹겹이 세워 적의 침공을 막아 내십시오.", "견고한 방비 위에 승리가 쌓입니다." },
    search  = { "재능을 알아보고 권한을 맡기는 도량이 필요합니다.", "의견이 갈릴 때일수록 현명한 결단이 중요합니다." },
    battle  = { "강을 건너기 전에 먼저 보급선과 퇴로부터 점검하십시오.", "차분하게 움직이면 패할 일이 없습니다." },
    idle    = { "간언이 받아들여지지 않아도 나라를 향한 마음은 변치 않습니다.", "묵묵히 최선의 수를 고민합니다." },
  },

}

-- MC8: Expanded victory / defeat / wander / dying lines for famous figures
-- (2~3 lines per situation; also adds full pools for yuanshu and dengzhi)
local MC8_EXTRA_CHAR_LINES = {
  caocao = {
    victory = { "천하가 내 뜻대로 움직이는구나! 승세를 놓치지 마라.", "이 승리를 발판 삼아 중원의 기틀을 더욱 굳히리라.", "잘 싸웠다! 공 있는 자에게는 아낌없이 상을 내리리라." },
    defeat  = { "패배는 쓰리나, 살아 있는 한 다시 판을 뒤집으면 그만이다.", "적의 계책에 한 수 밀렸군. 허점을 복기하고 재정비하라.", "병가지상사에 흔들리지 마라. 나는 아직 끝나지 않았다." },
    wander  = { "비록 잠시 거처를 잃었어도 영웅의 뜻은 꺾이지 않는다.", "바람을 거슬러서라도 다시 깃발을 세울 땅을 찾으리라.", "세상이 나를 알아주지 못한다면 내가 세상을 흔들 뿐이다." },
    dying   = { "인생을 살며 할 일은 다 했노라. 내 뒤에 천하를 맡길 자들이 있기를...", "천명이 다하는구나. 마지막 순간까지 흐트러짐 없이 눈을 감으리라.", "향기와 노래보다 대업의 완성만을 바랐던 세월이었다." },
  },
  liubei = {
    victory = { "하늘이 백성을 굽어살피시어 오늘의 승리를 허락하셨소.", "장수들의 충의와 병사들의 노고 덕분이오. 함께 기뻐합시다.", "이겨서도 교만하지 말고 민심을 먼저 어루만져야 하오." },
    defeat  = { "백성들과 장수들을 또 고생시켰구나... 모두 나의 부덕 탓이오.", "비록 오늘 물러나나, 뜻이 꺾이지 않는 한 길은 다시 열릴 것이오.", "살아남은 이들을 먼저 거두고 다음을 기약합시다." },
    wander  = { "어디에 머물든 인의의 깃발을 잃지 않는다면 따르는 이가 있을 것이오.", "험난한 세월이 길구나. 그래도 동지들이 곁에 있어 든든하오.", "초야를 떠돌아도 백성의 눈물만은 외면할 수 없소." },
    dying   = { "공명, 그리고 여러 형제들... 남은 대업을 부디 부탁하오.", "도원에서 맹세한 날이 어제 같거늘, 이제 먼 길을 떠나는구나.", "백성을 아끼고 선한 뜻을 지켜 주시오. 그것이 마지막 청이오." },
  },
  sunquan = {
    victory = { "강동의 수군과 장수들이 천하에 이름을 떨쳤구나!", "균형을 지키고 때를 기다린 보람이 오늘 결실을 맺었소.", "승리를 굳혀 백성들이 편안히 살 수 있게 하라." },
    defeat  = { "강을 등지고도 밀렸으니 방비를 처음부터 다시 점검하라.", "패전을 두려워 말고 흔들린 군심을 빨리 추스르라.", "조급히 보복하기보다 강동의 내실을 먼저 다지겠소." },
    wander  = { "파도는 거세나 강동의 피가 흐르는 한 다시 일어서리라.", "형님이 열어 주신 뜻을 잊지 않고 때를 기다리겠소.", "험한 바람이 멎는 날, 다시 닻을 올리리라." },
    dying   = { "강동의 사직을 지키기 위해 애쓴 세월이 스쳐 가는구나.", "뒷사람들이 내우외환을 지혜롭게 넘겨 주기를 바라노라.", "이제 형님과 부친 곁으로 돌아가 쉴 때가 되었구나." },
  },
  yuanshu = {
    farm    = { "천자의 자리에 오를 터이니 곡창부터 가득 채워라!", "명문 원씨 가문의 위세에 걸맞은 수확을 거두어라." },
    trade   = { "화려한 비단과 금은보화를 사방에서 거두어들이라.", "돈이 넉넉해야 천하 제후들이 내게 고개를 숙인다." },
    recruit = { "사세삼공의 이름 아래 천하의 병사를 끌어모아라!", "내 깃발 앞에 서는 자는 누구나 부귀영화를 누리리라." },
    fortify = { "수춘을 난공불락의 황도로 다져 놓아라!", "누구도 감히 내 궁성을 넘보지 못하게 막아라." },
    search  = { "재주 있는 선비가 있다면 내 명성을 듣고 스스로 올 것이다.", "나를 받들 인재가 어디 숨어 있는지 두루 살펴보아라." },
    battle  = { "옥새의 주인이 누구인지 저 어리석은 제후들에게 보여 주마!", "내 앞을 막는 자는 모조리 쓸어버려라!" },
    idle    = { "하늘의 뜻이 이미 내게 기울어 있음을 아무도 모르는가!", "사방의 쥐새끼들이 감히 내 위엄을 시기하는구나." },
    victory = { "보라! 하늘이 내게 옥새를 내린 까닭을 알겠느냐!", "원가의 위세 앞에 천하가 무릎 꿇을 날이 멀지 않았다!", "큰 잔치를 열어 이 영광스러운 승리를 축하하라!" },
    defeat  = { "어째서 내 병사들이 감히 적 앞에서 무너진단 말이냐!", "이것은 필시 배신자들의 음모다! 다시 병력을 모아라!", "원술의 이름은 결코 이런 식으로 끝나지 않는다!" },
    wander  = { "한때 천하가 내 앞에 엎드렸거늘, 이제는 갈 곳이 없다니...", "원소 녀석이 나를 돕기만 했어도 이런 꼴은 안 당했을 텐데.", "수춘의 화려한 날들이 꿈결처럼 아득하구나." },
    dying   = { "꿀물 한 모금만 다오... 천자의 목이 타들어 가는구나...", "옥새의 영화가 고작 이리 허망하게 저무는가...", "원가의 영광이 내 눈앞에서 사라지는구나..." },
  },
  lubu = {
    victory = { "천하에 나 여포를 막을 자가 어디 있느냐! 하하하!", "방천화극이 한 번 번쩍이면 적진이 추풍낙엽처럼 쓰러진다!", "내 힘을 똑똑히 보았으면 당장 항복해라!" },
    defeat  = { "칫, 수가 모자랐을 뿐이다! 일기토였다면 어림도 없다!", "다음번엔 적토마를 몰아 단숨에 숨통을 끊어 놓으마!", "어리석은 모사들 때문에 내 무용이 빛을 바랬구나." },
    wander  = { "내 무예만 있으면 어느 제후가 나를 마다하겠느냐!", "적토마와 함께라면 천하 어디든 내 집이나 다름없다.", "변덕스러운 세상에 믿을 것은 오직 내 두 팔뿐이다." },
    dying   = { "비겁한 놈들... 정정당당히 칼로 맞붙지 못하고...", "초선이여, 마지막으로 그대 얼굴이 떠오르는구나...", "천하무쌍 여봉선이 이리 허무하게 지는가..." },
  },
  diaochan = {
    victory = { "아름다운 승리가 찾아왔으나, 그 뒤의 눈물도 잊지 마소서.", "난세 속에서도 작은 희망의 불꽃이 피어났군요.", "부디 이 승리가 평화의 밑거름이 되기를 빕니다." },
    defeat  = { "달빛마저 흐려지는 밤이로군요. 너무 상심하지 마소서.", "쓰러진 이들을 어루만져 주어야 다시 일어설 수 있습니다.", "운명의 바람이 매서워도 마음을 놓지 마소서." },
    wander  = { "구름처럼 떠도는 몸이나, 밤하늘의 달은 늘 같은 자리에 있군요.", "고달픈 길 위에서도 사람의 온기는 잊지 않겠습니다.", "어느 하늘 아래에 있든 제 할 일을 묵묵히 해내겠습니다." },
    dying   = { "달이 지기 전에 마지막 기도를 올려야겠군요.", "피비린내 나는 난세가 부디 끝나기를 바랍니다.", "향기로운 봄날처럼 평온한 세상이 오기를..." },
  },
  fazheng = {
    victory = { "계산대로 맞아떨어졌습니다! 승세를 놓치지 말고 몰아치십시오.", "적의 허점을 찌른 통쾌한 승리입니다.", "은혜는 반드시 갚고 원한도 잊지 않는 법이지요." },
    defeat  = { "이 패배의 책임을 똑똑히 기억해 두겠습니다. 반드시 되갚아 주지요.", "계획에 어긋난 변수를 찾아내어 다음 수를 짜야 합니다.", "잠시 물러나되 칼날은 더 날카롭게 벼려 두십시오." },
    wander  = { "주인을 잘못 만나 재주를 썩히느니 스스로 길을 찾겠습니다.", "제 계책을 알아볼 혜안 있는 군주가 어딘가에는 있겠지요.", "난세일수록 영리한 자가 살아남는 법입니다." },
    dying   = { "조금만 더 살았더라면 천하의 판도를 더 크게 흔들었을 텐데...", "한중의 승전을 기억하며 기꺼이 눈을 감겠습니다.", "주공, 제 빈자리를 잘 채우시길 바랍니다..." },
  },
  pangtong = {
    victory = { "봉추의 계책이 아직 녹슬지 않았구려! 통쾌한 승리요!", "어리석은 적들이 스스로 함정에 걸려들었습니다.", "한 번 웃고 지나가기엔 꽤 훌륭한 한 수였지요." },
    defeat  = { "허허, 방심한 틈을 찔렸구려. 이 몸도 아직 멀었습니다.", "계획이 틀어졌으면 미련 없이 새 판을 짜면 됩니다.", "운이 따르지 않을 땐 억지로 밀어붙이지 않는 게 상책이지요." },
    wander  = { "산속의 봉황처럼 잠시 쉬며 천하의 흐름을 구경하지요.", "외모만 보고 사람을 판단하는 곳엔 오래 머물기 싫습니다.", "술 한 병과 책 한 권이면 어디든 나쁘지 않소." },
    dying   = { "낙봉파라... 이름 그대로 봉황이 이곳에서 떨어지는구나...", "와룡이 내 몫까지 대업을 마무리해 주기를...", "조금 일찍 무대에서 내려가는군..." },
  },
  dengzhi = {
    farm    = { "백성의 곳간이 든든해야 외교에서도 당당할 수 있습니다.", "농사를 소홀히 하지 않고 국력을 길러야 합니다." },
    trade   = { "동맹국과의 교역로를 열어 두어 물자를 풍성하게 하십시오.", "신의를 지키는 상거래가 오랜 우호의 바탕입니다." },
    recruit = { "군비가 받쳐 주어야 담판에서도 물러서지 않을 수 있습니다.", "정예 병력을 길러 나라의 기둥을 세우십시오." },
    fortify = { "변방의 성채를 굳게 지키며 외교의 여지를 넓히십시오.", "단단한 방어는 곧 가장 설득력 있는 언변입니다." },
    search  = { "신중하고 언변이 뛰어난 인재를 조정에 불러 모으십시오.", "사람의 마음을 움직이는 재주야말로 큰 자산입니다." },
    battle  = { "싸워야 할 때는 과감히 나서고, 멈춰야 할 때는 지혜롭게 멈추십시오.", "대의와 실리를 함께 바라보며 진격하십시오." },
    idle    = { "동맹의 끈이 느슨해지지 않도록 사신의 발걸음을 멈추지 않겠습니다.", "오랜 수호의 길은 신의와 균형 위에 서 있습니다." },
    victory = { "신의와 지략이 어우러진 값진 승리입니다!", "전장의 기세를 외교의 승리로까지 이어 가겠습니다.", "주공의 이름이 사방에 더욱 높이 드날리겠습니다." },
    defeat  = { "전세가 불리해도 기죽지 마십시오. 협상으로 시간을 벌 수 있습니다.", "지금은 피해를 줄이고 동맹을 다잡을 때입니다.", "한 번의 패배로 대국을 그르쳐서는 안 됩니다." },
    wander  = { "나라의 위신을 지키며 새로운 길을 모색하겠습니다.", "변방의 바람이 차가워도 신의만은 잃지 않겠습니다.", "기회가 다시 올 때까지 뜻을 갈고닦겠습니다." },
    dying   = { "평생 검과 혀로 나라를 지키려 했으니 여한이 없습니다.", "동맹이 오래 이어져 백성들이 평안하기를...", "마지막까지 품위를 잃지 않고 떠나겠습니다." },
  },
  zhouyu = {
    victory = { "거문고 선율처럼 매끄러운 승리였소! 강동의 이름을 높였군!", "적의 함대를 한순간에 무너뜨렸으니 통쾌하기 그지없소.", "이 기세로 천하의 중심을 향해 나아갑시다." },
    defeat  = { "분하구나... 내 계책이 완벽했다고 믿었건만!", "제갈량 녀석이 또 한 수 앞을 내다본 것인가...", "피가 거꾸로 솟아오르나, 결코 무릎 꿇지 않으리라." },
    wander  = { "강동의 물빛이 그리운 날이구나. 잠시 마음을 가라앉히자.", "풍류와 지략이 통하는 곳이라면 어디서든 빛날 수 있소.", "하늘이 주유에게 다시 기회를 줄 날이 오겠지." },
    dying   = { "하늘이여, 어찌 주유를 낳고 또 제갈량을 낳으셨나이까...", "노숙에게 뒷일을 맡기노라. 강동을 지켜 주시오...", "소교야, 먼저 떠나는 나를 용서하오..." },
  },
  lusu = {
    victory = { "대국적인 안목과 동맹의 힘이 오늘의 승리를 이끌었습니다.", "무리하지 않고 승기를 잡았으니 백성들에게도 다행입니다.", "이 기세를 평화와 안정으로 이어 갑시다." },
    defeat  = { "형주와 강동의 균형이 흔들리는군요. 서둘러 수습해야 합니다.", "눈앞의 손실보다 앞으로의 판세를 먼저 살펴보십시오.", "마음을 넓히고 다시 손을 잡을 길을 찾겠습니다." },
    wander  = { "어지러운 세상이나 신의를 지키며 걸어가면 길이 열립니다.", "큰 뜻을 품은 군주를 만나 다시 보필하고 싶습니다.", "변함없는 진심만이 난세를 건너는 다리입니다." },
    dying   = { "천하삼분의 기틀이 흔들리지 않기를 간절히 바랍니다.", "주공, 부디 촉한과의 화의를 오래 유지해 주십시오...", "해야 할 도리를 다했으니 편히 쉬겠소." },
  },
  luxun = {
    victory = { "조급함을 버리고 때를 기다린 보람이 있었습니다.", "불길이 강과 숲을 가로지르며 적진을 삼켰군요.", "승리에 취하지 않고 곧바로 수비 태세를 갖추겠습니다." },
    defeat  = { "제가 적의 움직임을 미처 다 읽지 못했습니다. 죄송합니다.", "후퇴할 때를 아는 것도 승리를 준비하는 일입니다.", "피해를 최소화하고 강동의 병력을 보존하십시오." },
    wander  = { "책을 읽고 때를 기다리니 조급할 것이 없습니다.", "젊다고 얕보는 이들이 사라질 날이 곧 올 것입니다.", "조용한 강가에서 다음 국면을 그려 보지요." },
    dying   = { "강동의 충신으로 살았으니 부끄러움이 없습니다.", "주공의 의심 속에서도 끝내 충심을 잃지 않았습니다...", "부디 현명한 정사를 펴서 오나라를 지켜 주소서." },
  },
  taishici = {
    victory = { "내 활과 창이 주공의 길을 활짝 열어 젖혔소!", "통쾌한 승리다! 강동의 사기가 하늘을 찌르는군!", "다음 전장에서도 가장 먼저 선봉에 서겠소!" },
    defeat  = { "억울하구나! 내 몸이 성했더라면 쉽게 물러서지 않았을 텐데.", "상처를 추스르고 다시 칼날을 벼르겠소.", "패배를 교훈 삼아 더욱 단단해지리라." },
    wander  = { "어머니를 모시고 의리를 지키는 길이라면 어디든 떳떳하오.", "진정으로 뜻을 나눌 주군을 기다리며 몸을 단련하겠소.", "활시위를 당길 날이 반드시 다시 오리라." },
    dying   = { "사나이 대장부가 세상에 태어나 삼척검을 들고 천자의 공을 세우지 못하다니...", "주공, 부디 강동의 큰뜻을 끝까지 이루어 주시오...", "이대로 눈을 감기가 아쉽고 또 아쉽구나..." },
  },
  xiahoudun = {
    victory = { "내 한쪽 눈이 똑똑히 지켜보았다! 완승이로다!", "조공의 깃발 아래 무릎 꿇지 않을 적이 어디 있겠느냐!", "뒤처지지 말고 승세를 끝까지 밀어붙여라!" },
    defeat  = { "피가 끓어오르는구나! 당장 다시 치고 나가 설욕하겠다!", "내 눈이 남아 있는 한 패배를 인정할 수 없다.", "진형을 추슬러 재반격할 준비를 서둘러라!" },
    wander  = { "조공과 함께 걸은 길인데 잠시 떨어져 있다니 마음이 무겁구나.", "어디에 있든 위나라의 창끝은 무뎌지지 않는다.", "다시 부름이 오는 날 제일 먼저 달려가겠다." },
    dying   = { "평생 조공의 곁을 지켰으니 장부로서 여한이 없다.", "눈 하나쯤 바쳐도 아깝지 않은 충의의 세월이었다...", "먼저 가서 조공과 장수들을 기다리겠노라." },
  },
  caoren = {
    victory = { "성벽을 굳게 지키니 결국 적의 기세가 먼저 꺾였구나!", "묵묵히 버틴 병사들의 공이 가장 크다.", "수비에서 시작된 승리가 가장 단단한 법이다." },
    defeat  = { "내 힘이 부족해 요충지를 지키지 못했구나. 면목이 없다.", "살아남은 병력을 수습해 다음 방어선을 세우겠다.", "결코 이대로 무너지지 않는다." },
    wander  = { "거처를 잃었어도 위씨 일족의 긍지는 변치 않는다.", "주군께서 다시 부르실 날을 묵묵히 기다리겠다.", "흔들리지 않는 방패처럼 때를 기다리리라." },
    dying   = { "강릉과 번성의 성벽 위에서 보낸 날들이 자랑스럽구나.", "조정의 안위를 맡기고 이제 조용히 눈을 감으리라...", "남은 일족이 대업을 이어 주기를..." },
  },
  sunce = {
    victory = { "강동의 소패왕이 가는 곳마다 적진이 무너지는구나!", "하하! 주유, 우리가 또 한 번 천하를 놀라게 했소!", "이 기세로 더 넓은 땅을 향해 질주하자!" },
    defeat  = { "젠장, 내 기세가 너무 앞섰나! 하지만 금방 되갚아 주겠다!", "피가 식기 전에 다시 칼을 들겠다!", "이 정도 패배로 강동의 불꽃이 꺼질 성싶으냐!" },
    wander  = { "바람처럼 자유롭게 달리며 다시 세력을 일으킬 뿐이지.", "손가의 이름은 결코 작은 울타리에 갇히지 않는다.", "새벽이 밝기 전에 강동으로 건너가 판을 바꾸리라." },
    dying   = { "중모야, 강동을 맡긴다. 안팎의 일은 장소와 주유에게 묻거라...", "짧지만 불꽃같이 타오른 생애였다. 아쉽지 않구나...", "주유여, 부디 내 동생을 잘 보좌해 주시오..." },
  },
  guanyu = {
    victory = { "이 관운장의 청룡언월도 앞에 대적할 자가 없었소!", "형님께 이 승전의 기쁜 소식을 전하러 가겠소.", "승리해도 의리를 저버리지 않는 것이 진정한 무장이오." },
    defeat  = { "내 자만이 화를 불렀구나... 뼈아픈 교훈이오.", "죽는 날까지 의리만은 꺾이지 않을 것이오.", "남은 병사들을 챙겨 다시 전열을 가다듬겠소." },
    wander  = { "형님의 소식이 들려온다면 천 리 길이라도 달려가겠소.", "아무리 험한 길이라도 적토마와 함께라면 두렵지 않소.", "몸은 떠돌아도 마음은 언제나 도원에 있소." },
    dying   = { "형님, 익덕아... 먼저 떠나는 이 아우를 기다려 주오...", "부귀도 목숨도 의리보다 무겁지 않았소이다.", "푸른 하늘이여, 이 관운장의 충정을 굽어살피소서..." },
  },
  zhangfei = {
    victory = { "으하하! 이 장익덕의 장팔사모 맛을 똑똑히 보았느냐!", "통쾌하다! 오늘 밤은 큰 항아리로 술을 마셔야겠다!", "덤빌 놈 있으면 더 나와 봐라!" },
    defeat  = { "젠장! 술이 과했나, 분해서 잠이 안 오는구나!", "다음에 만나면 단숨에 배때기를 뚫어 버리겠다!", "형님 뵐 면목이 없구나... 정신 똑바로 차리자!" },
    wander  = { "형님 곁이 아니면 어디서 자든 잠이 오지 않누나!", "이 주먹과 창만 있으면 천하 어디든 문제없다!", "형님, 얼른 다시 뭉쳐서 한바탕 휘저읍시다!" },
    dying   = { "형님... 먼저 가서 죄송하오... 술 한 잔만 그리운...", "억울하고 분하구나... 눈을 감지 못하겠다...", "운장 형님 곁으로 달려가야겠소..." },
  },
  zhaoyun = {
    victory = { "주공의 명령을 한 치의 어긋남도 없이 완수했습니다!", "모두가 힘을 합친 덕분에 피해가 적었습니다.", "승리 뒤에도 경계를 늦추지 않겠습니다." },
    defeat  = { "제 능력이 모자라 전선을 지켜 내지 못했습니다.", "후방을 엄호하며 끝까지 퇴각을 책임지겠습니다.", "흔들리지 않는 창끝으로 다음 전투를 준비하겠습니다." },
    wander  = { "오직 충의의 뜻을 알아주는 군주를 찾아 걸어가겠습니다.", "어느 하늘 아래서도 청렴한 절개를 잃지 않겠습니다.", "검을 닦으며 다시 쓰일 날을 조용히 기다립니다." },
    dying   = { "평생 백은갑옷에 한 점 부끄럼 없는 길을 걸었습니다.", "주공의 대업과 촉한의 백성들이 부디 평안하기를...", "이제 모든 임무를 내려놓고 편히 쉬겠습니다..." },
  },
  zhugeliang = {
    victory = { "예상한 범위 안에서 매끄럽게 마무리되었습니다.", "장수들의 노고를 치하하되, 방심의 싹은 즉시 잘라내십시오.", "이 승리를 천하 안정을 위한 디딤돌로 삼겠습니다." },
    defeat  = { "이 패배는 온전히 신의 불찰입니다. 벌을 달게 받겠습니다.", "실패의 원인을 냉정히 분석해 다음 출병에 반영하겠습니다.", "국력이 상했으니 백성을 먼저 쉬게 해야 합니다." },
    wander  = { "초려로 돌아가 밭을 갈고 책을 읽어도 뜻은 변치 않습니다.", "천하가 어지러우나 바른 때가 오면 다시 나설 것입니다.", "조용한 산바람 속에서 천하의 계책을 가다듬고 있소." },
    dying   = { "별이 지는구나... 북벌의 대업을 끝내 이루지 못해 한스럽도다...", "강유여, 내 병법과 뜻을 이어받아 끝까지 노력하거라...", "몸이 흩어져도 촉한을 향한 마음은 영원하리라..." },
  },
  simayi = {
    victory = { "서두르지 않고 기다린 자가 결국 웃게 되는 법이지.", "허점을 보인 적을 침착하게 베었을 뿐이오.", "이 승리를 조용히 다음 포석으로 이어 가겠소." },
    defeat  = { "허허, 한 번 물러나는 것이 끝을 뜻하는 것은 아니지.", "참고 견디는 힘이야말로 나의 가장 날카로운 무기요.", "적들이 승리에 취해 있을 때가 바로 우리의 기회요." },
    wander  = { "누워 있는 듯 보여도 나의 눈과 귀는 늘 열려 있소.", "때가 오기 전까지는 결코 발톱을 드러내지 않겠소.", "시간은 결국 인내하는 자의 편이 될 것이오." },
    dying   = { "기나긴 은인자중의 세월이 이제야 막을 내리는구나...", "사마씨의 앞날을 사마사와 사마소에게 맡기노라...", "천하의 흐름이 결국 우리 가문으로 기울었도다..." },
  },
}

for cid, cmap in pairs(MC8_EXTRA_CHAR_LINES) do
  M.CHAR_LINES[cid] = M.CHAR_LINES[cid] or {}
  for ctx, lines in pairs(cmap) do
    M.CHAR_LINES[cid][ctx] = M.CHAR_LINES[cid][ctx] or {}
    for _, ln in ipairs(lines) do
      M.CHAR_LINES[cid][ctx][#M.CHAR_LINES[cid][ctx] + 1] = ln
    end
  end
end

-- v0.9.1 Trait-driven random monologues (6 axes)
M.TRAIT_MONOLOGUES = {
  ambition    = { "더 큰 무대가 기다리고 있소. 언제까지 이 자리에 머무를 수는 없지.", "천하의 흐름은 대담하게 쥐는 자에게 기울게 마련이오." },
  valour      = { "몸이 근질근질하구나! 언제쯤 다시 전장에 나설 수 있겠소?", "사내대장부가 칼을 쥐었으면 뜻은 높고 걸음은 거침없어야지." },
  cunning     = { "보이는 수가 다가 아닙니다. 한 수 더 앞을 내다보십시오.", "적의 움직임 뒤에 숨은 의도를 읽으면 길이 열립니다." },
  benevolence = { "백성의 한숨 소리가 들리지 않습니까? 조금 더 따뜻이 살펴 주십시오.", "전쟁보다 사람을 살리는 일이 더 큰 승리입니다." },
  romantic    = { "달빛 아래 거문고 한 가락이면 시름도 잠시 잊히겠군요.", "풍류와 의리가 없는 천하라면 얻은들 무슨 의미가 있겠소." },
  caution     = { "서두르다가 그르치는 일을 수없이 보았습니다. 한 번 더 점검하십시오.", "돌다리도 두드려 보고 건너는 것이 장기전의 비결입니다." },
}

-- v0.9.5 Seasonal, war-state, captive, and unassigned ambient lines
M.SEASON_LINES = {
  ["봄"]   = {
    "봄바람이 불어오니 파종과 징병을 함께 살필 때입니다.",
    "얼었던 강이 녹아 행군로가 열리고 있습니다.",
    "씨앗을 뿌리는 손길이 바쁩니다. 올가을 군량은 걱정 없겠습니다.",
    "춘궁기가 오기 전에 백성들의 굶주림을 먼저 덜어 주십시오.",
  },
  ["여름"] = {
    "무더위가 심합니다. 병사들의 식수와 휴식을 챙기십시오.",
    "장마에 대비해 성벽과 제방을 점검해야 합니다.",
    "병영에 열병이 돌지 않도록 위생과 약재를 미리 챙기십시오.",
    "소나기가 잦아 보급 수레가 진창에 빠지기 쉽습니다.",
  },
  ["가을"] = {
    "결실의 계절입니다. 곳간을 채우고 군비를 정비할 호기입니다.",
    "서늘한 바람이 불어 원정을 떠나기 좋은 철이군요.",
    "황금빛 들판을 지키려면 국경 수비를 한층 더 조여야 합니다.",
    "추수가 끝나면 병사들의 사기가 오르고 행군도 수월해집니다.",
  },
  ["겨울"] = {
    "한겨울 추위가 매섭습니다. 무리한 원정보다 내실이 우선입니다.",
    "눈보라가 치니 보급선과 난방에 각별히 신경 쓰십시오.",
    "얼어붙은 강은 뜻밖의 기습로가 될 수 있습니다. 밤샘 경계를 서십시오.",
    "긴 겨울밤 동안 장수들의 마음을 다독이고 내년 계책을 세우십시오.",
  },
}

M.WAR_LINES = {
  "전선이 열려 있습니다. 방어와 보급의 균형을 잃지 마십시오.",
  "적의 첩자가 근처를 맴돌고 있습니다. 경계를 강화하십시오.",
  "오래된 전쟁으로 병사들이 지쳐 갑니다. 포상과 휴식을 고려하십시오.",
  "승전보가 이어질수록 방심을 경계해야 합니다.",
  "병참이 끊기면 대군도 하루아침에 무너집니다.",
  "인근 제후의 동태를 살피며 뒤통수를 노리는 자가 없는지 보십시오.",
  "전쟁터의 민심을 잃으면 성을 얻어도 오래 지키지 못합니다.",
  "노련한 척후병을 앞세워 매복부터 확인하는 것이 정석입니다.",
}

M.WAR_STATE_LINES = {
  winning = {
    "기세가 우리 쪽으로 기울었습니다! 적의 숨통을 끊을 호기입니다.",
    "사기가 하늘을 찌릅니다. 다만 승리에 취해 진형을 흐트러뜨리지 마십시오.",
  },
  losing = {
    "전세가 불리합니다. 성벽을 굳히고 원군과 보급을 서두르십시오.",
    "지금 물러서는 것은 패배가 아닙니다. 힘을 비축해 반격을 노리십시오.",
  },
}

M.CAPTIVE_LINES = {
  "포로의 몸이라 해도 장부의 뜻까지 꺾을 수는 없소.",
  "죽이려거든 깨끗이 죽이시오. 구차하게 목숨을 구걸하지 않겠소.",
  "옛 주군을 향한 의리가 아직 가슴에 남아 있소이다.",
  "진정한 군주라면 패장에게도 최소한의 예를 갖추는 법이지.",
  "세상이 바뀌는구나. 이 몸이 다시 칼을 쥘 날이 올는지.",
  "철창 너머로 보이는 달빛이 유난히 차갑구나.",
}

M.UNASSIGNED_LINES = {
  "관직이 없으니 마음은 가볍되, 뜻이 쓰이지 못해 아쉽구나.",
  "초야에 묻혀 있으나 천하의 소식만은 놓치지 않고 있소.",
  "공을 세울 자리가 열리지 않는다면 떠날 때를 생각해야겠군.",
  "주군께서 누구를 중용하시는지 장수들이 모두 지켜보고 있습니다.",
  "한낱 무관으로 늙기에는 이 가슴의 불꽃이 아직 뜨겁소.",
  "재주를 썩히는 일만큼 아까운 것은 없지요.",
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
    if opts and opts.state == "captive" then
      pool = M.CAPTIVE_LINES
    elseif opts and opts.state == "unassigned" then
      pool = M.UNASSIGNED_LINES
    elseif dom and M.TRAIT_MONOLOGUES[dom] and r2 < 0.45 then
      pool = M.TRAIT_MONOLOGUES[dom]
    elseif opts and opts.season and M.SEASON_LINES[opts.season] and r2 < 0.72 then
      pool = M.SEASON_LINES[opts.season]
    elseif opts and opts.war_state and M.WAR_STATE_LINES[opts.war_state] and r2 < 0.88 then
      pool = M.WAR_STATE_LINES[opts.war_state]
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

-- Extension packs: batch text corpora written by separate dev lanes.
-- Each lane owns its own file (data/dialogues_extN.lua) so lanes never edit
-- dialogues.lua concurrently. Shape: { SCENES = { ... }, CHAR_LINES = { oid = { {mood=,text=}, ... } } }
for _, name in ipairs({ "data.dialogues_ext1", "data.dialogues_ext2", "data.dialogues_ext3", "data.dialogues_ext4" }) do
  local ok, ext = pcall(require, name)
  if ok and type(ext) == "table" then
    if ext.SCENES then
      for _, s in ipairs(ext.SCENES) do M.SCENES[#M.SCENES + 1] = s end
    end
    if ext.CHAR_LINES then
      for oid, ctxs in pairs(ext.CHAR_LINES) do
        M.CHAR_LINES[oid] = M.CHAR_LINES[oid] or {}
        for ctx, lines in pairs(ctxs) do
          M.CHAR_LINES[oid][ctx] = M.CHAR_LINES[oid][ctx] or {}
          for _, l in ipairs(lines) do
            M.CHAR_LINES[oid][ctx][#M.CHAR_LINES[oid][ctx] + 1] = l
          end
        end
      end
    end
  end
end

return M
