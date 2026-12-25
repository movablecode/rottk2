# MISSION v0.8.1 — V ROTTK: 픽셀 초상화 교체 + 나이 버그 (agy)

저장소: /home/bc/.openclaw/workspace/rottk2 (master). 규칙은 v08-mission-agy.md와 동일 (LuaJIT 5.1, 한국어 UI, pull --rebase, author movablecode). 사용자 참고 스크린샷(이미지 열람 가능): /home/bc/.openclaw/workspace-bc-l3m/media/inbound/openclaw-staged-a0d7f98b-a9b2-4d48-8ec1-a2536f84561c/input-8ebc0954-a9c0-4a49-84b7-9207ffe0dc8b.jpg

## 작업 1 — M-AGE: 나이 189세 버그
보고: 유명하지 않은 장수들 나이가 전부 189세로 표시됨. 원인 파악 후 수습:
- 모든 장수(541명)에게 급/소속 기반 **탄생연도 데이터**를 부여(tools/officer_ages.md 로 규칙 문서화: T1 걸출=124~161, T2=135~168, T3/T4 말석·후대 인물=150~175 + 시드 분산. 189년 시나리오 기준 나이 14~65 범위에 수렴, 사망연도 있는 인물과 모순 금지).
- inspect/장수 화면 표기는 "만 나이" 또는 "○○세"로 실제 값. 데이터 없으면 "미상" — 절대 연도(189)를 나이로 보여주지 말 것.

## 작업 2 — M-FACE: KOEI 삼국지1풍 비트맵 초상화 (핵심)
현재 PIL 벡터 판화 카드 대체. 사용자 요구 원문: **고유 얼굴 150장 이상, 유명하지 않은 장수는 조합/변형, 같은 팔레트 16색 전용, 약 48×72, blur 억제·날카로운 픽셀 느낌, KOEI 삼국지1의 거친 픽셀 느낌으로 "일일히" 정성.**

구현 사양:
1. tools/make_pixel_faces.py 신규 (기존 make_portraits.py는 레거시로 유지 또는 삭제):
   - 공유 16색 팔레트 고정 (진한 윤곽/ 피부亮·暗 / 머리카락 / 투구 금속 2톤 / 천·비녀 / 수염 2톤 / 배경 2톤 등 — 팔레트 정의를 코드 상단에 명문화).
   - 원본 캔버스 **48×72 px**. 모든 드로잉은 이 해상도에서 정수 픽셀로만. 그레이스케일·알파그라데이션·アンチエイリア싱 금지.
   - **수작업 파츠 라이브러리**로 "일일히 그림": 모자/투구 ≥10종(제후 면류관, 장수 투구+양각, 관복 사모, 도포+두건, 호인 모자, 관도투구 등 개성 있게), 수염 ≥10종(삼비염·장팔수·단髭 등), 눈 ≥8, 눈썹 ≥6, 코 ≥4, 입 ≥5, 얼굴형 ≥6, 배경 판 ≥4. 각 파츠는 코드로 손 디자인 (자동 노이즈 생성 금지).
   - 인물별 시드 = id 해시 → 파츠 조합 결정. **상위 150명은 조합 충돌 0** (fingerprint 집합 검사로 강제) + 걸출 T1 20여 명은 별도 커스텀 파츠(관우 녹모투+장팔수, 장비 방자완+염수, 조조 검객 투구, 초선 비녀 등 식별 특징). 여성(초선 등)은 수염 금지·비녀/관속 파츠.
   - 541명 전부 생성: 151위 이하는 위 조합 시스템(변형: 색상톤/미세 윤곽 차이까지 포함해 연속 3장 나란히 봐도 같은 얼굴 느낌 최소화).
   - 산출물: data/portraits/ 기존 336×448 카드 PNG **교체** (동일 파일명 유지해 UI 무수정 동작 가능하게 하되, 표시는 nearest-neighbor로 확대한 느낌 유지 위해 **144×216 = 3x NEAREST 베이킹**으로 출력; 원본 48×72는 data/portraits_src/ 에 보관, 리포에 커밋).
2. 검사: contact sheet 36장×2장을 media/rottk2_faces_sheet.png 으로 만들어 **스스로 이미지 열람해서** "KOEI1풍 거친 픽셀 느낌"과 어색한 얼굴(눈 위치, 수염 방향, 투구 겹침)을 최소 2라운드 수정 후 통과. 16색 초과 사용 없음(생성 PNG 색상수 검사 자동화 테스트에 추가).
3. inspect 패널·도시 초상화 표시가 새 PNG에서 날카롭게 나오는 확인 (px.image 확대 시 blur 보이면 3x 베이킹 크기로 조정).

## 작업 3 — 릴리스 v0.8.1
테스트 GREEN + E2E 20/20+(신규 체크: 나이 범위 14~65, 색상수 ≤16, 상위150 지문 유니크) + README 갱신 + 스크린샷 3종(media/rott2_ko_map, ko_city, inspect) + 0.8.0과 동일한 릴리스 절차(버전/tag/dist git add -f/sha256/push → /tmp/pyro-plugin-index pull --rebase, packages 의 rottk2 항목 version·SHA고정 URL·sha256, 재서명·push → **라이브 검증: packages 어레이 name=='rottk2' version=='0.8.1'** + tarball sha 일치).
final report 한 줄: `TESTS=... E2E=... AGE=ok FACES=541(unique150=<ok>) PALETTE16=ok SHEET=ok RELEASE=... INDEX=... LIVE=... COMMIT=<sha> BLOCKERS=...`

오래 걸리면 커밋 분할 push (에이지 → 페이스 라운드1 → 라운드2 → 릴리스). 완료 후 report 출력하고 대기.
