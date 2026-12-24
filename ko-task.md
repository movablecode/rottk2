# 임무: ROTTK-2 한국어화 데이터 생성

 대상 파일은 **딱 하나만 만들어라: `data/names_ko.lua`**. 다른 어떤 파일도 수정/생성 금지.

## 요구
`data/cities.lua`, `data/officers.lua`, `data/scenario189.lua`, `data/events.lua`의 모든 한자(中文) 표기를 **한국 한자음 한글 표기**로 바꾼 룩업 테이블을 만들어라. 출력은 순수 Lua 테이블 반환 파일.

형식:
```lua
return {
  city = { youzhou="유주", beiping="북평", ... },          -- cities.lua의 28개 id 전부
  faction = { han="한실", dong="동탁", ... },               -- scenario189.lua의 11개 faction id 전부 (name의 漢室/董卓 등 → 한글)
  officer = {
    caocao = { n="조조", z="맹덕" },                          -- officers.lua 222명 전부. n=이름, z=자(없으면 생략)
    ...
  },
  event = { yellow_turban="황건적의 난", ... },               -- events.lua의 이벤트 id 전부, 이벤트 title/text의 한자 문장을 자연스러운 한국어 문장으로 번역한 문자열
}
```

## 규칙
- 인명은 표준 한국 한자음. 삼국지 관례 표기 우선 (曹操=조조, 劉備=유비, 孫權=손권, 諸葛亮=제갈량, 麴義=추의, 張允=장윤, 趙岐=조기). 헷갈리는 희귀성은 자전적 한자음대로.
- 지명도 한자음 (洛陽=낙양, 長安=장안, 許昌=허창, 戚=척).
- event 테이블은 한국어 문장 (예: "184年 黄巾乱起" → "184년, 황건적의 난이 일었다"). 년수·인명 외 문체는 "~했다/~하였다" 서술형.
- id(영문 키)는 절대 바꾸지 말 것. 파일에 주석 헤더 `-- generated for ko locale` 한 줄만 허용.
- Lua 5.1 호환, UTF-8 리터럴. **222명·28성·11세력·전 이벤트가 빠져 있으면 실패다. 빠짐없이.**
- 완료 후 `luajit -e "local t=dofile('data/names_ko.lua') local c=0 for _ in pairs(t.officer) do c=c+1 end print(c)"` 실행해서 222 출력되는지 직접 확인하고, 도시 28·세력 11·이벤트 수 도 같은 식으로 세어서 확인 문장을 마지막 출력으로 인쇄하라.
