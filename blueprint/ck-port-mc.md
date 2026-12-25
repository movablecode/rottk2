# CK 이식 설계 명세 — MC1 ~ MC3 (`blueprint/ck-port-mc.md`)

- 작성일: 2026-12-25
- 대상 저장소: `rottk2` (LuaJIT / Lua 5.1 호환, `engine.lua`, `data/*.lua`, `init.lua`)
- 원칙: **기존 세이브·API·데이터 하위 호환 유지**, 모든 문자열 한글, KOEI 자산 금지, `png/media` 무변경.

---

## 0. 현 구조 분석 요약

### 0.1 `engine.lua`
- `M.load_data(readfile, root)`가 `cities.lua`, `scenario189.lua`, `officers.lua`(+`officers_ext.lua`), `events.lua`, `traits.lua`, `dialogues.lua`를 로드.
- 상태 `s`는 순수 테이블(`detach`/`reattach` 후 `ser()`로 직렬화). `s.relations`는 이미 존재하며 현재 키 포맷은 `a|b` (사전순 정렬) → 정수(`-100..100`).
- 기존 공개 관계 API:
  - `M.get_relation(s, a, b) -> number`
  - `M.add_relation(s, a, b, delta) -> number`
  - `M.relation_label(val) -> string`
  - `M.city_relation_mult(s, cid, focal_id) -> number`
- 기존 턴 틱 순서 (`M.end_turn`):
  1. `ai_one(s, fid)` (타 세력)
  2. 월 +3 (`s.month`, `s.year`, `s.turn`)
  3. `economy(s)`
  4. `M.events_apply(s)`
  5. `loyalty_tick(s)`
  6. `deaths_tick(s)`
  7. `wanderer_tick(s)`
  8. `M.check_scenes(s)`
- 장수 객체 구조:
  `{ id, fid, city, loyal, resent, status, traits, post, wound, captor, orig_fid, def }`
- 세력 객체 구조:
  `{ id, name, ruler, color, ai, gold, cap, legitimacy, popularity, plot_cd, wars, allies, wear, dead }`

### 0.2 `data/events.lua`
- 현재 스키마:
  `{ id, year, month?, hist=0..2, cond?(s, M), effect?(s, M), text }`
- `M.events_apply(s)`가 `fired_events[ev.id]` 중복 방지 후, `year*12 + month` 도달 시 `historic >= hist` 및 `cond(s, M)` 검사 → `effect(s, M)` 실행 및 로그 기록.

### 0.3 `data/dialogues.lua` & `init.lua`
- `dialogues.SCENES` 스키마:
  `{ id, title, year, who, cond={min_year, max_year, city_owner}, lines={{who, mood, text}}, choices={{text, cond?={min_trait={axis, val}}, effect={...}}}, effects? }`
- `init.lua`의 `draw_dialogue_px()` / `draw_dialogue_cell()`가 `s.pending_dialogue`를 초상화+본문+선택지 모달로 표시.
- `init.lua`의 `draw_inspect()` / `draw_inspect_px()`가 장수 상세 모달을 표시 (`G.inspect_oid`, `mode == "inspect"`).

---

## 1. MC1 — 인물 관계망 (Officer ↔ Officer Relations)

### 1.1 관계 유형 (`data/relations.lua`)
관계는 **양방향 점수(`-100..100`)** + **구조화된 관계 태그(`types`)**로 표현한다. 하위 호환을 위해 `s.relations[rel_key(a,b)]`는 기존과 동일하게 정수 점수를 유지하고, 상세 메타데이터는 별도 테이블 `s.rel_meta[rel_key(a,b)]`에 저장한다.

| 타입 ID | 한글 명칭 | 대칭 여부 | 기본 점수 하한/상한 참고 | 핵심 효과 |
|---|---|---|---|---|
| `sworn_brother` | 의형제 | 대칭 | +75 ~ +100 | 전투 협력 최대, 이탈 저항 극대, 동반 전사 시 복수심(라이벌/증오) 유발 |
| `spouse` | 배우자 | 대칭 | +40 ~ +90 | 같은 도시 시 충성/사기 소폭 상승, 사망 시 큰 상실/관계 변화 |
| `parent_child` | 혈족(부모·자식) | 방향성(`a`=부모, `b`=자식) | +30 ~ +80 (대립 시 음수 가능) | 상속 후보 판정(MC2), 같은 세력 시 충성 보정 |
| `sibling` | 형제·자매 | 대칭 | -40 ~ +80 | 상속 경쟁(MC2: 조비 vs 조식, 원담 vs 원상), 우애 시 전투 보너스 |
| `kin` | 친족·일족 | 대칭 | +15 ~ +60 | 일족 상속(MC2) 후보, 내정 협력 보너스 |
| `lord_vassal` | 주군-부하 | 방향성(`a`=주군, `b`=부하) | +10 ~ +85 | 부하 충성도 drift 보정, 이탈 확률 감소 |
| `friend` | 친분 | 대칭 | +25 ~ +75 | 위임/내정 협력 보너스, 포로 등용 확률 증가 |
| `rival` | 라이벌 | 대칭 | -55 ~ -15 | 같은 도시 배치 시 내정 효율 소폭 하락, 경쟁 심리, 대립 시 전투 보너스(투지) |
| `nemesis` | 증오·숙적 | 대칭 | -100 ~ -50 | 같은 세력 배치 시 반발/이탈 급증, 포로 등용 불가에 근접, 암투(MC5) 가중치 증가 |

### 1.2 `data/relations.lua` 시드 스키마
```lua
local M = {}

-- 관계 타입 메타데이터
M.TYPES = {
  sworn_brother = { label = "의형제", sym = true,  color = "#ffd400", battle = 0.05, loyal = 3,  defect = -0.15 },
  spouse        = { label = "배우자", sym = true,  color = "#ff8fb1", battle = 0.02, loyal = 2,  defect = -0.08 },
  parent_child  = { label = "혈족",   sym = false, color = "#6ef0c8", battle = 0.03, loyal = 2,  defect = -0.10 },
  sibling       = { label = "형제",   sym = true,  color = "#5aa0dc", battle = 0.02, loyal = 1,  defect = -0.05 },
  kin           = { label = "일족",   sym = true,  color = "#7aa2f7", battle = 0.01, loyal = 1,  defect = -0.04 },
  lord_vassal   = { label = "충의",   sym = false, color = "#e5c07b", battle = 0.02, loyal = 2,  defect = -0.12 },
  friend        = { label = "친분",   sym = true,  color = "#9ece6a", battle = 0.02, loyal = 1,  defect = -0.05 },
  rival         = { label = "라이벌", sym = true,  color = "#ff9e64", battle = -0.02, loyal = -1, defect = 0.05 },
  nemesis       = { label = "증오",   sym = true,  color = "#f06e6e", battle = -0.04, loyal = -3, defect = 0.15 },
}

-- 사료 기반 시드 관계 (40쌍 이상)
-- { a, b, type, val, note }
-- 방향성 타입(parent_child, lord_vassal)은 a -> b 순서를 유지한다.
M.SEEDS = {
  { a = "liubei", b = "guanyu", type = "sworn_brother", val = 92, note = "도원결의" },
  -- ...
}

return M
```

### 1.3 엔진 상태 및 하위 호환 API (`engine.lua`)
- `s.relations[rel_key(a, b)]`: 기존 정수(`-100..100`) 그대로 유지 (구 세이브 호환).
- `s.rel_meta[rel_key(a, b)]`:
  ```lua
  {
    types = { sworn_brother = true, ... }, -- 태그 집합
    dir = { parent_child = { from = "caocao", to = "caopi" } }, -- 방향성 태그만
    note = "부자", -- 한글 요약 메모 (선택)
  }
  ```
- 구 세이브 로드 시 `s.rel_meta`가 없어도 `s.relations`만으로 모든 기존 함수가 정상 동작.
- 신규/확장 API:
  - `M.set_relation_type(s, a, b, rtype, note)`
  - `M.get_relation_info(s, a, b) -> { score, label, types, type_labels, note }`
  - `M.relations_of(s, oid) -> list` (점수 절대값 내림차순 정렬: `{ other, score, label, types, type_labels, note }`)
  - `M.relation_type_label(rtype) -> string`
  - `M.relation_defect_mod(s, o, ruler_id) -> number` (이탈 확률 보정)
  - `M.relation_loyalty_mod(s, o, ruler_id) -> number` (충성 drift 보정)
- 기존 효과 연계:
  - `city_relation_mult`: 점수 + 타입(`sworn_brother`, `friend`, `rival`, `nemesis`) 반영, 상한 `+0.16` / 하한 `-0.10`.
  - `loyalty_tick`: 주군과의 관계(`lord_vassal`/`parent_child`/`sworn_brother`/`nemesis`) 및 같은 도시 숙적 존재 여부로 충성 증감·이탈 확률 보정.
  - `battle`: 승리/패배 후 지휘관↔상대 지휘관 또는 포로/전사 장수의 의형제/혈족 관계 변화 (복수심/라이벌 심화).
  - `fate`: 포로 등용 시 주군과의 관계 보너스/페널티 반영, 처형 시 대상의 의형제·혈족·친분의 관계 급락(-35~-50) 및 증오(`nemesis`) 부여.

### 1.4 UI (`init.lua` 장수 상세 화면)
- `mode == "inspect"`에 탭 상태 `G.inspect_tab` (`"stat"` | `"rel"`, 기본 `"stat"`) 추가.
- 전환 키: `Tab` 또는 `r` / `R`.
- `관계` 탭 표시 항목:
  - 헤더: `[능력]` / `[관계]` 탭 표시기
  - 상단 요약: 총 관계 수, 우호/적대 인원 수
  - 목록: 상대 장수명 · 관계 유형 배지(한글) · 점수(`-100..+100`) · 상태 라벨 · 메모(사료 근거)
  - px 레이어(`draw_inspect_px`): 능력치 바는 `stat` 탭에서만 그리고, `rel` 탭에서는 관계 점수 막대(`-100..+100`, 좌측 적색/우측 청녹색) 또는 깔끔한 구분선 표시. 한글 텍스트는 전부 셀 레이어.

---

## 2. MC2 — 가족·세습 (Family & Succession)

### 2.1 상속법 (`f.succession`)
| 코드 | 한글 명칭 | 우선순위 규칙 | 안정도 특성 |
|---|---|---|---|
| `primogeniture` | 장자 상속 | `parent_child` 중 최연장 생존 아들 → 없으면 양자 → 형제 | 정통성 보너스, 유능한 차남 불만 증가 |
| `brother` | 형제 상속 | `sibling` 중 최연장 생존 → `parent_child` → `kin` | 성인 군주 유지 유리, 자식 파벌 반발 |
| `clan` | 일족 상속 | `kin`/`parent_child`/`sibling` 중 통솔+매력 최고자 | 능력 중시, 후보 간 경쟁으로 후계 분쟁 위험 높음 |

### 2.2 상태 필드 확장
- 세력(`f`):
  - `succession`: `"primogeniture"` | `"brother"` | `"clan"` (기본 `"primogeniture"`)
  - `heir`: 장수 `id` 또는 `nil` (지정 후계자)
  - `regent`: 장수 `id` 또는 `nil` (섭정, 후계자 미성년 `age < 18` 또는 중상 시)
- 장수(`o`):
  - `adopted_of`: 양부/양모 장수 `id` (선택, 현수/양자 지원)
  - `is_heir`: boolean (파생 또는 캐시)

### 2.3 노년 사망 · 후계 분쟁 · 섭정 흐름
1. `deaths_tick(s)`에서 군주(`f.ruler`) 사망 감지.
2. `M.resolve_succession(s, fid)` 호출:
   - 지정 후계자(`f.heir`) 생존·동일 세력 여부 확인.
   - 없으면 상속법에 따라 후보 목록(`M.succession_candidates(s, fid)`) 정렬 후 1순위 승계.
   - 후보가 전혀 없으면 세력 내 최고 통솔+정치+충성 중신 승계.
3. 경쟁 후보 평가:
   - 2순위 후보와의 관계가 `rival`/`nemesis`이거나 점수가 `-15` 이하이고 야심 `>= 8`이면 **후계 분쟁** 발생.
   - 분쟁 결과:
     - 경미: 경쟁자 충성 -20, 반발 +25, 세력 인기 -10, 분쟁 이벤트 발화.
     - 심각(야심 `>= 10`, 도시 `>= 2`): 경쟁자가 1개 도시를 분리하여 **내전/분열** 발생 또는 타 세력 망명.
4. 섭정(攝政):
   - 신임 군주 나이가 18세 미만이면 최고 정치/지력 또는 신뢰 관계 중신을 `f.regent`로 지정.
   - 섭정의 야심 `>= 10` 및 충성 `< 65`면 월간 정통성/인기 저하 및 찬탈 위험 이벤트 발화.

### 2.4 명령 확장
- `{ type = "set_succession", law = "primogeniture"|"brother"|"clan" }`
- `{ type = "set_heir", officer = oid }` (다른 후보 불만/관계 하락 반영)

---

## 3. MC3 — CK3 스타일 이벤트 프레임워크

### 3.1 설계 목표
- 기존 `data/events.lua`의 `{ id, year, month?, hist, cond, effect, text }` **100% 하위 호환** 유지.
- `dialogues.lua`의 대화 모달(`s.pending_dialogue`)을 **그대로 재사용**하여 초상화 + 본문 + 옵션 버튼으로 표시.
- CK3 시맨틱 지원: `trigger`, `weight`, `mtth`(Mean Time To Happen, 턴/월 단위), `immediate`, `options`(각 옵션의 `requirement`, `effect`, `next` 사후 체인), `once`, `category`.

### 3.2 통합 이벤트 스키마
```lua
{
  id = "cao_heir_dispute",
  title = "조비와 조식의 후계 다툼",
  category = "succession",        -- hist | relation | succession | stress | intrigue | activity | court
  year = 217, month = 1,          -- 선택 (사료 이벤트 호환)
  hist = 1,                       -- 선택 (0=자유, 1=준역사, 2=역사)
  once = true,                    -- 기본 true (1캠페인 1회)
  who = { "caocao", "caopi", "caozhi" }, -- 초상화 표시 대상

  -- [구형 호환] cond = function(s, M) return boolean end
  -- [신형 CK3 trigger] 선언적 조건 테이블 또는 함수
  trigger = {
    min_year = 210,
    max_year = 225,
    player_fid = "cao",           -- 선택
    alive = { "caocao", "caopi", "caozhi" },
    min_trait = { officer = "caocao", axis = "caution", val = 6 },
    relation = { a = "caopi", b = "caozhi", max = 0 },
    fn = function(s, M, ctx) return true end, -- 선택 커스텀 조건
  },

  -- 발화 주기 및 가중치 (둘 중 하나 또는 둘 다 사용)
  mtth = { months = 24 },         -- 3개월 턴 기준 p = 1 - 0.5^(3 / months)
  weight = 100,                   -- 또는 function(s, M, ctx) return number end

  -- 이벤트 진입 즉시 효과 (선택지 선택 전)
  immediate = function(s, M, ctx) end,

  -- 본문 (단일 text 또는 dialogues 호환 lines 배열)
  text = "조비의 신중함과 조식의 재기가 조정 안팎에서 엇갈리고 있다.",
  lines = {
    { who = "caopi",  mood = "calm",     text = "대업은 법도와 절제로 지켜야 하옵니다." },
    { who = "caozhi", mood = "romantic", text = "사람의 마음을 얻지 못한 법도가 어찌 오래 가겠나이까." },
  },

  -- 옵션 목록 (없으면 기존 단일 effect 실행)
  options = {
    {
      text = "장자 조비를 세자로 정한다",
      requirement = {
        min_trait = { axis = "caution", val = 5 },
        min_gold = 100,
        reason = "신중 5 이상, 금 100 필요", -- 미달 시 회색+이유 표시
      },
      tags = { "caution", "ambition" }, -- MC4 스트레스 연동 예약 필드
      effect = {
        heir = "caopi",
        gold = -100,
        relations = {
          { a = "caocao", b = "caopi",  delta = 15 },
          { a = "caopi",  b = "caozhi", delta = -20 },
        },
        legitimacy = 4,
      },
      -- 또는 effect = function(s, M, ctx) end
      next = "cao_heir_aftermath_pi", -- 사후 체인 이벤트 ID (즉시/다음 턴)
      next_delay = 0,                 -- 0=즉시 체인, >0=n턴 후 예약
    },
  },
}
```

### 3.3 조건 미달 옵션 표시 규칙 (`init.lua`)
- `M.eval_requirement(s, req, actor)`가 `(ok:boolean, reason:string|nil)` 반환.
- 미달 옵션은:
  - 회색(`DIM`) 스타일로 렌더링.
  - `[불가: <이유>]` 형태로 미달 사유를 한글로 함께 표시.
  - `Enter` 선택 시 실행되지 않고 안내 메시지 표시 (선택 가능 옵션으로 이동 유도).

### 3.4 사후 이벤트 체인 큐 (`s.event_queue`)
- `next_delay == 0`: 즉시 `s.pending_dialogue`에 다음 이벤트 로드.
- `next_delay > 0`: `s.event_queue`에 `{ id, due_turn, ctx }` 삽입 후 `end_turn`에서 `s.turn >= due_turn` 시 발화.

### 3.5 하위 호환 보장
- 기존 `data/events.lua`의 24개 사료 이벤트는 수정 없이 `M.events_apply(s)`에서 그대로 동작.
- `dialogues.lua`의 `SCENES`도 그대로 동작하며, `s.pending_dialogue`에 `is_event = true` / `event_id` 필드만 선택적으로 추가해 기존 대화 UI를 재사용한다.
- MC4(스트레스), MC5(암투), MC6(활동), MC7(조정·파벌)은 모두 위 MC3 `options` / `tags` / `requirement` / `next` 포맷 위에 얹는다.

---

## 4. 구현 및 검증 순서

1. **MC1**: `data/relations.lua` (40팀+ 사료 시드) → `engine.lua` 통합 → `init.lua` 장수 상세 `[관계]` 탭 → `tests/test_engine.lua` 검증 → 커밋·푸시.
2. **MC2**: 상속법·후계자·섭정·후계 분쟁/분열 → 테스트 → 커밋·푸시.
3. **MC3**: 통합 이벤트 프레임워크(`trigger`/`weight`/`mtth`/`immediate`/`options`/`requirement`/`next`) + 회색+이유 UI + 샘플 체인 이벤트 → 테스트 → 커밋·푸시.
4. 이후 MC4 → MC5 → MC6 → MC7 순으로 18:00 KST까지 연속 진행.
