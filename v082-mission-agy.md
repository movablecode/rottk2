# MISSION v0.8.2 — 픽셀 초상화 1:1 렌더 fixes (sharpness bug)

## 근본 원인 (검증 완료, 그대로 고칠 것)
pyro `src/pixel_layer.rs` PxPrim::Image: 스케일 정확히 1.0일 때만 Nearest, 그 외 **Bilinear**.
현재 init.lua `draw_portrait_card`가 144×216 소스를 도시카드 210×280, inspect ~315×420으로
리사이즈 → 실렌더가 빌린리 블러. (실측: 렌더된 카드박스 색상 369개 vs 소스 9색)
Sangmin 요구: blur 없음, 선명한 픽셀. 따라서 **모든 px.image 초상화 드로잉은 반드시 소스와 1:1 픽셀 크기**로 그려라.

## 작업
1. **init.lua 렌더 경로 1:1화**
   - `draw_portrait_card(px, oid, x, y, w, h, alpha)` 시그니처 유지. 내부에서 핸들 네이티브 크기를 알고 있으므로 (load 시점 기록) `px.image(handle, cx, cy, NW, NH, alpha)` — 정확히 네이티브 크기로만 그림. w,h가 네이티브와 다르면 박스 안에 **center 정렬**로 1:1 배치하고 나머지 여백은 기존 카드 배경/프레임으로 채울 것. 절대 스케일링 금지.
   - 도시 카드: 144×216 1:1 (프레임 박스 유지, 카드 크기 자체는 그 박스에 맞게 조정).
2. **대형 초상화 세트 (inspect용)**
   - `data/portraits_src/*.png` (48×72)에서 **6× nearest 배율 288×432**를 PIL NEAREST로 베이크 → `data/portraits_lg/<oid>.png`. 팔레트 16색 유지(팔레트 고정, 리사이즈만 nearest — 색 추가 금지).
   - inspect 패널(약 315×420 영역): lg 로드, 1:1 (288×432) center. 없으면 일반 144×216 1:1로 폴백.
   - tools/bake 스크립트에 lg 베이크 추가, 커밋에 포함.
3. **중복 초상화 5인 구별** (guanyinping, zhurong, xiahoushi, xinhun, zhangchunhua — 현재 동일 해시 2그룹). seed 분기 등으로 최소한 이 5인은 서로 다른 조합으로. (상위 150은 이미 고유 — 유지)
4. **검증 게이트 (모두 통과해야 릴리즈)**
   - a. `lua tests/test_engine.lua` + E2E 20/20 기존 유지.
   - b. 슛 촬영 후 카드박스/인스펙트 포트레이트 박스 crop의 **distinct colors ≤ 24** (팔레트16+프레임AA 허용) — 스크립트로 자동 검사.
   - c. crop 내부 픽셀 블록 날카로움: `same_x` 또는 `same_y` ≥ 0.45 (3×/6× 배크 구조 확인).
   - d. 코드 검사: 초상화 px.image 호출 지점에서 w,h가 네이티브 사이즈와 다른 경로 없음 (grep/주석).
5. **릴리즈 v0.8.2**: dist tar (git add -f), README 버전표, index 항목+재서명 push, 라이브 확인 (index.json packages[].name=="rottk2" → 0.8.2), 커밋 author movablecode <sangmin.lna@gmail.com>, pull --rebase 관행 유지.

## 금지
- ~/.local, ~/.config 접근 금지. 서명키 내용 출력 금지 (키 경로만 사용).
- KOEI 자산 사용 금지. 16색 고정 팔레트 위반 금지.
- `lua tests/test_engine.lua` (lua5.1/luajit, moon 금지문법 없음).

## 보고 형식 (마지막 줄 한 줄)
`TESTS=... E2E=... SHARP11=ok|fail CROP_COLORS=<n> DUPFIX=ok|fail RELEASE=v0.8.2 INDEX=<sha> LIVE=ok|fail BLOCKERS=<...>`
