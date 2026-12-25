#!/usr/bin/env python3
"""배치2 프롬프트 생성: officers 앵커+ext 파싱 → 청크별 프롬프트 파일 출력.
usage: batch2_prompt.py <start> <count> <outprefix>   → outprefix<idx>.txt (id는 outprefix<idx>.id 에 저장)"""
import re, sys, os

ROOT = os.path.join(os.path.dirname(__file__), "..", "data")

def load(fn):
    src = open(os.path.join(ROOT, fn), encoding="utf-8").read()
    return re.findall(r'\{[^{}]*?id="([a-z_0-9]+)"[^{}]*?\}', src)

def parse(fn):
    out = []
    src = open(os.path.join(ROOT, fn), encoding="utf-8").read()
    for m in re.finditer(r'\{\s*id="([a-z_0-9]+)",\s*name="([^"]+)"([^{}]*(?:\{[^{}]*\}[^{}]*)*)\}', src):
        i, n, rest = m.group(1), m.group(2), m.group(3)
        g = lambda k: (re.search(k + r"=(\d+)", rest) or [None, None])[1]
        out.append(dict(id=i, name=n, born=int(g("born") or 165),
                        camp=(re.search(r'camp="(\w+)"', rest) or [None, "qun"])[1],
                        war=int(g("war") or 60), int_=int(g("int") or 60), pol=int(g("pol") or 60),
                        ldr=int(g("ldr") or 60)))
    return out

STYLE = ("Hand-drawn 1990s KOEI Romance of the Three Kingdoms 3 style character portrait, "
         "thick confident black ink outlines, flat cel shading with only 2 tones per material, "
         "no gradients, no painterly blending, simple soft pastel solid background. "
         "Historical Chinese Three Kingdoms armor or robes. No text, no letters, no watermark.")

# 각도/시각/구도/표정 분산 풀 — id 해시로 결정적 배정 (Sangmin 지시 2026-12-25: 전원이 같은 각도·표정 금지)
import hashlib
ANGLES = [
    "straight-on frontal view, looking directly at the viewer",
    "strong three-quarter view from the subject's left",
    "three-quarter view from the subject's right, gaze off-frame",
    "full left profile silhouette angle, nose and brow ridge in profile",
    "full right profile angle from slightly behind",
    "over-the-shoulder rear three-quarter view, head turned back toward viewer",
    "low camera angle looking up at the subject, heroic and towering",
    "slightly high camera angle looking down, subject lifting eyes up",
    "close frontal crop with chin slightly raised, defiant",
    "head turned 45 degrees away, eyes lowered in thought",
]
CROPS = [
    "chest-up bust, one shoulder angled toward camera",
    "chest-up bust with one hand resting on a sword hilt at chest level",
    "chest-up bust holding a folded fan or bamboo scroll at chest level",
    "chest-up bust showing shoulder armor or sleeve edge",
]
SCALE = ("FRAMING CONSISTENCY (strict): chest-up bust at a fixed camera distance in every portrait. "
         "MEASURE YOUR OUTPUT: the head from crown of hair/helmet to chin must occupy 40-50 percent of the image height "
         "(about half the canvas), head centered horizontally, eyes about 40 percent down from the top edge. "
         "This exact head scale applies at EVERY camera angle, including full profile and over-the-shoulder views. "
         "Never a wide body shot, never a face close-up, never a small distant figure. ")
EXPRS = [
    "cold confident smirk",
    "sharp furious glare",
    "serene downcast meditative eyes",
    "world-weary tired half-smile",
    "scheming sly narrow-eyed smile",
    "stoic blank noble expression",
    "warm quiet confidence",
    "fierce snarling battle scowl",
]
LIGHTS = [
    "pale dawn-ochre pastel background",
    "cool pale blue-grey pastel background",
    "soft celadon green pastel background",
    "warm amber pastel background",
    "dusty rose pastel background",
    "ash grey pastel background with a single warm rim light",
]

def pose(oid):
    h = hashlib.md5(oid.encode()).digest()
    return (f"{SCALE}Composition: {ANGLES[h[0] % len(ANGLES)]}; {CROPS[h[1] % len(CROPS)]}; "
            f"expression: {EXPRS[h[2] % len(EXPRS)]}; {LIGHTS[h[3] % len(LIGHTS)]}. "
            "Pose and camera angle must follow the composition exactly while keeping the strict head scale. ")

CAMP = {
    "wei": ("deep navy blue and steel grey armor/robes with bronze trim", "Cao Wei court"),
    "shu": ("jade green and warm ochre robes/armor with leather straps", "Shu Han court"),
    "wu": ("crimson red and sun-orange armor/robes with wave motifs", "Eastern Wu court"),
    "qun": ("dusty purple-grey or earth-toned independent warlord attire", "late Han warlord camp"),
    "other": ("plain undyed linen and dark iron", "late Han era"),
    "jin": ("deep crimson-gold Jin imperial style", "Sima Jin court"),
}

FEMALE_IDS = {"mifuren", "muhuanghou", "zhurong", "wufuren", "xusheng", "zhenxi"}

def describe(o):
    age = 200 - o["born"] if o["born"] < 200 else 25
    age = max(17, min(60, age + 15))
    hue, court = CAMP.get(o["camp"], CAMP["other"])
    if o["id"] in FEMALE_IDS or ("부인" in o["name"]) or ("황후" in o["name"]) or o["name"].endswith("씨"):
        role = f"beautiful refined noblewoman of the {court}, long black hair in an elaborate high bun with a jade hairpin, flowing layered silk hanfu with wide sleeves"
    elif o["war"] >= 82 and o["war"] > o["int_"]:
        role = f"battle-hardened armored general, scaled lamellar armor with shoulder guards, a helmet or head-wrap, weathered stern face"
        if o["war"] >= 95:
            role += ", radiating intimidating martial prowess"
    elif o["int_"] >= 80:
        role = f"refined scholar-official or strategist in layered scholar robes with a crossed collar, holding a folded fan or bamboo scroll, calm calculating eyes"
    elif o["pol"] >= 78:
        role = f"dignified senior court minister in formal dark hanfu robe with a tall cap, thick composed brows"
    else:
        role = f"mid-ranking officer in light armor over a plain robe with a leather belt and simple headband"
    agew = "a young man of about twenty" if age < 25 else ("a mature man in his forties" if age > 38 else "a man in his early thirties")
    if o["id"] in FEMALE_IDS:
        agew = "a young woman of about twenty" if age < 25 else "a composed woman in her thirties"
        return f"{agew}, {role}, in {hue}"
    return f"{role}, in {hue}"

def main():
    start, count, prefix = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
    outdir = os.environ.get("PORTRAIT_OUT", os.path.dirname(prefix) or "/tmp/agy_batch2")
    done = set("caocao liubei sunquan guanyu simayi diaochan zhangfei zhaoyun machao lubu zhouyu luxun zhugeliang xunyu guojia pangtong jiaxu lusu sunce caopi dongzhuo ganning taishici yanliang wenchou zhangliao xiahoudun weiyan daqiao xiaoqiao sunshangxiang huangyueying".split())
    people = parse("officers.lua")  # 앵커 우선, 청크-2는 앵커만
    todo = [o for o in people if o["id"] not in done]
    chunk = todo[start:start + count]
    os.makedirs(os.path.dirname(prefix) or ".", exist_ok=True)
    for i, o in enumerate(chunk):
        idx = start + i
        body = f"Generate one portrait image and save the PNG file to {outdir}/{o['id']}.png (create the directory if needed). Style: {STYLE} {pose(o['id'])}Subject: {o['name']} ({o['id']}), a Three Kingdoms officer, {describe(o)}. Full color."
        with open(f"{prefix}{idx:03d}.txt", "w") as f:
            f.write(body)
        with open(f"{prefix}{idx:03d}.id", "w") as f:
            f.write(o["id"])
    print(f"wrote {len(chunk)} prompts {prefix}{start:03d}..{start+len(chunk)-1:03d}")

if __name__ == "__main__":
    main()
