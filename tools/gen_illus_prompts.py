#!/usr/bin/env python3
"""장면 이벤트 삽화 프롬프트 생성기.

SCENES(data/dialogues.lua + dialogues_ext*.lua)와 events.lua 본문을 읽어
장면당 Nano Banana 프롬프트 파일 하나씩 /tmp/illus/prompts/<id>.txt로 쓴다.
실행 순서를 초상화 리트라이 완료 후로 미루므로 MC8 신규 장면도 자동 반영된다.
출력: /tmp/illus/queue_0X (id 목록 분할 파일), 통계 stdout.
"""
import glob
import os
import re

os.makedirs("/tmp/illus/prompts", exist_ok=True)

SCENE_RE = re.compile(
    r'id = "([a-z0-9_]+)", title = "([^"]+)"(?:.*?who = \{([^}]*)\})?', re.S)


def ko_names(blob):
    return re.findall(r'name="([^"]+)"', blob)


def scene_prompts():
    items = []
    for f in ["data/dialogues.lua"] + sorted(glob.glob("data/dialogues_ext*.lua")):
        src = open(f, encoding="utf-8").read()
        for m in SCENE_RE.finditer(src):
            sid, title = m.group(1), m.group(2)
            ids = re.findall(r'"([a-z0-9_]+)"', m.group(3) or "")
            items.append((sid, title, ids, "scene"))
    ev = open("data/events.lua", encoding="utf-8").read()
    for m in re.finditer(r'id = "([a-z0-9_]+)",(?:.*?text = "([^"]+)")?', ev, re.S):
        if m.group(2) and not any(i[0] == m.group(1) for i in items):
            items.append((m.group(1), m.group(2)[:40], [], "event"))
    return items

STYLE = (
    "Style: 1990s KOEI Romance of the Three Kingdoms event CG illustration, "
    "hand-painted classical East-Asian ink-and-color painting rendered as dense "
    "high-detail pixel art, thick confident ink outlines on figures, rich layered "
    "composition with dramatic lighting, weather and atmosphere, ancient Chinese "
    "architecture, banners, armor and robes historically detailed. Wide 4:3 "
    "landscape composition, multiple figures, cinematic storytelling. NO text, "
    "no letters, no watermark, no signature."
)

items = scene_prompts()
seen = set()
ids = []
for sid, title, who_ids, kind in items:
    if sid in seen:
        continue
    seen.add(sid)
    subject = title if kind == "scene" else title
    p = (
        f"Generate one wide 4:3 event illustration image and save the PNG file to "
        f"/tmp/illus/{sid}.png (create the directory if needed). {STYLE} "
        f"Scene from Romance of the Three Kingdoms: 「{subject}」"
        + (f" featuring {', '.join(who_ids)}." if who_ids else ".")
        + " Epic, emotionally charged, museum-quality historical illustration."
    )
    open(f"/tmp/illus/prompts/{sid}.txt", "w", encoding="utf-8").write(p)
    ids.append(sid)

ids.sort()
n = 3
parts = [[] for _ in range(n)]
for i, sid in enumerate(ids):
    parts[i % n].append(sid)
for i, part in enumerate(parts):
    open(f"/tmp/illus/queue_0{i}", "w").write("\n".join(part) + "\n")
print(f"prompts={len(ids)} parts={[len(p) for p in parts]}")
