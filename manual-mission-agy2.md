# MISSION MANUAL — "V ROTTK" 게임 매뉴얼 PDF (agy2)

90년대 정품 게임 매뉴얼북 수준의 한국어 매뉴얼 PDF를 만들어라. 스크린샷·초상화·레이아웃을 정성껏 쓸 것. 산출물 하나로 완결한다.

## 게임 표기
- 공식 게임명: **V ROTTK** (별칭 "V삼국지" — 벡터그래픽 삼국지). 이 게임은 Pyro용 벡터/픽셀 하이브리드 그래픽 그랜드 전략 게임. 저장소/plugin id 는 rottk2.
- 저장소: /home/bc/.openclaw/workspace/rottk2 (master).

## 산출물
- `/home/bc/.openclaw/workspace/rottk2/manual/ROTTK2_manual_ko_v1.pdf` — A4, 10~16페이지. 소스(HTML+CSS 또는 레이아웃 스크립트)도 manual/ 에 커밋.
- 렌더러: 이 머신에 이미 있는 것 사용할 것. 참고: /home/bc/.openclaw/workspace-bc-l3m/brief/render.py (데일리브리프 PDF 렌더러) — whatpdf/weasyprint/chromium 등 실제 존재하는 도구 확인 후 선택. 한글 폰트(Noto Sans CJK KR) 정상 렌더 확인 필수 (PDF 텍스트 추출로 tofu 없는지 검사).

## 매뉴얼 구성 (90년대 매뉴얼 감성: 표지 일러스트, 목차, 장 구분 넘버, 콜론/캡션, 여백 있는 격자 레이아웃)
1. 표지: 큰 제목 "V ROTTK", 부제 "벡터 삼국지 — 그랜드 전략", 지도/초상화 합성 비주얼, "매뉴얼 v1 · 2026.12" 같은 인장.
2. 여는 글 + 목차.
3. 세계관: 후한 말 189년, 십상시·동탁·제후. 간결한 연표.
4. 화면 해설: 각 탭(지도/도시/내정/장수 등 실제 구현 기준) 스크린샷 + 화살표 캡션.
5. 플레이 절차: 턴 순환, 내정(개발·모병·선포 등 실제 커맨드), 도시 화면.
6. 장수: 능력치(권장·지력·정치·매력 등) 설명, 충성도, 초상화 소개 — data/portraits/ 에서 6~10장 격자 배치.
7. 전투: 자동전투/반자동 해설, 운 요소.
8. 역사 이벤트: 반영 단계 설정 설명.
9. 조작키 표: 종료 키 포함 — init.lua 의 실제 키 입력 코드를 읽어 정확히 기술 (M-QUIT 미션으로 종료 키가 추가 중이면 그 구현 기준으로 반영).
10. 팁/초심자 공략 (예: 유비·조조 시작 가이드).

##_assets_
- 스크린샷: repo media/rottk2_ko_map.png, rottk2_ko_city.png, (있으면) rottk2_inspect.png. 작업 시작 시 git pull --rebase; 다른 에이전트가 v0.7.3 작업 중이면 최종 렌더 직전에 다시 pull --rebase 해서 최신 스크린샷 1회 갱신(없으면 현재 것으로 진행).
- 초상화: data/portraits/*.png.

## 규칙
- 본문 전부 한국어(한자 병기 없음). KOEI 자산·그림 일절 사용 금지. PD/자체 자산만.
- git: pull --rebase 후 manual/ 커밋·푸시 (author movablecode <sangmin.lna@gmail.com>). 인덱스(pyro-plugin-index)에는 손대지 말 것. 코드 파일(init/engine/pyro-plugin.moon/data) 수정 금지 — agy 작업 영역.
- PDF 검수: 페이지 수, 이미지 삽입 실제로 됨(파일 크기·pypdf 이미지 개수), 한글 추출 정상.
- final report 한 줄: `MANUAL=pdf pages=<N> size=<bytes> fonts=ok push=<ok|fail> PDF=/home/bc/.openclaw/workspace/rottk2/manual/ROTTK2_manual_ko_v1.pdf BLOCKERS=<...>`

모델 Gemini Helium 확인 후 착수. 완료 후 report 라인을 화면에 출력하고 대기.
