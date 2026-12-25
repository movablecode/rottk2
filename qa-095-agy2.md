# agy2 QA 임무 — rottk2 v0.9.4 읽기전용 검사 (11:22)
저장소: ~/workspace/rottk2 (브랜치 main, 최신 pull 후). **수정/커밋/푸시 금지** — 결함 목록만 산출.
1. 헤드리스 스�hot: PYRO_SHOT_CJK_FONT=/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc 지정, 지도/도시/장수인스펙/대화연출 4종 /tmp/qa094_*.png 저장. 한글 토프트·레이아웃 겹침·초상화 안 뜨는 곳 적어라.
2. luajit으로 data/dialogues.lua 감사: (a) chain 길이 1인 장면 수 (b) speaker별 대사진 중복 (c) 6축 기질 분기 없는 장면 수.
3. officers/officers_ext 합산 541명 중 hist=true 카운트, 나이 0/이상치 없는지.
4. 결과 요약 + 우선순위 결함 Top5 를 /home/bc/.openclaw/workspace/rottk2/qa-report-094.md 로 저장(이 파일 하나만 쓰기 허용).
