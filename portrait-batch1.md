# Portrait Batch 1 — 청크-1 (30장: 파일럿 3 + 신규 27)

스타일 최종 확정(2026-12-25): KOEI 삼국지3/4풍 셀 일러스트 — 굵은 먹선 아웃라인 + 플랫 셀 채색 + 2톤 셀 섀도 + 단색 파스텔 배경. 원화(gpt-image-2, 1199x1312급) → `tools/cel16.py`로 144×216(data/portraits) + 288×432(data/portraits_lg) 16컬러 ED0.35 타일.

프롬프트 공식:
`Retro 90s Korean console strategy game character portrait: bust of ... HAND-DRAWN CEL illustration with BOLD DARK INK OUTLINES, FLAT saturated color fills, minimal 2-tone cel shadows, NO painterly texture, NO photorealism, NO gradients. Plain solid pastel <bg> background ... no text.`

## 파일럿 (완료, 배치 예정)
| 파일 | 인물 | 원화 |
|---|---|---|
| guanyu | 관우 (성인·녹포·월도 눈썹) | media/tool-image-generation/image-1---8f836b73-…-5c003badc291.png |
| simayi | 사마의 (매눈·남색 관복) | image-1---57425199-…-d815ada3540c.png |
| diaochan | 초선 (홍치마·비파) | image-1---e34d566b-…-deb14834c99f.png |

## 신규 27 (id = data/portraits/<id>.png)
### 통치자
- **caocao** 조조: 간웅, 중년, 먹검은 갑의에 푸른 망토, 날카로운 눈, 옅은 수염 — bg pale amber
- **liubei** 유비: 인덕한 중년, 담황색 도포, 온유한 눈, 긴 팔 — bg pale sage
- **sunquan** 손권:젊은 군주, 자줏빛 갑의+호피 문양, 강단, 둥근 얼굴 — bg pale cyan
- **caopi** 조비: 젊은 문인 황제, 흑금 곤복, 냉정한 눈 — bg pale gold
- **dongzhuo** 동탁: 흉악한 노비만, 기름진 얼굴, 짙은 회갈색 관복, 적안 — bg pale rust

### 도독/책사
- **zhouyu** 주유: 젊은 도독, 은백+녹 갑의에 푸른 망토, 풍류의 미소 — bg pale teal
- **luxun** 육손: 서생 도독, 담홍 갑의+두건, 총기 어린 젊은 상 — bg pale rose
- **zhugeliang** 제갈량: 사모+학우선, 월백 도포, 초연 — bg pale jade
- **xunyu** 순욱: 우아한 서인, 청록 관복, 단정한 수염 — bg pale blue
- **guojia** 곽가: 기인 책사, 느슨한 남색 건의, 술잔, 깊은 눈 — bg pale violet
- **pangtong** 방통: 추남 책사, 거친 베도포, 뚱뚱한 얼굴, 익살 — bg pale olive
- **jiaxu** 가후: 냉혹 노 책사, 그늘진 눈, 흑홍 관복, 옅은 흰 수염 — bg pale slate
- **lusu** 노숙: 후량한 사신, 원통 안경 없이 온후한 중년, 황록 도포 — bg pale wheat

### 무장
- **lubu** 여포: 전성 무장, 금당 태아두금관+비미모, 극금 갑의 — bg pale crimson
- **zhaoyun** 조운: 백은 갑의+백투구, 은총 긴 창, 준수 — bg pale steel
- **zhangfei** 장비: 뇌성 위엄, 뾰족 흑염수염, 박대검, 호피 반폐 — bg pale orange
- **machao** 마초: 백은사자투구, 백갑, 서량 소왕의 준수 — bg pale silver
- **ganning** 감녕: 패역 수군, 비단 복식, 허리 방울, 도적 흉터 — bg pale coral
- **taishici** 태사자: 과용 청장, 단병 검객, 적투 건 — bg pale lime
- **yanliang** 안량: 거구 대창 무장, 무거운 투구, 거만한 상 — bg pale sand
- **wenchou** 문추: 장부 도끼창, 검은 현갑, 우락 — bg pale khaki
- **zhangliao** 장료: 침착 명장, 은갈철 갑, 날카로운 콧수염 — bg pale iron
- **xiahoudun** 하후돈: 독안 노장, 좌안 안대, 무거운 창 — bg pale brown
- **weiyan** 위연: 반골의 장수, 사시눈, 검은 경갑, 비수 — bg pale brick

### 미인
- **daqiao** 대교: 청초 미녀, 연두 저고리+분홍 치마, 비녀 — bg pale pink
- **xiaoqiao** 소교: 발랄 막내, 자주 저고리, 단아한 쌍계 — bg pale lilac
- **sunshangxiang** 손상향: 여전사, 홍 피갑+단검, 총명한 눈, 높은马尾 — bg pale peach
- **huangyueying** 황월영: 재녀, 먹이 묻은 손, 목공 도구 배경 없이 남청 복장, 지적인 — bg pale mint

## 처리·검수
- 웨이브 9장씩 dispatch → 후보 원화 육안 검수(얼굴 상체 구도, 글자 없음) → cel16.py 144×216 + 288×432 → montage → 커밋.
- 커밋: `portraits: batch-1 cel-style 16-color set (27 officers)`
