# MISSION M-PIXEL-A: 전략지도 비주얼 대대 보강 (agy)

작업dir: /home/bc/.openclaw/workspace/rottk2 (v0.7.1, clean 기준)
금지: push/tag/dist/인덱스/~/.local·~/.config. 로컬 커밋만. LuaJIT 5.1. moon: local·colon call 금지.

## 불만 배경
사용자 스크린샷: "이게 픽셀지도야? 왜 이렇게 허접해?" — 현재 지도는 검은 배경에 작은 디스크+점선만 보여 민첩 수준으로 보임. 사용자 화면 실측(참고): /home/bc/.openclaw/workspace-bc-l3m/media/inbound/openclaw-staged-fdd92da6-9398-41db-8d33-bb9eb3d6c88a/input-df3addb6-8b54-4425-bb21-36f1aad8a38d.jpg — 먼저 PIL로 이 JPG의 색상 분포/색상 수/유색픽셀%를 뽑아 기준선 print (agy가 사용자 화면 상태를 수치로 파악).

## 목표: KOEI 삼국지2/3풍 "채색 세계지도" 느낌
init.lua draw_map_px()를 다음으로 대대 보강 (의미: 지도가 '빈 화면+점'이 아니라 **색면으로 꽉 찬 지도**):
1. **세력 세력권 fill**: 각 세력별로 자기 도시들을 감싸는 반투명 폴리곤(도시 디스크 중심들 볼록껍질 + pad 40px, 알파 ~0x33 자체 색). fill polygon API 없으면 삼각형 부채 분할 fill_rect/line으로 채우거나, round_rect로 도시별 대기(大楕円) 겹쳐서세력권 뭉치 표현. 알파 지원하는 HEX "#rrggbbaa" 포맷은 이미 polyline에서 쓰임. **fill_poly(pts,color) 실존 확인됨**(lua_vm.rs FillPoly) — 볼록껍질 없이도 도시+중심점 혼든 폴리곤으로 직접 세력권 채워라.
2. **하천**: 황하/양쯔 개략 polyline 12~20세그먼트 "#3d6ea8cc" width 3~4. cities.lua 좌표계에 맞춰 수작업 좌표 상수.
3. **산지**: 지도 배경에 갈색 계열 small polyline 뭉치(산 표기 8~12곳, "#6a584488").
4. **도시**: 디스크 반지름 키우고 (r=8+pop*0.12), 성곽 느낌 정사각 round_rect 겹침. 수도는 깃발: small 삼각 pennant polyline "#e8c860".
5. **도로**: 유지하되 width 2.
6. 배경 그라데이션 느낌: 좌우 끝 dark band (#0e0f13) round_rect 두 줄.
7. 마우스 클릭 히트 판정(반지름) 새 디스크 크기에 맞춤.
8. 폴백(G.px_on=false) 현행 텍스트 지도 유지.

## 검증 (니가 직접)
- luajit tests GREEN.
- e2e_rottk2.moon 15/15 유지 (스크린 텍스트 기반 체크라 px 변경 무관해야 정상; 깨지면 수정).
- shot_ko.moon 재생성 → PIL 판정 print: (a) 비(非)배경 유색 픽셀(색상표준편차 큰 것) ≥15%, (b) 고유색 200종 이상, (c) 세력색 계열 ≥2%.
- 배포: P=/home/bc/.openclaw/workspace/pyro/target/debug/plugins/installed/rottk2 재복사.
- 커밋: "M-PIXEL-A: colored faction territories, rivers, mountains, bigger cities".

## 최종 한 줄
BASELINE=<사용자JPG유색%> COVERAGE=<유색%> COLORS=<고유색수> E2E=nn/nn TESTS=green SHOTS=ok COMMIT=<hash> BLOCKERS=<none|...>
