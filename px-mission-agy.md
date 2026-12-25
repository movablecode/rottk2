# MISSION ROTTK2-V2: 풀 픽셀 그래픽 모드 (감독: 천원)

작업디렉터리: /home/bc/.openclaw/workspace/rottk2 (v0.7.0, 커밋 clean)
절대 금지: git push, tag, dist/ 변경, pyro-plugin-index 변경, ~/.local·~/.config 열람. 로컬 커밋까지만.
금기: LuaJIT 5.1 문법 외 금지. moonscript: local 금지, colon call 금지.

## 배경 (사실 확인됨)
- pyro는 자체 GUI 렌더러(스키아)라 px 레이어는 진짜 픽셀 렌더다. px API: fill_circle, polyline, round_rect, rect/fill_rect, line, **text(x,y,str,size,color)**, **image(png)** — text는 cosmic-text 폰트 폴백이라 한글 라벨 렌더 가능 (src/glyph_cache.rs).
- 사용자 불만: "TUI 말고 full 2D pixel graphic이 필요해". 현재 초기화면/내정은 셀 텍스트 위주라 그래픽이 없어 보임.

## 목표
픽셀 레이어 주도 화면으로 전환 — 지도 모드는 **전면 픽셀 화면**, other 화면은 픽셀 패널+셀 텍스트 병행(가독성).

## 임무 (순서)
1. px.text 한글 검증: 임시 moon 스크립트로 워크에리아에서 px.text(x,y,"낙양 테스트",18,"#ffffff") 렌더 → --shot PNG 저장 → python으로 해당 영역 비-배경 픽셀 비율 printed. 0이면 실패로 보고하고 px.text 없이 진행(라벨은 셀 유지).
2. 지도 모드 전면 픽셀화 (init.lua):
   - 배경: 지도 영역 전체 다크 지형 rect (#14151a), 강/산 느낌의 대형 폴리곤 polyline/rect 몇 개 (#1d2a22, #26221a 계열)으로 지형 블럭.
   - 도시: 파벌색 fill_circle(유지), 도로 polyline(유지), 수도 링(유지).
   - 도시 라벨: px.text(한글, 흰색, 15~17px)로 디스크 아래. px.text 실패 시에만 기존 셀 라벨.
   - 셀 레이어에는 지도 모드에서 아무것도 그리지 말 것(배경 텍스트 잔상 금지) — 지도 모드에서는 빈 셀+최상단 상태 한 줄만.
3. 도시(내정) 화면 상단: 헤더 밴드 px fill_rect(#1c1e26) + px.text 도시명·정보. 나머지 버튼부는 셀 유지.
4. G.px_on=false 폴백 경로 유지: px 없으면 현행 텍스트 지도 그대로.
5. 검증:
   - luajit tests/test_engine.lua, tests/test_ui.lua GREEN.
   - e2e (rottk2-e2e/e2e_rottk2.moon): 기존 14/14 유지 + 새 체크 2개 (E2E_RESULT print 이전에 추가): 지도 모드 스크린에 px.text 라벨 텍스트("낙양" 등 셀 텍스트 아니라 스크린버퍼에 남는 경로면 그 텍스트, px 전용이면 스킵하고 대신 픽셀 커버리지 체크로 대체), 및 **픽셀 커버리지**: shot_ko.moon 재생성 후 map PNG에서 배경(#14151a 계열 ±30) 포함 px 지형+디스크 픽셀이 이미지 면적 60% 이상이면 통과 판정(=픽셀이 화면을 뒤웠다 = 그래픽 모드). 판정 결과는 stdout PRINT.
   - shot_ko.moon으로 media/rottk2_ko_map.png, media/rottk2_ko_city.png 갱신.
6. 배포: P=/home/bc/.openclaw/workspace/pyro/target/debug/plugins/installed/rottk2 에 init.lua engine.lua pyro-plugin.moon data/ 복사.
7. git: `git commit -am "v0.7.1: full-pixel strategy map mode (px.text hangul labels + terrain blocks)"` (push 금지).

## 최종 출력 (한 줄)
PXTEXT=ok|fail COVERAGE=<지형+디스크 픽셀%> E2E=nn/nn TESTS=green|red SHOTS=ok|fail COMMIT=<hash> BLOCKERS=<none|...>
