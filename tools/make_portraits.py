#!/usr/bin/env python3
"""Generate 60 woodblock-style portrait cards (336x448 PNG) for ROTTK-2."""
import os
import re
import hashlib
from PIL import Image, ImageDraw, ImageFont

ROOT = "/home/bc/.openclaw/workspace/rottk2"
OFFICERS_LUA = os.path.join(ROOT, "data", "officers.lua")
OFFICERS_EXT_LUA = os.path.join(ROOT, "data", "officers_ext.lua")
OUT_DIR = os.path.join(ROOT, "data", "portraits")
TARGET_CARDS = 150

# Faction color mapping matching init.lua faction_color
FACTION_COLOR = {
    "han": (190, 190, 190),
    "dong": (150, 80, 160),
    "gongsun": (90, 160, 220),
    "yuan": (80, 200, 200),
    "tao": (120, 200, 120),
    "cao": (90, 120, 240),
    "yuanshu": (60, 220, 160),
    "sun": (240, 110, 110),
    "liubiao": (110, 240, 240),
    "liuyan": (240, 160, 80),
    "shixie": (200, 130, 200),
}

# Camp -> default faction color key
CAMP_COLOR = {
    "wei": FACTION_COLOR["cao"],
    "shu": FACTION_COLOR["tao"],
    "wu": FACTION_COLOR["sun"],
    "he": FACTION_COLOR["han"],
    "qun": FACTION_COLOR["dong"],
}

# Explicit faction representatives so every playable faction has its ruler card
RULER_FACTION = {
    "hejin": "han",
    "dongzhuo": "dong",
    "gongsunzan": "gongsun",
    "yuanshao": "yuan",
    "taoqian": "tao",
    "caocao": "cao",
    "yuanshu": "yuanshu",
    "sunjian": "sun",
    "liubiao": "liubiao",
    "liuyan": "liuyan",
    "shixie": "shixie",
}

def find_korean_font(path_candidates, size):
    for p in path_candidates:
        if not os.path.exists(p):
            continue
        for idx in range(6):
            try:
                f = ImageFont.truetype(p, size=size, index=idx)
                name = " ".join(x for x in f.getname() if x)
                if "KR" in name or "Korean" in name:
                    return f, p, idx
            except Exception:
                break
        try:
            f = ImageFont.truetype(p, size=size, index=0)
            return f, p, 0
        except Exception:
            pass
    return None, None, None

def parse_officers(path):
    txt = open(path, encoding="utf-8").read()
    pat = re.compile(
        r'\{\s*id="([^"]+)",\s*name="([^"]+)",\s*zi="([^"]*)",\s*born=(\d+),\s*died=(\d+),\s*'
        r'camp="([^"]+)",\s*ldr=(\d+),\s*war=(\d+),\s*int=(\d+),\s*pol=(\d+),\s*chr=(\d+)',
        re.S,
    )
    out = []
    for m in pat.finditer(txt):
        oid, name, zi, born, died, camp, ldr, war, intel, pol, chr_ = m.groups()
        o = {
            "id": oid,
            "name": name,
            "zi": zi,
            "born": int(born),
            "died": int(died),
            "camp": camp,
            "ldr": int(ldr),
            "war": int(war),
            "int": int(intel),
            "pol": int(pol),
            "chr": int(chr_),
        }
        o["total"] = o["ldr"] + o["war"] + o["int"] + o["pol"] + o["chr"]
        out.append(o)
    return out

def draw_card(o, fonts, out_path):
    W, H = 336, 448
    bg = (232, 220, 192)       # #e8dcc0 beige woodblock
    ink = (34, 30, 26)
    ink_soft = (72, 64, 54)
    paper_dark = (212, 196, 162)

    if o["id"] in RULER_FACTION:
        fc = FACTION_COLOR[RULER_FACTION[o["id"]]]
    else:
        fc = CAMP_COLOR.get(o["camp"], (120, 120, 120))
    fc_dark = tuple(max(0, int(v * 0.62)) for v in fc)

    im = Image.new("RGB", (W, H), bg)
    dr = ImageDraw.Draw(im)

    # Subtle woodblock horizontal grain lines
    for y in range(0, H, 6):
        c = (226, 214, 185) if (y // 6) % 2 == 0 else (235, 223, 195)
        dr.line([(0, y), (W, y)], fill=c, width=1)

    # Double border
    dr.rectangle([8, 8, W - 9, H - 9], outline=ink, width=4)
    dr.rectangle([16, 16, W - 17, H - 17], outline=ink_soft, width=2)

    # Upper portrait frame (60% height)
    px1, py1, px2, py2 = 26, 26, W - 26, 272
    dr.rectangle([px1, py1, px2, py2], fill=paper_dark, outline=ink, width=2)

    # Faction color top band & corner seal
    dr.rectangle([px1 + 2, py1 + 2, px2 - 2, py1 + 32], fill=fc_dark)
    dr.rectangle([px1 + 2, py1 + 32, px2 - 2, py1 + 38], fill=fc)

    # Subtle sun/halo ring behind silhouette
    cx = (px1 + px2) // 2
    h = int(hashlib.md5(o["id"].encode("utf-8")).hexdigest()[:4], 16)
    ring_r = 78 + (h % 10)
    dr.ellipse([cx - ring_r, 148 - ring_r, cx + ring_r, 148 + ring_r], outline=fc_dark, width=3)

    # Head & shoulders silhouette (dark gray woodblock cut)
    sil = (46, 42, 40)
    sil_hi = (74, 68, 62)

    # Shoulders
    sh_w = 104 if o["war"] >= o["int"] else 92
    dr.ellipse([cx - sh_w, 196, cx + sh_w, 340], fill=sil)
    # Robe/armor diagonal lapel
    dr.polygon([(cx - 32, 200), (cx, 250), (cx + 32, 200), (cx + 46, 272), (cx - 46, 272)], fill=fc_dark)
    dr.line([(cx - 28, 204), (cx, 248), (cx + 28, 204)], fill=fc, width=4)

    # Neck
    dr.rectangle([cx - 18, 174, cx + 18, 208], fill=sil)
    # Head
    dr.ellipse([cx - 38, 100, cx + 38, 184], fill=sil)
    dr.ellipse([cx - 34, 106, cx + 34, 178], outline=sil_hi, width=2)

    # Headgear variation by archetype (ruler / warrior / strategist)
    if o["id"] in RULER_FACTION:
        # Crown / formal guan
        dr.polygon([(cx - 42, 114), (cx - 28, 76), (cx + 28, 76), (cx + 42, 114)], fill=ink)
        dr.rectangle([cx - 48, 76, cx + 48, 84], fill=fc)
    elif o["war"] >= o["int"]:
        # Helmet plume
        dr.pieslice([cx - 40, 82, cx + 40, 140], 180, 360, fill=ink)
        dr.polygon([(cx - 8, 86), (cx, 54), (cx + 8, 86)], fill=fc)
    else:
        # Scholar cap
        dr.rectangle([cx - 32, 82, cx + 32, 112], fill=ink)
        dr.rectangle([cx - 48, 92, cx + 48, 98], fill=ink_soft)

    # Re-clip bottom edge of portrait frame cleanly
    dr.rectangle([px1, py2, px2, H - 18], fill=bg)
    dr.rectangle([px1, py1, px2, py2], outline=ink, width=2)

    # Faction color divider strip above text
    dr.rectangle([px1, py2 + 8, px2, py2 + 18], fill=fc)
    dr.rectangle([px1, py2 + 18, px2, py2 + 21], fill=ink)

    f_name, f_zi, f_stat = fonts
    if f_name is not None:
        # Large Korean name
        name_txt = o["name"]
        nb = dr.textbbox((0, 0), name_txt, font=f_name)
        nw = nb[2] - nb[0]
        dr.text((cx - nw // 2, py2 + 28), name_txt, font=f_name, fill=ink)

        # Zi (字)
        zi_txt = f"자  {o['zi']}" if o["zi"] else o["camp"].upper()
        zb = dr.textbbox((0, 0), zi_txt, font=f_zi)
        zw = zb[2] - zb[0]
        dr.text((cx - zw // 2, py2 + 82), zi_txt, font=f_zi, fill=ink_soft)

        # Stat line
        s_txt = f"통{o['ldr']}  무{o['war']}  지{o['int']}  정{o['pol']}  매{o['chr']}"
        sb = dr.textbbox((0, 0), s_txt, font=f_stat)
        sw = sb[2] - sb[0]
        dr.text((cx - sw // 2, py2 + 116), s_txt, font=f_stat, fill=ink)
    else:
        # Shape-only fallback bars
        stats = [o["ldr"], o["war"], o["int"], o["pol"], o["chr"]]
        for idx, val in enumerate(stats):
            by = py2 + 34 + idx * 20
            bw = int((px2 - px1 - 40) * (val / 100.0))
            dr.rectangle([px1 + 20, by, px2 - 20, by + 12], outline=ink_soft, width=1)
            dr.rectangle([px1 + 20, by, px1 + 20 + bw, by + 12], fill=fc_dark)

    # Bottom decorative stripe
    dr.rectangle([px1, H - 34, px2, H - 28], fill=fc_dark)
    im.save(out_path, "PNG")

def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    officers = parse_officers(OFFICERS_LUA)
    if os.path.exists(OFFICERS_EXT_LUA):
        officers.extend(parse_officers(OFFICERS_EXT_LUA))
    print(f"Parsed {len(officers)} total officers")

    # Keep all existing 60 cards + all 11 faction rulers, then fill top officers up to TARGET_CARDS (150)
    selected = []
    seen = set()
    by_id = {o["id"]: o for o in officers}
    for fname in sorted(os.listdir(OUT_DIR)):
        if fname.endswith(".png"):
            oid = fname[:-4]
            if oid in by_id and oid not in seen:
                selected.append(by_id[oid])
                seen.add(oid)
    for rid in RULER_FACTION:
        if rid in by_id and rid not in seen:
            selected.append(by_id[rid])
            seen.add(rid)
    for o in sorted(officers, key=lambda x: (-x["total"], x["id"])):
        if len(selected) >= TARGET_CARDS:
            break
        if o["id"] not in seen:
            selected.append(o)
            seen.add(o["id"])

    candidates = [
        "/usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc",
        "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc",
    ]
    f_name, fp, fidx = find_korean_font(candidates, 42)
    f_zi, _, _ = find_korean_font(candidates, 22)
    f_stat, _, _ = find_korean_font(candidates, 17)
    font_mode = "kr" if f_name is not None else "shapes"
    print(f"FONT={font_mode} path={fp} index={fidx}")

    generated = 0
    for o in selected:
        out_path = os.path.join(OUT_DIR, f"{o['id']}.png")
        if not os.path.exists(out_path):
            draw_card(o, (f_name, f_zi, f_stat), out_path)
            generated += 1

    print(f"PORTRAITS={len(selected)} (new={generated}) saved to {OUT_DIR}")

if __name__ == "__main__":
    main()
