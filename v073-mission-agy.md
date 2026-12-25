# MISSION v073 — ROTTK-2: 레이아웃 버그 수정 + 장수 inspect + v0.7.3 릴리스 (agy)

저장소: /home/bc/.openclaw/workspace/rottk2 (master, tip 3d7c01f). 다른 미션 md 파일들은 무시.

## 규칙 (필수)
- engine.lua/init.lua 는 순수 Lua(LuaJIT 5.1). pyro-plugin.moon 은 moon 오래된 문법(`local` 금지, 콜론 호출 금지).
- UI 텍스트는 전부 한국어. 한자·중국어 금지.
- 작업 전 `git pull --rebase`. 커밋 author: movablecode <sangmin.lna@gmail.com>.
- E2E 하네스: cd /home/bc/.openclaw/workspace/rottk2-e2e && /home/bc/.openclaw/workspace/pyro/target/debug/pyro --shot e2e_rottk2.moon → E2E_RESULT 15/15 이상. 새 기능 체크는 E2E_RESULT 출력 라인 앞에 추가.
- 테스트: luajit tests/test_engine.lua, luajit tests/test_ui.lua 모두 GREEN.
- 배포 후 스크린샷: init.lua engine.lua pyro-plugin.moon data/ 를 /home/bc/.openclaw/workspace/pyro/target/debug/plugins/installed/rottk2/ 에 통째 재복사한 뒤 --shot.

## 작업 1 — M-FIXBAR: 상단 상태바 겹침 버그
사용자 스크린샷(이미지 읽기 가능함): /home/bc/.openclaw/workspace-bc-l3m/media/inbound/openclaw-staged-21fddd2d-5f3a-4295-ac6a-d9c47e7b8f33/input-0db6886f-6a81-426a-b4ce-d8ebb36b5796.jpg
"상단 상태바가 하단 play area를 가린다"는 보고. 스크린샷을 직접 보고 재현·원인 파악 후, 상단 바가 플레이 영역(특히 하단)과 겹치지 않도록 px 레이어 좌표/정렬을 교정. 텍스트 모드(G.px_on=false)도 레이아웃이 깨지지 않는지 확인. --shot 스크린샷으로 겹침 해소 시각 확인.

## 작업 2 — M-INSPECT: 개별 장수 inspection
개별 장수를 클릭/선택하면 상세.inspect 패널이 뜨게:
- 큰 초상화: data/portraits/ (336×448 PNG, 이미 60장 있음) px.image 로 크게.
- 능력치 상세: 권장·지력·정치·매력 등을 바/숫자로 시각화. 나이, 소속 세력, 충성도, 공적 등 가진 필드 전부.
- 한 줄 프로필(한국어, 없으면 관직/출신 기반 간단 서술).
- 진입점: 도시 화면 장수 목록 클릭 + (가능하면) 별도 장수 목록 탭에서 검색/클릭.
- 닫기 방법 명시(ESC/클릭), px 텍스트 없는 환경(cell 폴백)에서도 최소 정보는 보이게.

## 작업 3 — M-QUIT: 게임 종료 키
사용자 보고: 종료 키가 없는 것 같음. pyro 플러그인 API에서 종료/탭 닫기 경로(pyro.quit 등)를 확인하고, 없으면 Q(또는 ESC-then-Q)를 종료에 바인딩. 화면 하단/상태바에 한국어 힌트 표기 (예: "종료: Q"). 플레이 중 오판 방지: 종료 전 "종료하시겠습니까? (Y/N)" 확인 한 번. 텍스트 모드에서도 동작.

## 작업 4 — M-BRAND: 게임명 V ROTTK + 영문 README
- 표기 게임명(창/탭 타이틀, 상태바, README, 매뉴얼 참조)은 **"V ROTTK"**. 별칭 "V삼국지"(벡터그래픽말)도 README에 한 줄 언급. plugin id 는 `rottk2` 그대로 유지(호환성). 매니페스트 display name/title 을 "V ROTTK"으로.
- README.md 를 **영문으로 전면 재작성**: 한 줄 소개 (vector-graphics Three Kingdoms grand strategy for Pyro), 설치(pyro plugin index → rottk2), 스크린샷 섹션(repo 의 media/ 이미지 embed: 지도, 도시, 장수 inspect), 키 조작(종료 키 포함), 기능 목록, 개발 노트. 기존 한글 README는 대체(삭제).
- README 커밋은 릴리스 커밋에 포함 OK.

## 작업 5 — RELEASE v0.7.3
모두 GREEN·E2E 통과 확인 후:
1. manifest/버전 0.7.3, 커밋 "release: v0.7.3", tag v0.7.3.
2. dist/rottk2-0.7.3.tar.gz (최상위 디렉터리 = rottk2, portraits 포함), sha256 기록, `git add -f dist/...` 커밋·푸시.
3. 인덱스: /tmp/pyro-plugin-index 에서 git pull --rebase → index.json rottk2 항목 version 0.7.3, tarball_url 은 **커밋 SHA 고정** raw URL, sha256 갱신.
4. 서명: python cryptography 로 index.json 바이트 그대로 서명 → base64 한 줄을 index.json.minisig. 키 ~/.local/share/pyro/catalog-signing/index-ed25519.pem — 절대 내용 출력/로그 금지. 커밋 author movablecode <sangmin.lna@gmail.com>, push.
5. 라이브 검증: curl raw index.json version=0.7.3, tarball sha256 일치, minisig 검증.
6. final report 한 줄: `TESTS=... E2E=... FIXBAR=... INSPECT=... RELEASE=... INDEX=... LIVE=... COMMIT=<sha> BLOCKERS=...`
7. 스크린샷 갱신: media/rottk2_ko_map.png, rottk2_ko_city.png + inspect 화면 media/rottk2_inspect.png (이 paths는 repo media/ 에 커밋).

부팅 배너에서 모델 Gemini Helium 확인. 완료 후 위 report 라인을 화면에 출력하고 놀면 됨.
