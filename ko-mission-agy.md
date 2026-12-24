# MISSION: ROTTK-2 v0.7 한국어+그래픽 검증·커밋 (감독: 천원)

작업디렉터리: /home/bc/.openclaw/workspace/rottk2
금지는 아니다 — 반드시 지킬 것:
- git push 금지, tag 금지, dist/ 건드리지 말 것, pyro-plugin-index 건드리지 말 것. 커밋은 로컬 커밋까지만.
- 서명키/비밀파일(~/.local, ~/.config) 절대 열람·복사 금지.
- Lua는 LuaJIT 5.1 문법만.

이미 끝난 작업(검증만 해라, 재작성 금지):
- data/*.lua, init.lua, engine.lua 전부 한국어화 완료. 테스트 GREEN 상태: `luajit tests/test_engine.lua`, `luajit tests/test_ui.lua`.
- init.lua에 px 픽셀레이어 전략지도 추가됨 (draw_map_px / M.px_frame, pyro.term.px(G.tab), fill_circle+polyline+round_rect).

너의 임무 (순서대로):
1. 배포: `P=/home/bc/.openclaw/workspace/pyro/target/debug/plugins/installed/rottk2; rm -rf $P && mkdir -p $P && cp init.lua engine.lua pyro-plugin.moon $P/ && cp -r data $P/`
2. E2E 갱신: /home/bc/.openclaw/workspace/rottk2-e2e/e2e_rottk2.moon 의 기존 체크 중 일본어/중국어 키워드(保存, 読込, 家, 行動, 戦略, 攻撃 등)로 매칭하는 항목을 전부 한국어 키워드로 교체 (저장/불러오기/세력/행동/전략 지도/공격). 새 note() 체크를 E2E_RESULT print **이전에** 추가: (a) 지도 모드에서 "전략 지도" 텍스트, (b) 도시 이름 "낙양", "허창" 중 하나, (c) 화면 어디든 한글 2음절 문자열 존재. 주의: 스크린 텍스트는 NUL 문자 섞일 수 있으니 strip한 뒤 매칭할 것. moonscript라 `local` 금지, colon call 금지(f.write(f, ...)).
3. 실행: `cd /home/bc/.openclaw/workspace/rottk2-e2e && /home/bc/.openclaw/workspace/pyro/target/debug/pyro --shot e2e_rottk2.moon` → E2E_RESULT: 12/12 (또는 n/n) all passed 떠야 성공. 실패하면 원인을 **이 레포 코드/init.lua 쪽 버그일 때만** 고치고, e2e 쪽 매칭 문제면 e2e만 고쳐라.
4. 슛샷 2장: 새 moon 스크립트 shot_ko.moon 작성 — 게임 열어 세력 선택(조조) 후 Enter, 'm'으로 전략지도 진입, pyro --shot으로 media/rottk2_ko_map.png 저장 (기존 shot_map.moon 패턴 답습). 두 번째는 내정 화면 media/rottk2_ko_city.png.
5. 픽셀 검증(핵심): media/rottk2_ko_map.png 를 python(PIL 있으면 좋고 없으면 png 디코딩 직접)으로 읽어 (a) 파일 크기 10KB 이상, (b) 파벌 컬러 계열 픽셀(#5a78f0 계열 曹操 파랑 계열 등 faction_color hex ±40 허용)이 이미지 전체 픽셀의 0.05% 이상 존재 → px 레이어가 실제로 렌더됐다고 판정. 결과를 stdout에 PRINT. 파벌 색은 init.lua faction_color 테이블에서 읽어서 계산할 것.
6. `luajit tests/test_engine.lua && luajit tests/test_ui.lua` 재확인 GREEN.
7. git: rottk2 레포에서 `git add -A && git commit -m "v0.7: full Korean localization + pixel-layer graphical strategy map"` (push 없이).

최종 출력 형식 (한 줄씩):
E2E=nn/nn SHOTS=ok|fail PIXELS=ok|fail(hex% 비율) TESTS=green|red COMMIT=<hash> BLOCKERS=<없으면 none>
