# MISSION v0.8.3 — px 레이어 한글 tofu(□) 제거

## 발견 (주인이 직접 스크린샷 육안 확인)
v0.8.2 렌더 실측: 초상화 1:1 선명도·나이 표시는 통과. **하지만 px.text로 그리는 모든 한글이 □(tofu)로 렌더됨.**
- rottk2_ko_city.png: 헤더 "V ROTTK □□□□ | 189□...", 장수 리스트 이름줄, 하단 메시지줄 전부 □.
- rottk2_inspect.png: 타이틀, 상태 라벨(□□), 정보줄 전부 □. 숫자/ASCII/브라켓은 정상.
- 지도 화면은 터미널 셀 텍스트(put/text cell 경로)를 쓰므로 한글 정상 → **pyro 셀 텍스트 폰트는 한글 지원, px.text 빌트인 폰트는 한글 미지원**이 원인.
Sangmin 최상위 요구: UI 전부 한국어. 이 상태로 릴리즈 불가.

## 요구 구현
모든 보이는 한글 문자열이 실제로 화면에 표시될 것. 두 방법 중 택1(권장: A):

**A (권장) — 셀 텍스트 오버레이**: 도시 카드 화면·inspect 패널·메시지/종료확인 줄에서
hangul 포함 문자열을 지도 화면이 쓰는 cell-text 경로(터미널 그리드)로 그린다.
px 레이어는 그래픽(배경, 프레임, 초상화, 바)만 그리고, px.text는 ASCII/숫자 전용으로 남긴다.
레이아웃: cell 좌표로 헤더 행/상태 라벨/값을 배치, px 그래픽과 겹치지 않게 정렬할 것.

**B — px.text 한글 폰트** (pyro 수정 필요하면 금지, pyro 저장소 변경 없이 갈 것).
혼합: 숫자만 px.text도 허용.

tofu 판정 헬퍼: UI 문자열에 hangul codepoint(U+AC00–U+D7A3, U+1100–U+11FF)가 있으면 px.text로 그리지 말 것.

## 검증 게이트 (전부 통과해야 릴리즈)
1. 기존 TESTS/E2E 20/20 유지.
2. 새 E2E 체크 추가: 도시 화면과 inspect 화면 캡처 직후 **cell 텍스트 버퍼에 알려진 한글 문자열**(예: "장수 상세", "세력", "종료")이 존재하는지 어설트.
3. 스크린샷 rottk2_ko_city.png / rottk2_inspect.png 재생성 후 스크립트로 □글리프(빌트인 폰트의 tofu 패턴) 대신 한글이 보인다는 검증 — 최소 "V ROTTK" 헤더줄에 hangul 렌더 확인.
4. 초상화 1:1 선명도 유지 (도시 카드 크롭 colors ≤ 24).

## 릴리즈 v0.8.3
dist tar (git add -f), README 버전표 갱신, index 항목+재서명 push, 라이브 확인
(packages[].name=="rottk2" → 0.8.3), author movablecode <sangmin.lna@gmail.com>, pull --rebase.

## 금지
- pyro 코어 저장소 수정 금지 (플러그인 쪽으로만 해결).
- ~/.local, ~/.config 접근 금지, 서명키 출력 금지.

## 보고 (마지막 한 줄)
`TESTS=... E2E=... KO_RENDER=ok|fail TOFU=0|<n> SHARP=ok RELEASE=v0.8.3 INDEX=<sha> LIVE=ok|fail BLOCKERS=<...>`
