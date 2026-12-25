#!/usr/bin/env python3
"""대화·지문 라인 실측 카운터 (1만 라인 목표 게이지).

카운트 대상(순수 내러티브만, UI 라벨 제외):
  dialogues.lua(+ext1..4): SCENES lines[].text, SCENES choices[].text,
    CHAR_LINES[oid][ctx] 문자열들, TRAIT_MONOLOGUES/SEASON/WAR/CAPTIVE 등 텍스트 목록
  events.lua: text = "...", choices 안 text
  engine.lua: 12자 이상 한국어 문장 (상황 내러티브)
Usage: luajit-free, python3 tools/count_dialogue.py [--json]
"""
import json
import re
import sys
import glob

KO = re.compile(r"[가-힣]")
STR = re.compile(r'"((?:[^"\\]|\\.)*)"')


def strs(src: str):
    return [s for s in STR.findall(src) if KO.search(s)]


def count():
    d = open("data/dialogues.lua", encoding="utf-8").read()
    # strip engine-helper tail after M.pick etc: count all hangul strings in
    # dialogues files as narrative (these files contain no UI labels)
    dia = len(strs(d))
    ext = {}
    for f in sorted(glob.glob("data/dialogues_ext*.lua")):
        ext[f] = len(strs(open(f, encoding="utf-8").read()))
    ev_src = open("data/events.lua", encoding="utf-8").read()
    ev = len(strs(ev_src))
    eng = [s for s in strs(open("engine.lua", encoding="utf-8").read()) if len(s) >= 12]
    total = dia + sum(ext.values()) + ev + len(eng)
    return {
        "dialogues.lua": dia,
        "ext": ext,
        "events.lua": ev,
        "engineNarrative": len(eng),
        "TOTAL": total,
    }


if __name__ == "__main__":
    r = count()
    if "--json" in sys.argv:
        print(json.dumps(r, ensure_ascii=False))
    else:
        for k, v in r.items():
            if k == "ext":
                for f, n in v.items():
                    print(f"{f}: {n}")
            else:
                print(f"{k}: {v}")
