#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""V ROTTK (V삼국지) 90년대 정품 게임 매뉴얼 스타일 PDF 빌더 (A4, 14페이지, v2.0)."""
import os
import subprocess
import sys

ROOT = "/home/bc/.openclaw/workspace/rottk2"
MANUAL_DIR = os.path.join(ROOT, "manual")
HTML_PATH = os.path.join(MANUAL_DIR, "manual.html")
PDF_PATH = os.path.join(MANUAL_DIR, "ROTTK2_manual_ko_v2.pdf")

MAP_IMG = f"file://{ROOT}/media/rottk2_ko_map.png"
CITY_IMG = f"file://{ROOT}/media/rottk2_ko_city.png"
INSPECT_IMG = f"file://{ROOT}/media/rottk2_inspect.png"
DLG_SCENE_IMG = f"file://{ROOT}/media/dialogue_scene.png"
DLG_CHOICE_IMG = f"file://{ROOT}/media/dialogue_choice.png"

PORTRAITS = [
    ("caocao", "조조", "자 맹덕 · 통96 무72 지96 정95 매96", "균형 잡힌 능력치의 핵심 군주"),
    ("liubei", "유비", "자 현덕 · 인덕과 결속의 군주", "높은 매력과 충성 관리에 강점"),
    ("guanyu", "관우", "자 운장 · 만인지적의 맹장", "최상위 통솔과 무력으로 전선 돌파"),
    ("zhugeliang", "제갈량", "자 공명 · 천하삼분의 책사", "내정과 지략 모두 최상급 인재"),
    ("sunjian", "손견", "자 문대 · 강동의 호랑이", "남방 전선을 여는 공격형 군주"),
    ("zhouyu", "주유", "자 공근 · 강동의 명장", "전투 지휘와 외교에 모두 능함"),
    ("dongzhuo", "동탁", "자 중영 · 서량의 권신", "초기 병력과 금이 풍부한 강적"),
    ("zhaoyun", "조운", "자 자룡 · 백마의 충장", "안정적인 전투력과 높은 충성도"),
]

def portrait_grid_html():
    cards = []
    for pid, name, sub, desc in PORTRAITS:
        src = f"file://{ROOT}/data/portraits/{pid}.png"
        cards.append(f"""
        <div class="pcard">
          <img src="{src}" alt="{name} 초상화">
          <div class="pmeta">
            <div class="pname">{name}</div>
            <div class="psub">{sub}</div>
            <div class="pdesc">{desc}</div>
          </div>
        </div>""")
    return "\n".join(cards)

def build_html():
    return f"""<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="utf-8">
<title>V ROTTK — 벡터 삼국지 공식 매뉴얼 v2.0</title>
<style>
@page {{
  size: A4;
  margin: 0;
}}
* {{
  box-sizing: border-box;
  margin: 0;
  padding: 0;
}}
body {{
  font-family: "Noto Sans CJK KR", "Noto Serif CJK KR", sans-serif;
  color: #1e1c18;
  background: #e9e2d2;
  font-size: 9.5pt;
  line-height: 1.6;
}}
.page {{
  width: 210mm;
  height: 297mm;
  background: #fbf7ee;
  position: relative;
  overflow: hidden;
  page-break-after: always;
  padding: 14mm 15mm 16mm;
}}
.page:last-child {{
  page-break-after: auto;
}}
/* 90년대 인쇄 매뉴얼 이중 테두리 */
.frame {{
  width: 100%;
  height: 100%;
  border: 2.2px solid #2b251e;
  padding: 3px;
  position: relative;
}}
.frame-inner {{
  width: 100%;
  height: 100%;
  border: 1px solid #8a7858;
  padding: 10mm 11mm 12mm;
  position: relative;
}}
.pg-head {{
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  border-bottom: 1.5px solid #2b251e;
  padding-bottom: 3mm;
  margin-bottom: 6mm;
  font-size: 8pt;
  color: #6b5e46;
  letter-spacing: 0.08em;
}}
.pg-head b {{
  color: #9e2a2b;
}}
.pg-foot {{
  position: absolute;
  bottom: 5mm;
  left: 11mm;
  right: 11mm;
  border-top: 1px solid #c5b69a;
  padding-top: 2mm;
  display: flex;
  justify-content: space-between;
  font-size: 7.8pt;
  color: #6b5e46;
}}
.ch-kicker {{
  font-size: 8.5pt;
  font-weight: 700;
  color: #9e2a2b;
  letter-spacing: 0.14em;
  margin-bottom: 1.5mm;
}}
h2.ch-title {{
  font-family: "Noto Serif CJK KR", "Noto Sans CJK KR", serif;
  font-size: 20pt;
  font-weight: 700;
  color: #1e1c18;
  border-bottom: 3px double #9e2a2b;
  padding-bottom: 2.5mm;
  margin-bottom: 5.5mm;
}}
h3 {{
  font-family: "Noto Serif CJK KR", "Noto Sans CJK KR", serif;
  font-size: 11.5pt;
  color: #2b251e;
  margin: 5mm 0 2.2mm;
  padding-left: 3mm;
  border-left: 3.5px solid #b58900;
}}
p {{
  margin-bottom: 3mm;
  font-size: 9.2pt;
  line-height: 1.65;
  color: #2c2721;
}}
.lead {{
  font-size: 9.8pt;
  background: #f2ebdc;
  border: 1px solid #d7cab0;
  border-left: 4px solid #9e2a2b;
  padding: 3.5mm 4.5mm;
  margin-bottom: 4.5mm;
}}
.box {{
  background: #f3ede0;
  border: 1px solid #c9ba9c;
  padding: 3.5mm 4.5mm;
  margin: 3.5mm 0;
  font-size: 8.8pt;
}}
.box-title {{
  font-weight: 700;
  color: #9e2a2b;
  margin-bottom: 1.5mm;
  font-size: 9pt;
}}
table {{
  width: 100%;
  border-collapse: collapse;
  margin: 3mm 0 4.5mm;
  font-size: 8.4pt;
}}
th {{
  background: #2b251e;
  color: #fbf7ee;
  text-align: left;
  padding: 2.2mm 2.8mm;
  font-weight: 700;
  border: 1px solid #2b251e;
}}
td {{
  padding: 2mm 2.8mm;
  border: 1px solid #cfc1a6;
  vertical-align: top;
  background: #fffdf8;
}}
tr:nth-child(even) td {{
  background: #f6f0e3;
}}
.keycap {{
  display: inline-block;
  font-family: monospace;
  font-weight: 700;
  background: #ede5d4;
  border: 1px solid #7f7053;
  border-bottom: 2px solid #4d4330;
  border-radius: 2px;
  padding: 0 1.8mm;
  font-size: 8.2pt;
  color: #1e1c18;
}}
.grid-2 {{
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 4.5mm;
}}
.grid-3 {{
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 3.5mm;
}}
.shot {{
  width: 100%;
  border: 2px solid #2b251e;
  padding: 1.5mm;
  background: #fff;
  margin: 3mm 0 2mm;
}}
.shot img {{
  width: 100%;
  display: block;
}}
.cap {{
  font-size: 8pt;
  color: #5b503c;
  margin-bottom: 4mm;
  text-align: center;
}}
/* Cover */
.cover {{
  background: #1d1b18;
  color: #fbf7ee;
  padding: 12mm;
}}
.cover .frame {{
  border-color: #d4af37;
}}
.cover .frame-inner {{
  border-color: #8f7426;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  padding: 12mm;
  background: linear-gradient(180deg, #1b1915 0%, #26211b 55%, #191713 100%);
}}
.cover-top {{
  text-align: center;
  margin-top: 6mm;
}}
.cover-badge {{
  display: inline-block;
  border: 1.5px solid #d4af37;
  color: #f0d270;
  padding: 1.2mm 4.5mm;
  font-size: 8.5pt;
  letter-spacing: 0.22em;
  margin-bottom: 6mm;
}}
.cover-title {{
  font-family: "Noto Serif CJK KR", serif;
  font-size: 46pt;
  font-weight: 700;
  letter-spacing: 0.12em;
  color: #f6e2a1;
  line-height: 1.1;
}}
.cover-sub {{
  font-size: 15pt;
  letter-spacing: 0.24em;
  color: #dfd3b8;
  margin-top: 4mm;
}}
.cover-art {{
  margin: 8mm 0;
  display: grid;
  grid-template-columns: 1.65fr 1fr;
  gap: 5mm;
  align-items: center;
}}
.cover-art .map-box {{
  border: 2px solid #d4af37;
  padding: 1.5mm;
  background: #0f1115;
}}
.cover-art .map-box img {{
  width: 100%;
  display: block;
}}
.cover-art .port-stack {{
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 2.5mm;
}}
.cover-art .port-stack img {{
  width: 100%;
  border: 1.5px solid #c9a646;
  display: block;
}}
.cover-bottom {{
  display: flex;
  justify-content: space-between;
  align-items: flex-end;
  border-top: 1px solid #6b5826;
  padding-top: 5mm;
}}
.seal {{
  display: inline-block;
  border: 2px solid #c0392b;
  color: #f2d7d5;
  background: #7b241c;
  padding: 2.2mm 4.5mm;
  font-size: 9pt;
  font-weight: 700;
  letter-spacing: 0.12em;
}}
.cover-info {{
  text-align: right;
  font-size: 8.5pt;
  color: #cbbd9a;
  line-height: 1.6;
}}
/* TOC */
.toc-list {{
  list-style: none;
  margin-top: 4mm;
}}
.toc-list li {{
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  border-bottom: 1px dotted #a99878;
  padding: 2.6mm 0;
  font-size: 10pt;
}}
.toc-list li b {{
  color: #9e2a2b;
  margin-right: 3mm;
}}
.toc-list li span.pg {{
  font-weight: 700;
  color: #2b251e;
}}
/* Portraits */
.pgrid {{
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 3.5mm;
  margin-top: 2mm;
}}
.pcard {{
  display: grid;
  grid-template-columns: 28mm 1fr;
  gap: 3mm;
  border: 1.5px solid #2b251e;
  background: #fffdf7;
  padding: 2mm;
  align-items: center;
}}
.pcard img {{
  width: 28mm;
  height: auto;
  display: block;
  border: 1px solid #8a7858;
}}
.pname {{
  font-family: "Noto Serif CJK KR", serif;
  font-size: 12pt;
  font-weight: 700;
  color: #1e1c18;
}}
.psub {{
  font-size: 7.8pt;
  color: #9e2a2b;
  font-weight: 700;
  margin: 1mm 0;
}}
.pdesc {{
  font-size: 8.1pt;
  color: #3d352a;
  line-height: 1.45;
}}
ul.clean {{
  margin: 2mm 0 3.5mm 4.5mm;
  font-size: 9pt;
}}
ul.clean li {{
  margin-bottom: 1.8mm;
}}
</style>
</head>
<body>

<!-- PAGE 1: COVER -->
<section class="page cover">
  <div class="frame"><div class="frame-inner">
    <div class="cover-top">
      <div class="cover-badge">BILLYCREW INTERACTIVE · MANUAL</div>
      <div class="cover-title">V ROTTK</div>
      <div class="cover-sub">벡터 삼국지 — 그랜드 전략</div>
    </div>

    <div class="cover-art">
      <div class="map-box">
        <img src="{MAP_IMG}" alt="V ROTTK 전략 지도">
      </div>
      <div class="port-stack">
        <img src="file://{ROOT}/data/portraits/caocao.png" alt="조조">
        <img src="file://{ROOT}/data/portraits/liubei.png" alt="유비">
        <img src="file://{ROOT}/data/portraits/guanyu.png" alt="관우">
        <img src="file://{ROOT}/data/portraits/sunjian.png" alt="손견">
      </div>
    </div>

    <div class="cover-bottom">
      <div class="seal">매뉴얼 v1 · 2026.12</div>
      <div class="cover-info">
        <b>플랫폼</b> · 파이로 워크에어 플러그인 (rottk2)<br>
        <b>장르</b> · 벡터/픽셀 하이브리드 그랜드 전략 시뮬레이션<br>
        <b>규모</b> · 28개 도시 · 222명 장수 · 24개 역사 이벤트
      </div>
    </div>
  </div></div>
</section>

<!-- PAGE 2: PREFACE & TOC -->
<section class="page">
  <div class="frame"><div class="frame-inner">
    <div class="pg-head"><span><b>V ROTTK</b> 공식 매뉴얼</span><span>여는 글 · 목차</span></div>
    <div class="ch-kicker">PREFACE</div>
    <h2 class="ch-title">여는 글</h2>
    <p class="lead">V ROTTK(별칭 V삼국지)는 에디터 작업 공간 안에서 바로 실행되는 벡터/픽셀 하이브리드 그랜드 전략 게임입니다. 간결한 화면과 빠른 턴 전개 속에서 도시를 경영하고 장수를 기용해 천하 통일을 목표로 합니다.</p>
    <p>이 매뉴얼은 1990년대 패키지 게임 설명서의 구성으로 게임의 세계관, 화면 읽는 법, 내정과 외교, 장수 능력치, 전투 판정, 역사 이벤트, 실제 조작키를 한 권에 정리했습니다. 처음 접하는 플레이어는 제2장의 화면 해설과 제8장의 초심자 공략부터 읽으시면 빠르게 흐름을 잡을 수 있습니다.</p>

    <h3>수록 내용 한눈에 보기</h3>
    <ul class="toc-list">
      <li><span><b>제1장</b> 세계관과 시대 배경 — 189년 후한 말의 혼란</span><span class="pg">03</span></li>
      <li><span><b>제2장</b> 화면 해설 — 전략 지도</span><span class="pg">04</span></li>
      <li><span><b>제2장</b> 화면 해설 — 도시 및 내정 화면</span><span class="pg">05</span></li>
      <li><span><b>제3장</b> 플레이 절차와 내정 명령</span><span class="pg">06</span></li>
      <li><span><b>제4장</b> 외교와 세력 운영</span><span class="pg">07</span></li>
      <li><span><b>제5장</b> 장수 능력치와 충성도</span><span class="pg">08</span></li>
      <li><span><b>제5장</b> 장수 상세 화면 (인스펙트)</span><span class="pg">09</span></li>
      <li><span><b>제5장</b> 주요 인물 초상화 도감</span><span class="pg">10</span></li>
      <li><span><b>제6장</b> 전투 판정과 역사 이벤트</span><span class="pg">11</span></li>
      <li><span><b>제7장</b> 조작키 및 마우스 안내</span><span class="pg">12</span></li>
      <li><span><b>제8장</b> 초심자 공략 가이드 및 자주 묻는 질문</span><span class="pg">13</span></li>
    </ul>

    <div class="box" style="margin-top:8mm;">
      <div class="box-title">실행 안내</div>
      파이로 명령 팔레트에서 <b>rottk2:play</b>를 실행하면 워크에어 탭으로 V ROTTK가 열립니다. 시작 화면에서 세력을 고르고 역사 이벤트 단계를 선택한 뒤 <span class="keycap">Enter</span>를 누르면 189년 봄부터 게임이 시작됩니다.
    </div>
    <div class="pg-foot"><span>V ROTTK · 벡터 삼국지 매뉴얼 v1.1</span><span>02</span></div>
  </div></div>
</section>

<!-- PAGE 3: CH 1 WORLDVIEW -->
<section class="page">
  <div class="frame"><div class="frame-inner">
    <div class="pg-head"><span><b>제1장</b> 세계관과 배경</span><span>189년 후한 말</span></div>
    <div class="ch-kicker">CHAPTER 01</div>
    <h2 class="ch-title">세계관과 시대 배경</h2>
    <p class="lead">서기 189년, 오랜 외척과 환관의 전횡으로 후한 조정의 권위가 무너졌습니다. 십상시의 난과 동탁의 입성 이후 천하는 각지 제후들이 할거하는 격동의 시대로 접어듭니다.</p>

    <h3>간략 연표</h3>
    <table>
      <tr><th style="width:20%;">시기</th><th>주요 사건</th></tr>
      <tr><td>184년</td><td>황건적의 난 발발. 각지 군벌과 의병장이 세력을 키우는 계기가 됨.</td></tr>
      <tr><td>189년 봄</td><td>영제 붕어 후 십상시와 하진의 충돌. 동탁이 낙양으로 진군해 조정을 장악함.</td></tr>
      <tr><td>189년 시작</td><td>V ROTTK 시나리오 개막. 11개 세력이 중원과 변방의 28개 도시를 나눠 지배함.</td></tr>
      <tr><td>190년 이후</td><td>반동탁 연합, 군웅 할거, 중원 쟁패가 역사 이벤트 설정에 따라 전개됨.</td></tr>
    </table>

    <h3>초기 주요 세력 (189년 시나리오)</h3>
    <table>
      <tr><th style="width:18%;">세력</th><th style="width:16%;">군주</th><th style="width:18%;">수도</th><th style="width:14%;">초기 금</th><th>특징</th></tr>
      <tr><td>한실</td><td>하진</td><td>낙양</td><td>3,000</td><td>중원 요충지 보유, 사방이 전선</td></tr>
      <tr><td>동탁</td><td>동탁</td><td>장안</td><td>3,200</td><td>초기 자금과 병력이 풍부한 서북 강자</td></tr>
      <tr><td>공손찬</td><td>공손찬</td><td>북평</td><td>2,200</td><td>북방 4도시 확보, 기동전 유리</td></tr>
      <tr><td>원소</td><td>원소</td><td>남피</td><td>2,800</td><td>하북 기반의 안정적인 대세력</td></tr>
      <tr><td>도겸</td><td>도겸</td><td>하비</td><td>2,400</td><td>서주 일대 3도시, 수성 위주 운영</td></tr>
      <tr><td>조조</td><td>조조</td><td>창의</td><td>1,800</td><td>도시 1개 시작이나 최상급 인재 보유</td></tr>
      <tr><td>원술</td><td>원술</td><td>수춘</td><td>2,600</td><td>회남 요충지, 주변 경쟁 세력 다수</td></tr>
      <tr><td>손견</td><td>손견</td><td>산양</td><td>2,000</td><td>강동·장강 방면 공격적 확장 가능</td></tr>
      <tr><td>유표</td><td>유표</td><td>양양</td><td>2,600</td><td>형주 4도시 보유, 수비와 축적에 강점</td></tr>
      <tr><td>유언</td><td>유언</td><td>성도</td><td>2,400</td><td>익주 깊숙한 지형, 안정적 내정 기반</td></tr>
      <tr><td>사섭</td><td>사섭</td><td>교지</td><td>1,400</td><td>남방 외곽 3도시, 느긋한 장기 운영</td></tr>
    </table>
    <div class="pg-foot"><span>V ROTTK · 벡터 삼국지 매뉴얼 v1.1</span><span>03</span></div>
  </div></div>
</section>

<!-- PAGE 4: CH 2 SCREEN GUIDE (MAP) -->
<section class="page">
  <div class="frame"><div class="frame-inner">
    <div class="pg-head"><span><b>제2장</b> 화면 해설</span><span>전략 지도</span></div>
    <div class="ch-kicker">CHAPTER 02-1</div>
    <h2 class="ch-title">화면 해설 — 전략 지도</h2>
    <p>내정 화면에서 <span class="keycap">m</span> 키를 누르면 전체 28개 도시와 세력권, 강, 산맥, 도로가 한눈에 들어오는 전략 지도가 열립니다. 방향키로 도시를 옮기거나 마우스로 도시를 직접 클릭해 선택할 수 있습니다.</p>

    <div class="shot">
      <img src="{MAP_IMG}" alt="V ROTTK 전략 지도 화면">
    </div>
    <div class="cap">그림 1 · 픽셀 레이어 위에 그려진 189년 전략 지도 화면 (세력권·강·산맥·도로·도시 원)</div>

    <div class="grid-2">
      <div class="box">
        <div class="box-title">① 상단 정보 띠</div>
        현재 연도와 계절, 플레이 중인 세력 이름, 보유 금, 지배 도시 수를 표시합니다. 전황을 훑어볼 때 가장 먼저 확인하는 영역입니다.
      </div>
      <div class="box">
        <div class="box-title">② 채색 세력권과 지형</div>
        각 세력의 영토가 파스텔 톤 다각형으로 표시되며, 황하·장강·한수 강줄기와 주요 산맥 능선, 도시를 잇는 도로망이 함께 그려집니다.
      </div>
      <div class="box">
        <div class="box-title">③ 도시 원과 선택 강조</div>
        인구가 큰 도시일수록 원이 큽니다. 각 세력의 수도는 금색 테두리, 현재 커서가 놓인 도시는 밝은 흰색 테두리로 강조됩니다.
      </div>
      <div class="box">
        <div class="box-title">④ 하단 도시 요약 띠</div>
        선택한 도시의 소유 세력, 병력, 농림, 상업, 성벽 수치와 인접 도시 목록, 조작 안내가 두 줄로 표시됩니다.
      </div>
    </div>

    <div class="box">
      <div class="box-title">지도에서 바로 할 수 있는 행동</div>
      내 소유 도시를 고른 뒤 <span class="keycap">Enter</span>를 누르면 해당 도시의 내정 화면으로 돌아갑니다. <span class="keycap">a</span>를 누르면 인접 적 도시 목록이 열려 곧바로 공격 출병을 준비할 수 있습니다.
    </div>
    <div class="pg-foot"><span>V ROTTK · 벡터 삼국지 매뉴얼 v1.1</span><span>04</span></div>
  </div></div>
</section>

<!-- PAGE 5: CH 2 SCREEN GUIDE (CITY) -->
<section class="page">
  <div class="frame"><div class="frame-inner">
    <div class="pg-head"><span><b>제2장</b> 화면 해설</span><span>도시 · 내정 화면</span></div>
    <div class="ch-kicker">CHAPTER 02-2</div>
    <h2 class="ch-title">화면 해설 — 도시 및 내정</h2>
    <p>게임을 시작하면 가장 먼저 만나는 주 화면입니다. 좌측에서 내 도시를 고르고, 중앙에서 주둔 장수와 능력치를 확인하며, 우측에서 내정·외교·출병 명령을 내립니다.</p>

    <div class="shot">
      <img src="{CITY_IMG}" alt="V ROTTK 도시 및 내정 화면">
    </div>
    <div class="cap">그림 2 · 도시 및 내정 화면 (상단 픽셀 헤더 띠와 우측 상단 수석 장수 초상화 카드)</div>

    <div class="grid-3">
      <div class="box">
        <div class="box-title">상단 헤더 띠</div>
        세력명, 연도, 계절, 금, 보유 도시 수, 종료 안내(종료: Q)와 선택 도시의 병력·농림·상업·축성·충성을 1~2행에 깔끔하게 표시합니다.
      </div>
      <div class="box">
        <div class="box-title">도시 목록 · 장수 표</div>
        좌측에 내 영토 목록과 행동 완료 여부가 표시되며, 중앙에는 해당 도시 주둔 장수들이 무력 순으로 정렬됩니다. 장수 행을 클릭하거나 <span class="keycap">i</span>를 누르면 상세 화면이 열립니다.
      </div>
      <div class="box">
        <div class="box-title">초상화 카드 · 명령 패널</div>
        우측 상단에 수석 장수의 목판화풍 초상화 카드가 표시되고, 그 아래로 명령 키 안내와 실행 결과 메시지가 나타납니다.
      </div>
    </div>

    <h3>로그 줄 읽는 법</h3>
    <p>화면 하단 5줄에는 최근에 일어난 전투, 외교, 이벤트, 경고 기록이 연도/월과 함께 표시됩니다. 붉은색은 전투·경고, 금색은 역사 이벤트, 초록색은 외교 소식을 뜻합니다.</p>
    <div class="pg-foot"><span>V ROTTK · 벡터 삼국지 매뉴얼 v1.1</span><span>05</span></div>
  </div></div>
</section>

<!-- PAGE 6: CH 3 TURN & DOMESTIC -->
<section class="page">
  <div class="frame"><div class="frame-inner">
    <div class="pg-head"><span><b>제3장</b> 플레이 절차와 내정</span><span>턴 순환 · 내정 명령</span></div>
    <div class="ch-kicker">CHAPTER 03</div>
    <h2 class="ch-title">플레이 절차와 내정</h2>
    <p class="lead">V ROTTK는 턴제 전략 게임입니다. 매 턴 내 도시마다 한 번씩 내정이나 군사 명령을 내린 뒤, <span class="keycap">t</span> 키로 턴을 넘겨 계절 변화와 AI 세력의 행동을 진행합니다.</p>

    <h3>턴 순환 흐름</h3>
    <table>
      <tr><th style="width:12%;">단계</th><th style="width:28%;">항목</th><th>설명</th></tr>
      <tr><td>1단계</td><td>도시 선택</td><td><span class="keycap">↑</span>/<span class="keycap">↓</span> 또는 <span class="keycap">j</span>/<span class="keycap">k</span>로 명령을 내릴 내 도시를 선택합니다.</td></tr>
      <tr><td>2단계</td><td>명령 실행</td><td>징병, 농림, 상업, 축성, 공격, 병량 수송 중 하나를 실행합니다. 실행한 도시는 “완료”로 표시됩니다.</td></tr>
      <tr><td>3단계</td><td>외교 및 정비</td><td>필요하면 <span class="keycap">d</span>로 외교를 시도하거나 <span class="keycap">S</span>로 현재 진행을 저장합니다.</td></tr>
      <tr><td>4단계</td><td>턴 종료</td><td><span class="keycap">t</span>를 누르면 월·계절이 넘어가고 수입 정산, AI 세력 행동, 역사 이벤트가 순서대로 처리됩니다.</td></tr>
    </table>

    <h3>내정 및 군사 명령 표</h3>
    <table>
      <tr><th style="width:12%;">키</th><th style="width:18%;">명령</th><th style="width:20%;">우선 장수 능력치</th><th>효과와 활용 팁</th></tr>
      <tr><td><span class="keycap">r</span></td><td>징병</td><td>매력</td><td>도시 병력을 늘립니다. 병력이 넉넉해야 공방전에서 유리합니다.</td></tr>
      <tr><td><span class="keycap">f</span></td><td>농림</td><td>정치</td><td>농림 수치를 높여 장기적인 보급과 도시 성장을 돕습니다.</td></tr>
      <tr><td><span class="keycap">c</span></td><td>상업</td><td>지력</td><td>상업 수치를 높여 금 수입 기반을 강화합니다.</td></tr>
      <tr><td><span class="keycap">g</span></td><td>축성</td><td>통솔</td><td>성벽 방어도를 높여 적의 공격에 맞선 수성 능력을 강화합니다.</td></tr>
      <tr><td><span class="keycap">w</span></td><td>병량 수송</td><td>—</td><td>인접한 아군 도시에 여유 병력(4,000 이상 차이)이 있을 때 현재 도시로 보충합니다.</td></tr>
      <tr><td><span class="keycap">a</span></td><td>공격</td><td>무력 / 통솔</td><td>인접한 적 도시 목록을 열어 출병 목표를 고릅니다.</td></tr>
    </table>

    <div class="box">
      <div class="box-title">담당 장수 자동 선발</div>
      내정 명령을 내릴 때 별도로 장수를 고르지 않아도, 엔진이 해당 도시에 주둔한 장수 중 명령에 가장 알맞은 능력치가 높은 장수를 자동으로 선발해 실행합니다.
    </div>
    <div class="pg-foot"><span>V ROTTK · 벡터 삼국지 매뉴얼 v1.1</span><span>06</span></div>
  </div></div>
</section>

<!-- PAGE 7: CH 4 DIPLOMACY & REALM -->
<section class="page">
  <div class="frame"><div class="frame-inner">
    <div class="pg-head"><span><b>제4장</b> 외교와 세력 운영</span><span>동맹 · 휴전 · 저장</span></div>
    <div class="ch-kicker">CHAPTER 04</div>
    <h2 class="ch-title">외교와 세력 운영</h2>
    <p>모든 전선에서 동시에 싸우면 병력과 자금이 빠르게 소모됩니다. 외교 화면을 열어 한쪽 방향의 안전을 확보하고, 주력을 한 전선에 집중하는 운영이 중요합니다.</p>

    <h3>외교 명령 (<span class="keycap">d</span> 키로 외교 패널 열기)</h3>
    <table>
      <tr><th style="width:12%;">키</th><th style="width:18%;">행동</th><th>효과</th></tr>
      <tr><td><span class="keycap">a</span></td><td>동맹 요청</td><td>상대 세력과 동맹 관계를 맺습니다. 배후의 안전을 확보할 때 유용합니다.</td></tr>
      <tr><td><span class="keycap">t</span></td><td>휴전 요청</td><td>일시적으로 교전을 멈춰 내정과 병력 재정비 시간을 법니다.</td></tr>
      <tr><td><span class="keycap">w</span></td><td>선전포고</td><td>상대 세력과 전쟁 상태에 들어갑니다. 확장 대상에게 사용합니다.</td></tr>
      <tr><td><span class="keycap">Esc</span></td><td>취소</td><td>외교 패널을 닫고 내정 화면으로 돌아갑니다.</td></tr>
    </table>

    <h3>외교 관계 상태</h3>
    <ul class="clean">
      <li><b>교전</b> — 붉은색으로 표시되며, 서로 인접한 도시를 공격할 수 있습니다.</li>
      <li><b>동맹</b> — 초록색으로 표시되며, 우호 관계를 유지하는 세력입니다.</li>
      <li><b>통로</b> — 회색으로 표시되는 기본 상태입니다. 필요에 따라 동맹이나 선전포고로 전환합니다.</li>
    </ul>

    <h3>저장 및 불러오기</h3>
    <p>내정 화면에서 <span class="keycap">S</span>(대문자)를 누르면 현재 상태가 파일로 저장되며, <span class="keycap">L</span>(대문자)을 누르면 저장된 진행을 불러옵니다. 큰 전투나 외교 결정을 내리기 전에 저장해 두는 습관을 권합니다.</p>

    <h3>승리와 패배 조건</h3>
    <div class="grid-2">
      <div class="box">
        <div class="box-title">승리 조건</div>
        지도의 모든 세력을 제압하고 천하의 모든 도시를 장악하면 천하 통일로 승리합니다.
      </div>
      <div class="box">
        <div class="box-title">패배 조건</div>
        플레이어 세력이 보유한 도시가 모두 함락되어 영토를 잃으면 게임에서 패배합니다.
      </div>
    </div>
    <div class="pg-foot"><span>V ROTTK · 벡터 삼국지 매뉴얼 v1.1</span><span>07</span></div>
  </div></div>
</section>

<!-- PAGE 8: CH 5 OFFICERS -->
<section class="page">
  <div class="frame"><div class="frame-inner">
    <div class="pg-head"><span><b>제5장</b> 장수</span><span>능력치 · 충성도 · 성장</span></div>
    <div class="ch-kicker">CHAPTER 05-1</div>
    <h2 class="ch-title">장수와 능력치</h2>
    <p class="lead">V ROTTK에는 222명의 장수가 등장합니다. 각 장수는 다섯 가지 능력치와 충성도를 지니며, 도시의 내정 효율과 전투 결과를 좌우합니다.</p>

    <h3>5대 능력치 설명</h3>
    <table>
      <tr><th style="width:16%;">능력치</th><th style="width:24%;">주요 쓰임새</th><th>상세 설명</th></tr>
      <tr><td><b>통솔</b></td><td>축성 · 부대 지휘</td><td>병력을 지휘해 전투 효율을 높이고 수성 보강에 기여합니다.</td></tr>
      <tr><td><b>무력</b></td><td>공격 · 일기토</td><td>전투 시 주력 선봉으로 나서며 높은 돌파력을 발휘합니다.</td></tr>
      <tr><td><b>지력</b></td><td>상업 · 전략 판정</td><td>상업 개발 효율을 높이고 전황을 유리하게 이끕니다.</td></tr>
      <tr><td><b>정치</b></td><td>농림 · 도시 경영</td><td>농림 발전과 세력 기반 확충에 핵심적인 능력입니다.</td></tr>
      <tr><td><b>매력</b></td><td>징병 · 인망 관리</td><td>징병 효율을 높이고 세력 내부 결속에 영향을 줍니다.</td></tr>
    </table>

    <h3>충성도와 상태</h3>
    <ul class="clean">
      <li><b>충성도 색상</b> — 도시 패널에서 80 초과는 초록색(매우 안정), 45~80은 흰색(보통), 45 미만은 붉은색(주의)으로 표시됩니다.</li>
      <li><b>부상과 사망</b> — 치열한 전투를 치르면 장수가 부상을 입을 수 있으며, 도시 상세 줄에 “부상 N명”으로 표시됩니다. 시간이 지나며 수명이 다해 세상을 떠나는 장수도 있습니다.</li>
      <li><b>경험과 성장</b> — 전투와 내정을 거듭하면 장수가 경험을 쌓아 능력치가 성장할 수 있습니다.</li>
    </ul>

    <div class="box">
      <div class="box-title">초상화 카드 보는 법</div>
      도시 화면 우측 상단에는 현재 도시에 주둔한 장수 중 능력치 합이 가장 높은 수석 장수의 목판화풍 초상화 카드가 표시됩니다. 카드에는 세력 색 띠, 이름, 자, 5대 능력치가 함께 인쇄되어 있어 한눈에 핵심 인재를 파악할 수 있습니다.
    </div>
    <div class="pg-foot"><span>V ROTTK · 벡터 삼국지 매뉴얼 v1.1</span><span>08</span></div>
  </div></div>
</section>

<!-- PAGE 9: CH 5 OFFICER INSPECT (v0.7.3) -->
<section class="page">
  <div class="frame"><div class="frame-inner">
    <div class="pg-head"><span><b>제5장</b> 장수</span><span>상세 화면 (인스펙트)</span></div>
    <div class="ch-kicker">CHAPTER 05-2</div>
    <h2 class="ch-title">장수 상세 화면 (인스펙트)</h2>
    <p class="lead">도시 내정 화면에서 주둔 장수 행을 클릭하거나 <span class="keycap">i</span> 키를 누르면 해당 장수의 대형 초상화 카드와 전체 능력치 막대를 한눈에 보는 상세 화면이 열립니다.</p>

    <div class="shot">
      <img src="{INSPECT_IMG}" alt="V ROTTK 장수 상세 화면">
    </div>
    <div class="cap">그림 3 · 장수 상세(인스펙트) 화면 — 대형 초상화 카드, 기본 신상, 5대 능력치 막대 및 조작 안내</div>

    <div class="grid-3">
      <div class="box">
        <div class="box-title">신상 · 한 줄 프로필</div>
        이름, 자, 소속 세력, 거처 도시, 활동 상태, 나이, 충성도, 공적, 부상 여부와 생몰 연대 기반의 한 줄 역할 설명을 함께 보여 줍니다.
      </div>
      <div class="box">
        <div class="box-title">5대 능력치 막대</div>
        통솔·무력·지력·정치·매력을 색상 막대와 숫자로 시각화해 장수의 강점과 적임 임무를 즉시 파악할 수 있습니다.
      </div>
      <div class="box">
        <div class="box-title">텍스트 폴백 지원</div>
        픽셀 레이어를 사용할 수 없는 환경에서도 동일한 신상 정보와 문자형 능력치 막대가 깔끔하게 표시됩니다.
      </div>
    </div>

    <h3>상세 화면 조작</h3>
    <ul class="clean">
      <li><span class="keycap">↑</span>/<span class="keycap">↓</span> 또는 <span class="keycap">j</span>/<span class="keycap">k</span> — 같은 도시에 주둔 중인 이전·다음 장수로 즉시 이동합니다.</li>
      <li><span class="keycap">Esc</span> / <span class="keycap">Enter</span> / <span class="keycap">i</span> / 화면 클릭 — 상세 화면을 닫고 내정 화면으로 복귀합니다.</li>
      <li><span class="keycap">Q</span> — 종료 확인 프롬프트를 엽니다.</li>
    </ul>
    <div class="pg-foot"><span>V ROTTK · 벡터 삼국지 매뉴얼 v1.1</span><span>09</span></div>
  </div></div>
</section>

<!-- PAGE 10: CH 5 PORTRAIT GALLERY -->
<section class="page">
  <div class="frame"><div class="frame-inner">
    <div class="pg-head"><span><b>제5장</b> 장수</span><span>주요 인물 초상화 도감</span></div>
    <div class="ch-kicker">CHAPTER 05-2</div>
    <h2 class="ch-title">주요 인물 초상화 도감</h2>
    <p>게임 안에 기본 내장된 자체 제작 목판화풍 초상화 카드 60장 중 대표 인물 8명을 소개합니다.</p>
    <div class="pgrid">
      {portrait_grid_html()}
    </div>
    <div class="pg-foot"><span>V ROTTK · 벡터 삼국지 매뉴얼 v1.1</span><span>10</span></div>
  </div></div>
</section>

<!-- PAGE 10: CH 6 BATTLE & EVENTS -->
<section class="page">
  <div class="frame"><div class="frame-inner">
    <div class="pg-head"><span><b>제6장</b> 전투와 역사 이벤트</span><span>공방전 · 이벤트 단계</span></div>
    <div class="ch-kicker">CHAPTER 06</div>
    <h2 class="ch-title">전투와 역사 이벤트</h2>

    <h3>반자동 전투 진행</h3>
    <p>내정 화면이나 전략 지도에서 <span class="keycap">a</span> 키를 누르면 인접한 적 도시 목록이 나타납니다. <span class="keycap">↑</span>/<span class="keycap">↓</span>로 목표 도시를 고른 뒤 <span class="keycap">Enter</span>를 누르면 출진 명령이 내려집니다.</p>
    <p>출진 시 해당 도시에 있는 장수 중 무력(또는 통솔)이 가장 높은 장수가 자동으로 지휘관으로 나서며, 전투 결과는 하단 로그와 메시지 창에 즉시 기록됩니다.</p>

    <h3>승패를 가르는 요소</h3>
    <table>
      <tr><th style="width:22%;">요소</th><th>전투에 미치는 영향</th></tr>
      <tr><td><b>출진 병력과 수비 병력</b></td><td>기본적인 전선 유지와 손실 규모를 결정하는 가장 큰 요소입니다.</td></tr>
      <tr><td><b>지휘관 능력치</b></td><td>지휘관의 무력과 통솔이 높을수록 공격·방어 효율이 상승합니다.</td></tr>
      <tr><td><b>성벽 방어도</b></td><td>수비 도시의 축성 수치가 높을수록 공격 측이 더 큰 피해를 입습니다.</td></tr>
      <tr><td><b>전장의 운 요소</b></td><td>매 전투마다 약간의 난수 보정이 더해져 아슬아슬한 접전에서는 의외의 결과가 나오기도 합니다.</td></tr>
    </table>

    <h3>역사 이벤트 반영 단계</h3>
    <p>시작 화면에서 <span class="keycap">h</span> 키를 눌러 역사 이벤트의 반영 수준을 세 단계로 순환 선택할 수 있습니다. V ROTTK에는 총 24개의 역사 이벤트가 수록되어 있습니다.</p>
    <table>
      <tr><th style="width:16%;">단계</th><th style="width:18%;">표시</th><th>설명</th></tr>
      <tr><td>0</td><td><b>자유</b></td><td>역사 이벤트 제약을 최소화해 자유로운 가상 전개로 즐깁니다.</td></tr>
      <tr><td>1</td><td><b>준역사</b></td><td>기본값. 주요 역사 이벤트가 일정 확률로 발생해 긴장감과 변주를 함께 줍니다.</td></tr>
      <tr><td>2</td><td><b>역사</b></td><td>조건이 맞는 시기에 역사 이벤트가 확실하게 발생해 원전 흐름에 가까운 전개를 경험합니다.</td></tr>
    </table>
    <div class="pg-foot"><span>V ROTTK · 벡터 삼국지 매뉴얼 v1.1</span><span>11</span></div>
  </div></div>
</section>

<!-- PAGE 11: CH 7 CONTROLS -->
<section class="page">
  <div class="frame"><div class="frame-inner">
    <div class="pg-head"><span><b>제7장</b> 조작키 안내</span><span>키보드 · 마우스</span></div>
    <div class="ch-kicker">CHAPTER 07</div>
    <h2 class="ch-title">조작키 및 마우스 안내</h2>
    <p>모든 조작키는 실제 게임 코드 기준으로 정리했습니다. 대문자와 소문자를 구분하는 저장·불러오기 키에 유의하세요.</p>

    <h3>시작 화면</h3>
    <table>
      <tr><th style="width:24%;">키</th><th>동작</th></tr>
      <tr><td><span class="keycap">1</span>~<span class="keycap">9</span>, <span class="keycap">0</span>, <span class="keycap">Q</span>, <span class="keycap">W</span></td><td>플레이할 세력 선택</td></tr>
      <tr><td><span class="keycap">h</span> / <span class="keycap">H</span></td><td>역사 이벤트 반영 단계 순환 (자유 → 준역사 → 역사)</td></tr>
      <tr><td><span class="keycap">Enter</span></td><td>선택한 세력으로 게임 시작</td></tr>
      <tr><td><span class="keycap">Esc</span></td><td>게임 종료 (워크에어 탭 닫기)</td></tr>
    </table>

    <h3>내정 화면 · 공격 · 외교</h3>
    <table>
      <tr><th style="width:24%;">키</th><th style="width:18%;">화면</th><th>동작</th></tr>
      <tr><td><span class="keycap">↑</span>/<span class="keycap">↓</span> 또는 <span class="keycap">j</span>/<span class="keycap">k</span></td><td>공통 목록</td><td>도시, 공격 목표, 외교 대상 커서 이동</td></tr>
      <tr><td><span class="keycap">r</span> / <span class="keycap">f</span> / <span class="keycap">c</span> / <span class="keycap">g</span></td><td>내정</td><td>징병 / 농림 / 상업 / 축성 실행</td></tr>
      <tr><td><span class="keycap">w</span></td><td>내정</td><td>인접 아군 도시에서 병력 수송</td></tr>
      <tr><td><span class="keycap">a</span> / <span class="keycap">Enter</span></td><td>내정 / 공격</td><td>공격 목록 열기 / 선택한 목표 도시로 출병</td></tr>
      <tr><td><span class="keycap">d</span> → <span class="keycap">a</span>/<span class="keycap">t</span>/<span class="keycap">w</span></td><td>외교</td><td>외교 패널 열기 → 동맹 / 휴전 / 선전포고</td></tr>
      <tr><td><span class="keycap">m</span></td><td>내정 ↔ 지도</td><td>전략 지도 열기 / 닫기</td></tr>
      <tr><td><span class="keycap">i</span> / 장수 행 클릭</td><td>내정 ↔ 상세</td><td>장수 상세(인스펙트) 화면 열기</td></tr>
      <tr><td><span class="keycap">↑</span>/<span class="keycap">↓</span> 또는 <span class="keycap">j</span>/<span class="keycap">k</span></td><td>상세</td><td>이전·다음 주둔 장수로 전환</td></tr>
      <tr><td><span class="keycap">Esc</span> / <span class="keycap">Enter</span> / 클릭</td><td>상세</td><td>장수 상세 화면 닫기</td></tr>
      <tr><td><span class="keycap">t</span></td><td>내정</td><td>턴 종료 (다음 달·계절로 진행)</td></tr>
      <tr><td><span class="keycap">S</span> / <span class="keycap">L</span></td><td>내정</td><td>저장 / 불러오기 (대문자 Shift 조합)</td></tr>
      <tr><td><span class="keycap">Q</span> / <span class="keycap">q</span></td><td>플레이 공통</td><td>종료 확인(“종료하시겠습니까? (Y/N)”) 열기</td></tr>
      <tr><td><span class="keycap">Y</span> / <span class="keycap">Enter</span></td><td>종료 확인</td><td>게임 종료 (워크에어 탭 닫기)</td></tr>
      <tr><td><span class="keycap">N</span> / <span class="keycap">Esc</span></td><td>종료 확인</td><td>종료 취소 후 이전 화면으로 복귀</td></tr>
      <tr><td><span class="keycap">Esc</span></td><td>공격 / 외교 / 지도</td><td>하위 패널 취소 후 내정 화면으로 복귀</td></tr>
    </table>

    <h3>전략 지도 및 마우스</h3>
    <table>
      <tr><th style="width:24%;">입력</th><th>동작</th></tr>
      <tr><td><span class="keycap">←</span> <span class="keycap">↑</span> <span class="keycap">↓</span> <span class="keycap">→</span></td><td>지도 위에서 가장 가까운 방향의 도시로 커서 이동</td></tr>
      <tr><td><span class="keycap">Enter</span></td><td>커서가 내 도시에 있으면 내정 화면으로 전환</td></tr>
      <tr><td><span class="keycap">a</span></td><td>커서가 내 도시에 있으면 공격 목표 목록 열기</td></tr>
      <tr><td><span class="keycap">m</span> / <span class="keycap">Esc</span></td><td>전략 지도를 닫고 내정 화면으로 복귀</td></tr>
      <tr><td>마우스 클릭</td><td>지도에서 가장 가까운 도시 선택, 목록에서 도시·외교 대상 선택 및 공격 출병</td></tr>
    </table>
    <div class="pg-foot"><span>V ROTTK · 벡터 삼국지 매뉴얼 v1.1</span><span>12</span></div>
  </div></div>
</section>

<!-- PAGE 12: CH 8 TIPS & FAQ -->
<section class="page">
  <div class="frame"><div class="frame-inner">
    <div class="pg-head"><span><b>제8장</b> 초심자 공략</span><span>시작 가이드 · 자주 묻는 질문</span></div>
    <div class="ch-kicker">CHAPTER 08</div>
    <h2 class="ch-title">초심자 공략 가이드</h2>

    <div class="grid-2">
      <div class="box">
        <div class="box-title">조조로 시작하기 (중급 추천)</div>
        초기 도시가 1곳뿐이지만 조조를 비롯한 핵심 인재가 모여 있어 내정과 전투 효율이 뛰어납니다. 첫 2~3턴은 상업과 징병으로 기초 체력을 다지고, 주변과 외교로 한쪽 전선을 안정시킨 뒤 인접 약소 도시를 먼저 확보하세요.
      </div>
      <div class="box">
        <div class="box-title">유비 계열 · 손견 시작 팁</div>
        손견은 강동 방면으로 빠르게 뻗어 나갈 수 있어 초반 공격적 운영이 잘 맞습니다. 북방이나 서남방에서 안정적인 운영을 원한다면 유표나 유언처럼 도시 수가 넉넉한 세력으로 시작해 수송과 축성 감각을 익혀 보세요.
      </div>
    </div>

    <h3>초반 5턴 체크리스트</h3>
    <ul class="clean">
      <li><b>1턴</b> — <span class="keycap">m</span> 키로 지도를 열어 주변 적 세력과 인접 도시 배치를 먼저 확인합니다.</li>
      <li><b>2턴</b> — 전선 도시에는 <span class="keycap">g</span> 축성과 <span class="keycap">r</span> 징병, 후방 도시에는 <span class="keycap">f</span> 농림과 <span class="keycap">c</span> 상업을 배분합니다.</li>
      <li><b>3턴</b> — 양면 전쟁이 걱정되면 <span class="keycap">d</span> 외교로 한쪽 세력과 휴전이나 동맹을 시도합니다.</li>
      <li><b>4턴</b> — 병력 차이가 4,000을 넘는 인접 아군 도시가 있으면 <span class="keycap">w</span> 수송으로 전선에 힘을 모읍니다.</li>
      <li><b>5턴</b> — 큰 전투 직전에는 <span class="keycap">S</span>로 저장한 뒤 출병합니다.</li>
    </ul>

    <h3>자주 묻는 질문</h3>
    <table>
      <tr><th style="width:36%;">질문</th><th>답변</th></tr>
      <tr><td>게임을 완전히 닫으려면?</td><td>플레이 중 <span class="keycap">Q</span>를 누르고 확인 문구(“종료하시겠습니까? (Y/N)”)에서 <span class="keycap">Y</span> 또는 <span class="keycap">Enter</span>를 누르세요. 시작 화면에서는 <span class="keycap">Esc</span>로 닫을 수 있습니다.</td></tr>
      <tr><td>저장 키를 눌렀는데 반응이 없어요.</td><td>소문자 <span class="keycap">s</span>가 아니라 대문자 <span class="keycap">S</span>(Shift+S)를 눌러야 저장됩니다. 불러오기도 대문자 <span class="keycap">L</span>입니다.</td></tr>
      <tr><td>“이 도시는 이번 턴에 이미 행동했습니다”</td><td>한 도시는 턴마다 한 번의 명령만 내릴 수 있습니다. <span class="keycap">t</span>로 턴을 종료하면 다시 명령할 수 있습니다.</td></tr>
      <tr><td>지도가 텍스트로만 보여요.</td><td>픽셀 레이어를 지원하는 파이로 환경에서 실행하면 채색 지형·도로·초상화 카드가 함께 표시됩니다.</td></tr>
    </table>

    <div class="box" style="margin-top:8mm; text-align:center;">
      <b>V ROTTK · 벡터 삼국지 공식 매뉴얼 v2.0 (v0.9.1 기준)</b><br>
      <span style="color:#6b5e46; font-size:8.2pt;">빌리크루 · 2026년 12월 개정 · 541명 무장 · 1:1 nearest 초상화 · 기질 6축 · 명장면 32종</span>
    </div>
    <div class="pg-foot"><span>V ROTTK · 벡터 삼국지 매뉴얼 v2.0</span><span>13</span></div>
  </div></div>
</section>

<!-- PAGE 14: v0.9 신규 시스템 -->
<section class="page">
  <div class="frame"><div class="frame-inner">
    <div class="pg-head"><span>제7장 · V0.9 신규 시스템</span><span>V ROTTK 공식 매뉴얼 v2.0</span></div>
    <h2>기질 6축 · 명장면 대화 연출 · 내정 위임 · 그랜드 스트래티지</h2>
    <p>v0.9 시리즈에서는 삼국지 인물들의 개성과 상호작용을 깊이 있게 체험할 수 있도록 기질 6축, 32개 명장면 대화 연출, 삼국지3식 내정 위임, 패러독스 스타일 도시 건물·정통성·관계망 시스템을 추가했습니다.</p>
    <table>
      <tr><th style="width:24%;">시스템 / 단축키</th><th>주요 효과 및 설명</th></tr>
      <tr><td>기질 6축 (M7)</td><td>야심·무용·책략·인덕·낭만·신중(1~12). 유명 장수는 원작 기준값(±1), 일반 장수는 시드 결정론적 조합(±2). 전투 선제 공격, 충성 변동, 이탈 저항, 내정 위임 효율에 반영됩니다.</td></tr>
      <tr><td>명장면 대화 (<span class="keycap">e</span>)</td><td>도원결의·삼고초려·적벽·공성의 계 등 32개 소설 명장면과 20명 이상의 유명 무장 고유 대사, 기질 독백, 계절·전황 반응 대사를 대형 이중 금색 프레임 연출로 감상할 수 있습니다.</td></tr>
      <tr><td>내정 위임 (<span class="keycap">p</span>)</td><td>농업·상업·병영·치안·인재수색 업무를 주둔 장수에게 위임합니다. 담당 장수의 능력과 기질에 따라 대사가 출력되거나 조용히 수행합니다.</td></tr>
      <tr><td>도시 건물 (<span class="keycap">b</span>)</td><td>매 턴 축적되는 개발 포인트(개발P)로 시장(+금), 병원(+사기), 병영(+징병), 제례각(+정통성·사기)을 건설합니다.</td></tr>
      <tr><td>정통성 · 관계망</td><td>낙양(천자) 보유 시 정통성이 상승하며, 의형제·우호·라이벌·숙적 관계가 포로 설득과 충성도에 영향을 줍니다.</td></tr>
    </table>
    <div style="display:flex; gap:4mm; margin-top:5mm;">
      <div style="flex:1; text-align:center;">
        <img src="{DLG_SCENE_IMG}" style="width:100%; border:1.5px solid #2b251e;">
        <div style="font-size:7.6pt; color:#6b5e46; margin-top:1.5mm;">명장면 대화 화면 (dialogue_scene.png)</div>
      </div>
      <div style="flex:1; text-align:center;">
        <img src="{DLG_CHOICE_IMG}" style="width:100%; border:1.5px solid #2b251e;">
        <div style="font-size:7.6pt; color:#6b5e46; margin-top:1.5mm;">명장면 선택지 화면 (dialogue_choice.png)</div>
      </div>
    </div>
    <div class="pg-foot"><span>V ROTTK · 벡터 삼국지 매뉴얼 v2.0</span><span>14</span></div>
  </div></div>
</section>

</body>
</html>
"""

def main():
    os.makedirs(MANUAL_DIR, exist_ok=True)
    html = build_html()
    with open(HTML_PATH, "w", encoding="utf-8") as f:
        f.write(html)
    print(f"Wrote {HTML_PATH} ({len(html)} bytes)")

    cmd = [
        "google-chrome",
        "--headless",
        "--disable-gpu",
        "--no-sandbox",
        "--no-pdf-header-footer",
        f"--print-to-pdf={PDF_PATH}",
        f"file://{HTML_PATH}",
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        print("CHROME ERR:", res.stderr, file=sys.stderr)
        sys.exit(1)
    print(f"Built {PDF_PATH} ({os.path.getsize(PDF_PATH)} bytes)")

if __name__ == "__main__":
    main()
