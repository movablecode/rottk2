# MISSION M-IMG-B: 초상화 이미지 + 화면 전체 그래픽화 (agy2)

작업dir: /home/bc/.openclaw/workspace/rottk2 (v0.7.1)
금지: push/tag/dist/인덱스/~/.local·~/.config 열람. 로컬 커밋만. LuaJIT 5.1. moon: local·colon call 금지.
동시작업: agy가 init.lua의 **draw_map_px()만** 건드린다. 너는 init.lua에서 **px.image 관련 신규 함수 + 도시/장수 패널**만 수정 — 겹침 Avoidance: draw_map_px 본문 수정 금지, 신규 local 함수+패널 코드만. 충돌 나면 내일 감독이 병합.

## 배경
사용자: "전반적으로 게임에 이미지 픽셀이 전혀 없어" + "장수 얼굴 초상화는 어떻게 봐?" 
px.image 확인됨: .png만, **plugins dir/working dir 하단** 파일만 허용 (pixel_layer.rs resolve_image_path). 즉 data/portraits/*.png 번들하면 실행 중 렌더 가능.

## 임무
1. **초상화 카드 생성기** tools/make_portraits.py (python PIL):
   - data/officers.lua 파싱 (id,name,zi,stats). 상위 60명(기본 stat 합 상위 + 각 파벌 대표 포함) 카드 생성 → data/portraits/<id>.png (336x448).
   - 카드 디자인: 목판화 느낌 — 베이지 배경(#e8dcc0), 어두운 이중 테두리, 상단 60%는 초상화 실루엣(원형/head-shoulders 형상 다크 그레이, 파벌 색 띠), 하단에 **한글 이름 크게** + 자(字) + stat 라인. PIL 기본 폰트로 한글 안 나올 수 있으니: system Noto Sans CJK 탐색(fc-list | grep -i "cjk\|nanum"), 없으면 **폰트 없이 도형 전용 카드**(파벌 문양+줄무늬 이력)로 만들고 그 사실 보고.
   - 파벌 색은 init.lua faction_color 매핑 따를 것.
2. **px.image 로드·렌더 (init.lua)**:
   - load_portrait(oid): px().load_image? 실제 px API 이름 lua_vm.rs grep 확인 (image 관련 메서드명·시그니처 실측).
     **확인된 시그니처: `px.load_image(path) -> handle|nil, w,h` 그리고 `px.image(handle_or_src, x, y [, w [, h [, alpha(0..1)]]])`.** load_image로 handle 받아서 image에 넘겨라. src는 handle 또는 path. plugins dir 절대경로는 런타임에 pyro.plugin_dir 같은 API 있나 확인, 없으면 `package.searchpath("data.cities", package.path)` 로 plugin 디렉터리 유추(require("data.cities")는 이미 동작 중) 후 절대경로 조립. px API: "load_image"/"image" 두 이름 lua_vm.rs:424/388 실존.
   - 도시 패널(내정 화면): 주재 장수 중 수석 1명의 초상 카드를 우측 상단 px.image로 (x,y,width,height 실측 맞춰). 장수 목록 열기면 선택 장수 카드 크게.
   - 이미 실패해도 화면 깨지지 말게 pcall로.
3. **전체 그래픽화**: 도시 화면 배경 px fill_rect(#191b22) + 헤더 밴드, 이벤트 팝업 텍스트 떠릴 때 px 딤 밴드. 지도 코드는 손대지 말 것.
4. 검증(직접):
   - luajit tests GREEN, e2e 15/15 (agy 동시 수정 때문에 지도 체크가 순간 깨질 수 있음 — 깨진 체크가 map 계열이면 본인 체크만 통과 확인 후 보고에 "E2E(map-checks)=degraded(mate editing)" 병기, 본인 추가 체크: 도시 화면 px.image 픽셀(베이지 #e8dcc0 계열 ≥0.5%) 확인 추가).
   - shot: 도시 화면에서 카드 베이지 픽셀 PIL 실측 print.
   - 배포 재복사(그림 포함: cp -r data), 커밋 "M-IMG-B: portrait card images (px.image) + panel graphics".
5. 최종 한 줄
FONT=kr|shapes PORTRAITS=<n장> CARDFIXEL=<%> TESTS=green E2E=<...> COMMIT=<hash> BLOCKERS=<none|...>
