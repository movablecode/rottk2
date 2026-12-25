# 텍스트 레인 지휘 (Sangmin 지시 2026-12-25): 대화·지문 **최소 10,000 라인**

현재 실측 베이스라인: **1,706줄** (`python3 tools/count_dialogue.py`로 재실측).
목표까지 **약 8,300줄 이상**을 레인별로 나눠서 쓴다. **합계 게이지가 목표에 못 미치면 절대 멈추지 말 것.**

## 공통 규칙 (모든 레인)
- 작업 디렉터리: `/home/bc/.openclaw/workspace/rottk2` (luajit, pyro 플러그인 게임 V ROTTK).
- **`data/dialogues.lua` 원본은 절대 편집하지 말 것.** 병합 충돌 방지를 위해 각 레인은 **자기 확장 파일 하나만** 만든다:
  - ext1 → `data/dialogues_ext1.lua`
  - ext2 → `data/dialogues_ext2.lua`
  - ext3 → `data/dialogues_ext3.lua`
- 확장 파일 규격 (dialogues.lua 끝부분이 자동으로 require·병합함 — 이미 구현·검증됨):
  ```lua
  local M = {}
  M.SCENES = { -- 선택. SCENES 배열과 동일 스키마로 append됨
    { id = "peach2", title = "도원 재결의", year = 190, who = { "liubei", "guanyu", "zhangfei" },
      cond = { min_year = 184, max_year = 200 },
      lines = { { who = "liubei", mood = "solemn", text = "대사" } },   -- who는 data/officers.lua의 실제 id
      choices = { { text = "선택지", effect = { morale = 3 } } },        -- effect 키는 기존 SCENES와 동일하게
    },
  }
  M.CHAR_LINES = { -- 선택. [oid][ctx] 리스트에 append 병합됨
    caocao = { idle = { "혼잣말1", "혼잣말2" }, battle = { "전장 대사" } },
  }
  return M
  ```
  (실제 구조는 `sed -n '1430,1460p' data/dialogues.lua`로 CHAR_LINES 생김새 확인할 것)
- **ctx(상황) 키**: farm / trade / recruit / fortify / search / battle / idle (+ 파일에 이미 쓰이는 다른 키 있으면 사용 가능).
- **전부 한국어.** 반말·초반 3세기 어투. 한자·영문 혼입 금지(고유명사 한자 병기 금지). 대사 한 줄은 12~60자.
- 등장인물 id는 `data/officers.lua`/`data/officers_ext.lua`에 실재하는 id만 사용 (없는 id 참조 시 초상화·이름 빈다).
- 인물마다 **기질(traits)에 맞는 말투** — 조조는 과감·냉소, 유비는 덕·겸손, 관우는 의리·오만, 장비는 직설·포효, 제갈량은 침착·비유, 손권은 균형, 여포는 오만·단선, 초선은 슬픔·절제 등. `data/traits.lua` 참고.
- 검증: `luajit -e 'package.path="./?.lua;"..package.path; local d=require("data.dialogues_extN"); print(#d.SCENES)'` 와 `luajit tests/test_engine.lua` 통과해야 커밋.
- 커밋 author: `git -c user.name=movablecode -c user.email=sangmin.lna@gmail.com commit`. push는 `git push origin HEAD`.
- **단위 커밋**: 250~400줄 쓸 때마다 luajit 검증+커밋. 한 번에 대량 작성 후 커밋 금지.
- 게이지: `python3 tools/count_dialogue.py` 커밋 전후로 실행해서 로그에 남길 것.

## 산정 기준 (1만 라인 판정)
`tools/count_dialogue.py`의 TOTAL — dialogues.lua+ext 전부, events.lua, engine 상황문장 합산. UI 라벨 제외라 눈속임 불가.
