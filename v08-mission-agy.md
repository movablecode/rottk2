# MISSION v0.8 — V ROTTK: 등장인물 500+ 확장 (agy)

저장소: /home/bc/.openclaw/workspace/rottk2 (master). 현재 data/officers.lua **222명**. 사용자 지시: **총 500명 이상**. 목표 **540명+**. 규칙: LuaJIT 5.1 순수 Lua, UI 전부 한국어(한자 노출 금지), git pull --rebase, author movablecode <sangmin.lna@gmail.com>, 코드 함정·릴리스 절차는 v073-mission-agy.md 와 동일.

## 작업 1 — M-OFF-EXPAND: 인물 데이터 확장 (+320명 목표)
- 인물 출처: 역사/삼국지연의 실존 인물 목록은 팩트이므로 자유롭게 사용. **KOEI 게임 데이터·그림·초상 절대 불가지침** (수치는 자체 산정).
- 신규 id 는 병음(예: `juling`), 기존 222명과 중복 금지. 이름은 **한국어 음독** (관우/장비/하후돈 식; names_ko.lua 체계를 번역 정본으로 확장). 병음·한자·한국어 매핑 테이블을 tools/officer_names_ext.md 로 남겨 검증 가능하게 할 것.
- 신규 필드는 기존 필드 구조(ident, name, leadership/intelligence/politics/charisma 등 기존 스키마)를 그대로 사용할 것. 기존 222명의 스탯은 변경 금지(앵커).
- 스탯 산정 규칙(문서화 필수): 인물 급(T1 걸출/T2 명장/T3 양장/T4 말석)별 구간 + 급 부여 근거를 코드 주석이나 tools 문서에 기록. 무작위 남발 금지 — 같은 이름이면 항상 같은 값(시드 규칙).
- 189 시나리오 배치: 가능하면 역사 소속(성도/허도/업 etc.)으로 home 도시 지정, 말석·후대 인물은 무직 유랑(기존 엔진 동작: home 없으면 wanderer, loyal 60).
- 신규 인물은 data/officers_ext.lua 로 분리하고 engine/로더가 officers.lua 와 병합 로드 (id 중복 시 빌드 실패하게 테스트로 강제).

## 작업 2 — M-OFF-CARDS: 초상화 확장
- tools/make_portraits.py 확장하여 **총합 상위 150명**까지 카드 생성(기존 60장 유지, 신규 ~90장). tarball 크기 확인 (~+1.5MB 예상, 6MB 넘으면 압율 재검토 보고).
- 장수 목록/검색 UI 에서 전체 인원 카운트 표시 (예: "장수 540명"). inspect 패널은 신규 인물에도 자동 동작해야 함.

## 작업 3 — 검증 & 릴리스 v0.8.0
1. 테스트: luajit tests/test_engine.lua / test_ui.lua GREEN. 신규 체크 추가 — 총 인원 ≥500, id 유니크, 전 스탯 1~100 범위, 전원 name 비어있지 않음+한글, 시나리오 home 도시 유효성.
2. E2E 하네스(rottk2-e2e) 새로고침 후 19/19+ 통과. --shot 스크린샷 media/ 갱신 (장수 목록에 500+ 보이게).
3. README(영문) 인물 수 업데이트. 매뉴얼 PDF는 이번 미션 범위 아님(나중에 동기화).
4. 릴리스 0.8.0: 버전/커밋/tag, dist tarball(git add -f)+sha256, push, /tmp/pyro-plugin-index pull --rebase → index.json packages 의 rottk2 항목 갱신(커밋 SHA 고정 URL), python cryptography 로 재서명(base64 1줄, 키 내용 출력 절대 금지), push, **라이브 검증: raw index.json 파싱 시 packages 어레이에서 rottk2 version=0.8.0** + tarball sha 일치 + minisig 검증.
5. final report 한 줄: `TESTS=... E2E=... OFFICERS=<total> (new=<n>) CARDS=<n> TAR=<bytes> RELEASE=... INDEX=... LIVE=... COMMIT=<sha> BLOCKERS=...`

완료 후 report 출력하고 대기. 장인이 오래 걸리면 중간에 커밋 나누어서 (data 확장 → 카드 → 릴리스) push 해도 됨.
