# MISSION MANUAL-REFRESH — V ROTTK 매뉴얼 PDF를 v0.7.3 기준으로 (agy3)

매뉴얼 초안(12p, /home/bc/.openclaw/workspace/rottk2/manual/)은 이미 존재하고 agy2가 커밋함. 단, v0.7.3 릴리스(e36c727) **이전** 자산으로 만들어져서 최신 스크린샷과 종료 키가 빠져 있을 가능성이 높음. 이걸 갱신하는 패스만 수행하라. 코드 변경 금지 — manual/ 파일만 손댄다.

1. cd /home/bc/.openclaw/workspace/rottk2 && git pull --rebase. v0.7.3 코드(종료 키, inspect 패널, "V ROTTK" 브랜드)가 master에 있는지 git log로 확인.
2. init.lua/pyro-plugin.moon 의 **실제 키 입력**을 읽어 조작키 표를 정확히 갱신 (종료 키 + 확인 프롬프트 포함). 화면 힌트 문구도 실제 구현대로.
3. media/ 의 최신 스크린샷(rottk2_ko_map.png, rottk2_ko_city.png, rottk2_inspect.png 등)으로 매뉴얼 속 이미지를 교체. inspect 장면이 매뉴얼에 반드시 포함 (장수 상세 화면 장).
4. 표기 일관성: 게임명 "V ROTTK", 별칭 V삼국지. 전체 한국어 유지, 한자 없음.
5. 기존 렌더러/소스로 재렌더 → 같은 경로 덮어쓰기: manual/ROTTK2_manual_ko_v1.pdf (버전 표기는 v1.1). 페이지 10~16 유지, 이미지 실제 삽입 확인(pypdf), 한글 추출 정상.
6. git add manual/ && pull --rebase && push (author movablecode <sangmin.lna@gmail.com>). 인덱스 저장소·코드 파일 손대지 말 것.
7. final report 한 줄: `MANUAL=refreshed pages=<N> size=<bytes> keys=quit_doc<ok|fix> shots=v073 fonts=ok push=ok PDF=/home/bc/.openclaw/workspace/rottk2/manual/ROTTK2_manual_ko_v1.pdf BLOCKERS=<...>`

모델 Gemini Helium 확인 후 착수.
