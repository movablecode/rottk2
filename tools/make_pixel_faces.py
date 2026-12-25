#!/usr/bin/env python3
"""KOEI Romance of the Three Kingdoms I–style 16-color 48x72 pixel portrait generator.

Outputs:
  - data/portraits_src/<id>.png : raw 48x72 indexed 16-color PNG (exact integers, no AA)
  - data/portraits/<id>.png     : 144x216 (3x NEAREST) crisp baked PNG (exact 16 colors)
  - media/rottk2_faces_sheet.png: 72-face contact sheet (36 famous/top + 36 procedural)

Strict rules:
  - Exactly 16 fixed palette colors (PALETTE_16 below).
  - Integer pixel coordinates only; zero anti-aliasing, zero gradients, zero noise.
  - Hand-crafted modular parts: 12 hats, 12 beards, 8 eyes, 6 brows, 4 noses, 5 mouths,
    6 face shapes, 4 background patterns.
  - Top 150 officers have 0 fingerprint collisions (asserted).
  - Female officers never receive beards; they use graceful face shapes & hairpin/ornament.
"""

import hashlib
import os
import re
from pathlib import Path
from PIL import Image

ROOT = Path("/home/bc/.openclaw/workspace/rottk2")
OFFICERS_LUA = ROOT / "data" / "officers.lua"
OFFICERS_EXT_LUA = ROOT / "data" / "officers_ext.lua"
OUT_BAKED = ROOT / "data" / "portraits"
OUT_LG = ROOT / "data" / "portraits_lg"
OUT_SRC = ROOT / "data" / "portraits_src"
SHEET_PATH = ROOT / "media" / "rottk2_faces_sheet.png"

W, H = 48, 72
SCALE = 3    # 144x216 baked NEAREST (city card)
SCALE_LG = 6 # 288x432 baked NEAREST (inspect modal)

# Fixed 16-color KOEI SAN1-inspired retro palette (RGB tuples, indices 0..15)
PALETTE_16 = [
    (11, 9, 7),       # 0  ink black (outlines, pupils, deep hair)
    (22, 52, 34),     # 1  forest green dark (shu bg / jade robe shadow)
    (44, 96, 56),     # 2  forest green light (shu bg stripe / jade trim)
    (82, 24, 24),     # 3  crimson dark (wu bg / red robe shadow)
    (152, 44, 36),    # 4  vermilion red (wu trim / lips / crest)
    (28, 44, 84),     # 5  navy dark (wei bg / scholar robe shadow)
    (58, 92, 158),    # 6  imperial blue (wei trim / steel tint)
    (96, 70, 36),     # 7  bronze ochre dark (qun bg / dark hair)
    (160, 114, 50),   # 8  bronze gold mid (ornament / brown hair)
    (234, 192, 74),   # 9  gold bright (crown / trim highlight)
    (142, 88, 48),    # 10 skin deep shadow
    (198, 140, 78),   # 11 skin mid tone
    (240, 200, 128),  # 12 skin warm golden highlight
    (60, 56, 54),     # 13 iron / dark hair / charcoal
    (132, 128, 122),  # 14 steel / silver / graying beard
    (228, 224, 208),  # 15 ivory / eye white / elder beard
]

# Known female officers (never bearded; graceful features + hairpin/ornament)
FEMALE_IDS = {
    "diaochan", "daqiao", "xiaoqiao", "sunshangxiang", "huangyueying",
    "zhen_ji", "wangyuanji", "zhangchunhua", "xinhun", "cai_wenji",
    "zhurong", "zou_shi", "xiahoushi", "guanyinping", "caiyan", "sunluying",
    "bulianshi", "zhouchi", "wuguotai",
}

# Custom recipes for iconic T1 heroes (identifiable silhouettes)
# Keys: face, brow, eye, nose, mouth, beard, hat, bg, robe, skin_mode, eyepatch
CUSTOM_RECIPES = {
    "guanyu":      dict(face=3, brow=0, eye=0, nose=1, mouth=0, beard=7,  hat=8,  bg=0, robe=(1, 2),   hair=(0, 13), skin="reddish"),
    "zhangfei":    dict(face=2, brow=0, eye=6, nose=0, mouth=2, beard=6,  hat=11, bg=0, robe=(13, 4),  hair=(0, 13), skin="dark"),
    "zhugeliang":  dict(face=3, brow=2, eye=2, nose=2, mouth=3, beard=4,  hat=3,  bg=0, robe=(15, 5),  hair=(0, 13), skin="fair"),
    "caocao":      dict(face=0, brow=4, eye=0, nose=1, mouth=1, beard=5,  hat=9,  bg=1, robe=(5, 6),   hair=(0, 13), skin="normal"),
    "liubei":      dict(face=1, brow=2, eye=2, nose=2, mouth=3, beard=3,  hat=0,  bg=0, robe=(1, 9),   hair=(0, 13), skin="fair"),
    "sunquan":     dict(face=0, brow=1, eye=4, nose=0, mouth=0, beard=5,  hat=0,  bg=2, robe=(3, 4),   hair=(7, 8),  skin="normal"),
    "sunjian":     dict(face=2, brow=0, eye=1, nose=0, mouth=0, beard=2,  hat=8,  bg=2, robe=(3, 9),   hair=(0, 13), skin="tanned"),
    "sunce":       dict(face=1, brow=0, eye=4, nose=2, mouth=1, beard=0,  hat=1,  bg=2, robe=(3, 4),   hair=(0, 13), skin="normal"),
    "lvbu":        dict(face=0, brow=0, eye=6, nose=1, mouth=0, beard=0,  hat=2,  bg=3, robe=(13, 4),  hair=(0, 13), skin="normal"),
    "lubu":        dict(face=0, brow=0, eye=6, nose=1, mouth=0, beard=0,  hat=2,  bg=3, robe=(13, 4),  hair=(0, 13), skin="normal"),
    "diaochan":    dict(face=5, brow=5, eye=7, nose=3, mouth=4, beard=0,  hat=10, bg=3, robe=(4, 15),  hair=(0, 13), skin="fair"),
    "zhaoyun":     dict(face=1, brow=3, eye=4, nose=2, mouth=0, beard=0,  hat=6,  bg=0, robe=(14, 15), hair=(0, 13), skin="fair"),
    "zhouyu":      dict(face=1, brow=3, eye=4, nose=2, mouth=3, beard=0,  hat=9,  bg=2, robe=(3, 9),   hair=(0, 13), skin="fair"),
    "machao":      dict(face=1, brow=0, eye=1, nose=2, mouth=0, beard=0,  hat=2,  bg=0, robe=(14, 6),  hair=(0, 13), skin="fair"),
    "huangzhong":  dict(face=4, brow=1, eye=5, nose=0, mouth=0, beard=9,  hat=6,  bg=0, robe=(13, 9),  hair=(14, 15), skin="tanned"),
    "xiahoudun":   dict(face=2, brow=0, eye=1, nose=0, mouth=0, beard=8,  hat=1,  bg=1, robe=(5, 6),   hair=(0, 13), skin="tanned", eyepatch=True),
    "simayi":      dict(face=3, brow=4, eye=3, nose=1, mouth=1, beard=4,  hat=3,  bg=1, robe=(5, 13),  hair=(13, 14), skin="fair"),
    "yuanshao":    dict(face=1, brow=3, eye=4, nose=1, mouth=0, beard=2,  hat=0,  bg=3, robe=(8, 9),   hair=(0, 13), skin="normal"),
    "dongzhuo":    dict(face=4, brow=0, eye=6, nose=0, mouth=2, beard=10, hat=5,  bg=3, robe=(7, 4),   hair=(13, 7),  skin="dark"),
    "zhangjiao":   dict(face=3, brow=4, eye=5, nose=1, mouth=2, beard=9,  hat=4,  bg=3, robe=(8, 9),   hair=(14, 15), skin="tanned"),
    "dianwei":     dict(face=2, brow=0, eye=6, nose=0, mouth=2, beard=10, hat=8,  bg=1, robe=(13, 0),  hair=(0, 13), skin="dark"),
    "xuchu":       dict(face=4, brow=0, eye=6, nose=0, mouth=2, beard=8,  hat=11, bg=1, robe=(13, 7),  hair=(0, 13), skin="dark"),
    "pangtong":    dict(face=4, brow=4, eye=3, nose=0, mouth=1, beard=11, hat=4,  bg=0, robe=(1, 8),   hair=(0, 13), skin="tanned"),
    "lvmeng":      dict(face=0, brow=1, eye=4, nose=2, mouth=0, beard=3,  hat=1,  bg=2, robe=(3, 14),  hair=(0, 13), skin="normal"),
    "guojia":      dict(face=3, brow=5, eye=2, nose=2, mouth=3, beard=0,  hat=3,  bg=1, robe=(5, 15),  hair=(0, 13), skin="fair"),
    "xunyu":       dict(face=3, brow=3, eye=2, nose=2, mouth=3, beard=1,  hat=9,  bg=1, robe=(5, 9),   hair=(0, 13), skin="fair"),
    "zhangliao":   dict(face=0, brow=0, eye=0, nose=1, mouth=0, beard=1,  hat=1,  bg=1, robe=(5, 14),  hair=(0, 13), skin="normal"),
    "taishici":    dict(face=0, brow=0, eye=1, nose=0, mouth=0, beard=5,  hat=6,  bg=2, robe=(3, 14),  hair=(0, 13), skin="tanned"),
    "ganning":     dict(face=2, brow=0, eye=6, nose=0, mouth=1, beard=10, hat=8,  bg=2, robe=(4, 9),   hair=(0, 13), skin="tanned"),
    # Distinct recipes for the 5 female officers (no duplicate faces)
    "guanyinping":  dict(face=5, brow=5, eye=7, nose=3, mouth=4, beard=0, hat=8,  bg=0, robe=(1, 2),   hair=(0, 13), skin="fair", accent=9),
    "zhurong":      dict(face=1, brow=3, eye=4, nose=2, mouth=1, beard=0, hat=2,  bg=3, robe=(4, 9),   hair=(0, 13), skin="tanned", accent=4),
    "xiahoushi":    dict(face=5, brow=2, eye=2, nose=3, mouth=3, beard=0, hat=10, bg=1, robe=(5, 6),   hair=(0, 13), skin="fair", accent=14),
    "xinhun":       dict(face=5, brow=4, eye=4, nose=2, mouth=0, beard=0, hat=7,  bg=2, robe=(5, 15),  hair=(0, 13), skin="fair", accent=6),
    "zhangchunhua": dict(face=3, brow=3, eye=3, nose=3, mouth=1, beard=0, hat=10, bg=0, robe=(13, 9),  hair=(0, 13), skin="fair", accent=9),
}


class Canvas:
    """Integer-only 16-color indexed pixel canvas (48x72)."""
    def __init__(self, w=W, h=H, fill=0):
        self.w = w
        self.h = h
        self.px = [fill] * (w * h)

    def set(self, x, y, c):
        x, y = int(x), int(y)
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[y * self.w + x] = c & 15

    def get(self, x, y):
        if 0 <= x < self.w and 0 <= y < self.h:
            return self.px[y * self.w + x]
        return 0

    def hline(self, x0, x1, y, c):
        if x0 > x1:
            x0, x1 = x1, x0
        for x in range(int(x0), int(x1) + 1):
            self.set(x, y, c)

    def vline(self, x, y0, y1, c):
        if y0 > y1:
            y0, y1 = y1, y0
        for y in range(int(y0), int(y1) + 1):
            self.set(x, y, c)

    def rect(self, x0, y0, x1, y1, c):
        for y in range(int(y0), int(y1) + 1):
            self.hline(x0, x1, y, c)

    def frame(self, x0, y0, x1, y1, c):
        self.hline(x0, x1, y0, c)
        self.hline(x0, x1, y1, c)
        self.vline(x0, y0, y1, c)
        self.vline(x1, y0, y1, c)

    def poly_ellipse(self, cx, cy, rx, ry, c):
        for y in range(int(cy - ry), int(cy + ry) + 1):
            dy = (y - cy) / max(ry, 0.5)
            if abs(dy) > 1.0:
                continue
            hw = int((rx * (1.0 - dy * dy) ** 0.5))
            self.hline(cx - hw, cx + hw, y, c)

    def to_image(self):
        im = Image.new("P", (self.w, self.h))
        flat = []
        for r, g, b in PALETTE_16:
            flat.extend([r, g, b])
        flat.extend([0] * (768 - len(flat)))
        im.putpalette(flat)
        im.putdata(self.px)
        return im


def skin_palette(mode):
    if mode == "fair":
        return (10, 12, 12)   # brighter face
    if mode == "tanned":
        return (10, 10, 11)   # weathered warrior
    if mode == "dark":
        return (0, 10, 11)    # fierce dark tan
    if mode == "reddish":
        return (3, 4, 11)     # Guan Yu: vivid crimson-bronze with warm highlight!
    return (10, 11, 12)       # classic KOEI golden ochre


# ---- Hand-crafted background patterns (4) ----
def draw_bg(cv, bg_idx, c_dark, c_light):
    if bg_idx == 0:  # KOEI1 iconic vertical pinstripe
        for y in range(H):
            for x in range(W):
                cv.set(x, y, c_light if (x % 3 == 0 and (x + y) % 2 == 0) else c_dark)
    elif bg_idx == 1:  # Cross-hatch tapestry
        for y in range(H):
            for x in range(W):
                cv.set(x, y, c_light if ((x + y) % 4 == 0 or (x - y) % 4 == 0) else c_dark)
    elif bg_idx == 2:  # Diagonal weave
        for y in range(H):
            for x in range(W):
                cv.set(x, y, c_light if ((x + y) % 3 == 0) else c_dark)
    else:  # Framed dark wall with vertical ribs
        cv.rect(0, 0, W - 1, H - 1, c_dark)
        for x in range(2, W - 2, 4):
            cv.vline(x, 2, H - 3, c_light)
        cv.frame(0, 0, W - 1, H - 1, 0)
        cv.frame(1, 1, W - 2, H - 2, 8)


# ---- Hand-crafted shoulders & robes ----
def draw_shoulders(cv, robe_main, robe_trim, skin_mid, is_female=False):
    # Shorter, sturdier neck matching KOEI SAN1 proportions
    cv.rect(19, 46, 29, 52, 0)
    cv.rect(20, 46, 28, 52, skin_mid)
    cv.vline(20, 46, 51, 10)
    cv.hline(20, 28, 46, 10)  # chin shadow
    # Broader shoulders filling bottom of frame
    sh_w = 19 if is_female else 24
    for y in range(50, H):
        spread = min(sh_w, 12 + (y - 50) * 1.8)
        x0 = max(0, int(24 - spread))
        x1 = min(W - 1, int(24 + spread))
        cv.set(x0, y, 0)
        cv.set(x1, y, 0)
        if x1 > x0 + 1:
            cv.hline(x0 + 1, x1 - 1, y, robe_main)
        if x0 + 2 <= x1 - 2 and y % 2 == 0:
            cv.set(x0 + 2, y, robe_trim)
        if x1 - 2 > x0 + 3:
            cv.set(x1 - 2, y, 0)
    # Crossed Han collar
    for d in range(0, 17):
        y = 50 + d
        if y >= H:
            break
        lx = 17 + d // 2
        rx = 31 - d // 2
        if lx <= rx:
            cv.set(lx, y, 0)
            cv.set(lx + 1, y, robe_trim)
            cv.set(lx + 2, y, robe_trim)
            cv.set(rx, y, 0)
            cv.set(rx - 1, y, robe_trim)
            if y < 58:
                cv.hline(lx + 2, rx - 2, y, skin_mid if d < 5 else 0)
    if not is_female:
        cv.hline(4, 14, 54, 0)
        cv.hline(5, 13, 55, robe_trim)
        cv.hline(34, 44, 54, 0)
        cv.hline(35, 43, 55, robe_trim)


# ---- 6 hand-crafted face shapes ----
def draw_face(cv, shape, sk_sh, sk_mid, sk_hi):
    # Returns face row/half-width profile for crisp outlines & 3-tone shading
    # Base spans y=18..48 centered at x=24
    for y in range(18, 49):
        t = (y - 18) / 30.0
        if shape == 0:  # square jaw (regal / general)
            hw = 11 if t < 0.72 else int(11 - (t - 0.72) * 20)
        elif shape == 1:  # oval noble
            hw = int(10.5 * (1.0 - (t - 0.42) ** 2 * 1.45))
        elif shape == 2:  # broad fierce
            hw = 12 if t < 0.68 else int(12 - (t - 0.68) * 18)
        elif shape == 3:  # long scholar
            hw = 10 if t < 0.62 else int(10 - (t - 0.62) * 18)
        elif shape == 4:  # round stern
            hw = int(12.2 * (1.0 - (t - 0.46) ** 2 * 1.55))
        else:  # slender graceful (female / refined)
            hw = 9 if t < 0.50 else int(9 - (t - 0.50) * 13)
        hw = max(3, hw)
        x0, x1 = 24 - hw, 24 + hw
        cv.set(x0, y, 0)
        cv.set(x1, y, 0)
        for x in range(x0 + 1, x1):
            # Left-lit KOEI1 shading: highlight center-left, mid right, shadow outer edge
            if x <= x0 + 2 or x >= x1 - 2 or y >= 46:
                c = sk_sh
            elif x <= 23 and 21 <= y <= 41:
                c = sk_hi
            elif x == 24 and 22 <= y <= 38:
                c = sk_hi
            elif x >= x1 - 4:
                c = sk_sh
            else:
                c = sk_mid
            cv.set(x, y, c)
    # Crisp chin outline
    cv.hline(21, 27, 48, 0)
    # Side hair locks framing ears
    for y in range(20, 38):
        cv.set(13 if shape in (2, 4) else 14, y, 0)
        cv.set(35 if shape in (2, 4) else 34, y, 0)
    # Ears
    for y in range(30, 36):
        ex_l = 12 if shape in (2, 4) else 13
        ex_r = 36 if shape in (2, 4) else 35
        cv.set(ex_l, y, 0)
        cv.set(ex_l + 1, y, sk_sh)
        cv.set(ex_r, y, 0)
        cv.set(ex_r - 1, y, sk_sh)


# ---- 6 hand-crafted brow styles ----
def draw_brows(cv, idx, hair_dark):
    y = 27
    if idx == 0:  # fierce angled down toward center
        for d in range(6):
            cv.set(16 + d, y - 2 + d // 2, hair_dark)
            cv.set(16 + d, y - 1 + d // 2, hair_dark)
            cv.set(32 - d, y - 2 + d // 2, hair_dark)
            cv.set(32 - d, y - 1 + d // 2, hair_dark)
    elif idx == 1:  # thick arched
        cv.hline(16, 21, y - 1, hair_dark); cv.hline(17, 20, y - 2, hair_dark)
        cv.hline(27, 32, y - 1, hair_dark); cv.hline(28, 31, y - 2, hair_dark)
    elif idx == 2:  # calm flat
        cv.hline(16, 21, y - 1, hair_dark)
        cv.hline(27, 32, y - 1, hair_dark)
    elif idx == 3:  # noble swept up outer
        for d in range(6):
            cv.set(16 + d, y - 2 + (5 - d) // 3, hair_dark)
            cv.set(32 - d, y - 2 + (5 - d) // 3, hair_dark)
    elif idx == 4:  # furrowed V (strategist)
        for d in range(5):
            cv.set(17 + d, y - 1 + d // 2, hair_dark)
            cv.set(31 - d, y - 1 + d // 2, hair_dark)
        cv.set(24, y - 1, 10)  # frown crease
    else:  # slender curved (graceful)
        cv.hline(17, 21, y - 1, hair_dark); cv.set(16, y, hair_dark)
        cv.hline(27, 31, y - 1, hair_dark); cv.set(32, y, hair_dark)


# ---- 8 hand-crafted eye styles (vivid 2-row sclera + pupil contrast) ----
def draw_eyes(cv, idx, eyepatch=False):
    y = 30
    if idx == 0:  # sharp slit with bright glint
        cv.hline(17, 21, y, 0); cv.hline(17, 21, y + 1, 15); cv.set(19, y + 1, 0); cv.set(20, y + 1, 0)
        cv.hline(27, 31, y, 0); cv.hline(27, 31, y + 1, 15); cv.set(28, y + 1, 0); cv.set(29, y + 1, 0)
    elif idx == 1:  # wide glare
        cv.rect(17, y, 21, y + 2, 15); cv.hline(17, 21, y, 0); cv.rect(19, y + 1, 20, y + 2, 0)
        cv.rect(27, y, 31, y + 2, 15); cv.hline(27, 31, y, 0); cv.rect(28, y + 1, 29, y + 2, 0)
    elif idx == 2:  # calm wise
        cv.hline(17, 21, y, 0); cv.hline(18, 21, y + 1, 15); cv.set(19, y + 1, 0)
        cv.hline(27, 31, y, 0); cv.hline(27, 30, y + 1, 15); cv.set(29, y + 1, 0)
    elif idx == 3:  # narrow schemer
        cv.hline(16, 21, y, 0); cv.set(18, y + 1, 15); cv.set(19, y + 1, 0); cv.set(20, y + 1, 15)
        cv.hline(27, 32, y, 0); cv.set(28, y + 1, 15); cv.set(29, y + 1, 0); cv.set(30, y + 1, 15)
    elif idx == 4:  # proud almond
        cv.hline(17, 21, y, 0); cv.set(18, y + 1, 15); cv.set(19, y + 1, 0); cv.set(20, y + 1, 0); cv.set(21, y + 1, 15)
        cv.hline(27, 31, y, 0); cv.set(27, y + 1, 15); cv.set(28, y + 1, 0); cv.set(29, y + 1, 0); cv.set(30, y + 1, 15)
    elif idx == 5:  # weary sage
        cv.hline(17, 21, y, 0); cv.set(18, y + 1, 15); cv.set(19, y + 1, 0); cv.hline(18, 20, y + 2, 10)
        cv.hline(27, 31, y, 0); cv.set(29, y + 1, 0); cv.set(30, y + 1, 15); cv.hline(28, 30, y + 2, 10)
    elif idx == 6:  # fierce tiger
        cv.rect(17, y, 21, y + 2, 15); cv.hline(17, 21, y, 0); cv.rect(19, y + 1, 20, y + 2, 0); cv.set(18, y + 1, 4)
        cv.rect(27, y, 31, y + 2, 15); cv.hline(27, 31, y, 0); cv.rect(28, y + 1, 29, y + 2, 0); cv.set(30, y + 1, 4)
    else:  # graceful phoenix (female)
        cv.hline(16, 21, y, 0); cv.set(17, y - 1, 0); cv.set(18, y + 1, 15); cv.set(19, y + 1, 0); cv.set(20, y + 1, 15)
        cv.hline(27, 32, y, 0); cv.set(31, y - 1, 0); cv.set(28, y + 1, 15); cv.set(29, y + 1, 0); cv.set(30, y + 1, 15)
    if eyepatch:
        cv.rect(16, y - 1, 22, y + 3, 0)
        for d in range(-4, 9):
            cv.set(15 + d, y - 3 + d // 3, 0)


# ---- 4 hand-crafted nose styles ----
def draw_nose(cv, idx, sk_sh, sk_hi):
    if idx == 0:  # broad strong
        cv.vline(24, 31, 36, sk_hi)
        cv.vline(25, 32, 37, sk_sh)
        cv.hline(22, 26, 37, sk_sh)
        cv.set(23, 37, 0); cv.set(25, 37, 0)
    elif idx == 1:  # aquiline hooked
        cv.vline(24, 30, 36, sk_hi)
        cv.vline(25, 31, 35, sk_sh)
        cv.hline(23, 25, 37, 0)
    elif idx == 2:  # straight tall
        cv.vline(24, 30, 36, sk_hi)
        cv.set(23, 37, 0); cv.set(25, 37, sk_sh)
    else:  # compact delicate
        cv.vline(24, 33, 36, sk_hi)
        cv.set(24, 37, sk_sh)
    # Iconic KOEI cheek fold lines
    cv.set(20, 37, sk_sh); cv.set(19, 39, sk_sh)
    cv.set(28, 37, sk_sh); cv.set(29, 39, sk_sh)


# ---- 5 hand-crafted mouth styles ----
def draw_mouth(cv, idx, is_female=False):
    lip = 4 if is_female else 0
    y = 41
    if idx == 0:  # stern line
        cv.hline(21, 27, y, lip)
        cv.hline(22, 26, y + 1, 10)
    elif idx == 1:  # sly smirk
        cv.hline(21, 26, y, lip)
        cv.set(27, y - 1, lip)
    elif idx == 2:  # open roar
        cv.rect(21, y, 27, y + 2, 0)
        cv.hline(22, 26, y, 15)
    elif idx == 3:  # calm slight smile
        cv.hline(22, 26, y, lip)
        cv.set(21, y - 1, 10); cv.set(27, y - 1, 10)
    else:  # delicate small
        cv.hline(22, 26, y, lip)
        cv.hline(23, 25, y + 1, 4 if is_female else 10)


# ---- 12 hand-crafted beard styles ----
def draw_beard(cv, idx, c_dark, c_mid):
    if idx == 0:  # clean shaven
        return
    elif idx == 1:  # thin mustache
        cv.hline(20, 23, 39, c_dark); cv.hline(25, 28, 39, c_dark)
    elif idx == 2:  # thick mustache
        cv.hline(19, 28, 39, c_dark)
        cv.set(18, 40, c_dark); cv.set(29, 40, c_dark)
        cv.hline(20, 23, 39, c_mid)
    elif idx == 3:  # short goatee
        cv.hline(20, 28, 39, c_dark)
        cv.rect(22, 43, 26, 47, c_dark)
        cv.vline(23, 44, 46, c_mid)
    elif idx == 4:  # pointed scholar goatee
        cv.hline(20, 28, 39, c_dark)
        for d in range(8):
            hw = max(0, 3 - d // 3)
            cv.hline(24 - hw, 24 + hw, 43 + d, c_dark if d % 2 == 0 else c_mid)
    elif idx == 5:  # van dyke (Cao Cao / Sun Quan style)
        cv.hline(19, 23, 39, c_dark); cv.hline(25, 29, 39, c_dark)
        cv.set(18, 40, c_dark); cv.set(29, 40, c_dark)
        cv.rect(21, 43, 27, 48, c_dark)
        cv.hline(22, 26, 45, c_mid)
        cv.hline(22, 26, 49, c_dark)
    elif idx == 6:  # wild bushy (Zhang Fei)
        for y in range(39, 55):
            hw = 10 - max(0, (y - 46) // 2)
            for x in range(24 - hw, 24 + hw + 1):
                if (y >= 43) or (x <= 20 or x >= 28) or y == 39:
                    if y > 49 and (x + y) % 3 == 0:
                        continue
                    cv.set(x, y, c_mid if (x + y) % 4 == 0 else c_dark)
    elif idx == 7:  # long triple flowing beard (Guan Yu!)
        cv.hline(18, 30, 39, c_dark)
        cv.hline(19, 29, 40, c_dark)
        for y in range(43, 62):
            hw = max(1, 5 - (y - 43) // 5)
            cv.hline(24 - hw, 24 + hw, y, c_dark)
            if y % 2 == 0:
                cv.set(24 - 1, y, c_mid)
                cv.set(24 + 1, y, c_mid)
    elif idx == 8:  # wide sideburns (kept cleanly outside cheeks)
        for y in range(36, 48):
            cv.rect(13, y, 14, y, c_dark)
            cv.rect(34, y, 35, y, c_dark)
        cv.hline(15, 33, 47, c_dark)
    elif idx == 9:  # elder white long beard
        cv.hline(19, 29, 39, 14)
        for y in range(42, 57):
            hw = max(2, 6 - (y - 42) // 4)
            for x in range(24 - hw, 24 + hw + 1):
                cv.set(x, y, 15 if (x + y) % 2 == 0 else 14)
    elif idx == 10:  # scruffy warlord beard
        for y in range(40, 49):
            for x in range(16, 33):
                if (x * 7 + y * 3) % 3 != 0 and (y >= 44 or x < 19 or x > 29):
                    cv.set(x, y, c_mid if (x + y) % 5 == 0 else c_dark)
    else:  # twin drooping wisps
        for d in range(8):
            cv.set(19 - d // 4, 39 + d, c_dark)
            cv.set(29 + d // 4, 39 + d, c_dark)
        cv.hline(22, 26, 44, c_dark)


# ---- 12 hand-crafted hats / helmets / crowns ----
def draw_hat(cv, idx, hair_dark, hair_mid, accent):
    # Always draw hairline across forehead first
    cv.hline(14, 34, 20, hair_dark)
    cv.hline(14, 34, 21, hair_dark)
    cv.hline(13, 35, 22, hair_dark)
    if idx == 0:  # emperor / lord crown (flat top + gold band)
        cv.rect(12, 11, 36, 20, 0)
        cv.rect(14, 13, 34, 18, 9)
        cv.rect(16, 15, 32, 17, 8)
        cv.hline(9, 39, 11, 9)
        cv.hline(10, 38, 10, 0)
        for x in range(11, 38, 5):
            cv.set(x, 12, 15)
    elif idx == 1:  # general helmet + center plume
        cv.poly_ellipse(24, 19, 13, 7, 0)
        cv.poly_ellipse(24, 19, 11, 5, 13)
        cv.hline(16, 32, 18, 14)
        cv.rect(22, 5, 26, 13, accent)
        cv.hline(23, 25, 4, 9)
        cv.hline(13, 35, 21, 9)
    elif idx == 2:  # warlord horned double-plume helm (Lu Bu / Ma Chao)
        cv.poly_ellipse(24, 19, 13, 7, 0)
        cv.poly_ellipse(24, 19, 11, 5, 14)
        cv.rect(21, 10, 27, 15, 9)
        for d in range(14):
            cv.set(max(2, 20 - d), max(2, 12 - d // 2), 4)
            cv.set(max(2, 20 - d), max(2, 13 - d // 2), 9)
            cv.set(min(45, 28 + d), max(2, 12 - d // 2), 4)
            cv.set(min(45, 28 + d), max(2, 13 - d // 2), 9)
    elif idx == 3:  # scholar samo (winged civil official cap)
        cv.rect(15, 9, 33, 20, 0)
        cv.rect(17, 11, 31, 18, 13)
        cv.hline(16, 32, 19, 14)
        cv.rect(3, 15, 14, 18, 0)
        cv.rect(34, 15, 45, 18, 0)
    elif idx == 4:  # taoist / strategist cloth band
        cv.rect(13, 13, 35, 21, 0)
        cv.rect(15, 15, 33, 19, 8)
        cv.hline(15, 33, 17, 9)
        cv.poly_ellipse(24, 11, 7, 4, 0)
        cv.poly_ellipse(24, 11, 5, 2, 13)
    elif idx == 5:  # nomad fur cap (Dong Zhuo / Xiliang)
        cv.rect(10, 10, 38, 22, 0)
        for y in range(11, 21):
            for x in range(11, 38):
                cv.set(x, y, 8 if (x + y) % 2 == 0 else 7)
        cv.hline(12, 36, 20, 14)
    elif idx == 6:  # iron bowl helm (Zhao Yun / Huang Zhong)
        cv.poly_ellipse(24, 19, 13, 8, 0)
        cv.poly_ellipse(24, 19, 11, 6, 14)
        cv.hline(15, 33, 17, 15)
        cv.hline(12, 36, 21, 0)
        cv.hline(13, 35, 20, 6)
    elif idx == 7:  # topknot with ribbon
        cv.poly_ellipse(24, 18, 12, 6, hair_dark)
        cv.poly_ellipse(24, 10, 6, 4, hair_dark)
        cv.hline(19, 29, 12, accent)
        cv.hline(14, 34, 19, hair_mid)
    elif idx == 8:  # green/red warrior headband (Guan Yu / Sun Jian)
        cv.poly_ellipse(24, 17, 12, 6, hair_dark)
        cv.rect(13, 18, 35, 22, accent)
        cv.hline(13, 35, 18, 0)
        cv.hline(13, 35, 22, 0)
        cv.hline(14, 34, 19, 9)
    elif idx == 9:  # high guan (Cao Cao / Zhou Yu)
        cv.poly_ellipse(24, 18, 12, 5, hair_dark)
        cv.rect(18, 6, 30, 17, 0)
        cv.rect(20, 8, 28, 15, accent)
        cv.hline(17, 31, 16, 9)
        cv.hline(16, 32, 11, 9)
    elif idx == 10:  # jade hairpin & ornate coiffure (female)
        cv.poly_ellipse(24, 17, 13, 8, hair_dark)
        cv.poly_ellipse(16, 13, 6, 5, hair_dark)
        cv.poly_ellipse(32, 13, 6, 5, hair_dark)
        cv.hline(10, 38, 12, 9)
        cv.rect(22, 11, 26, 14, 4)
        cv.set(10, 12, 15); cv.set(38, 12, 15)
    else:  # wild swept hair + bronze ring
        cv.poly_ellipse(24, 17, 13, 7, hair_dark)
        for d in range(8):
            cv.set(12 - d // 2, 18 + d, hair_dark)
            cv.set(36 + d // 2, 18 + d, hair_dark)
        cv.hline(14, 34, 20, 8)


def parse_officers(path):
    txt = path.read_text(encoding="utf-8")
    out = []
    for blk in re.findall(r'\{[^{}]*\bid="[^"]+"[^{}]*\}', txt, re.S):
        def get_s(key, default=""):
            m = re.search(rf'\b{key}="([^"]*)"', blk)
            return m.group(1) if m else default
        def get_i(key, default=0):
            m = re.search(rf'\b{key}=(\d+)', blk)
            return int(m.group(1)) if m else default
        oid = get_s("id")
        if not oid:
            continue
        o = dict(
            id=oid, name=get_s("name"), zi=get_s("zi"),
            born=get_i("born", 160), died=get_i("died", 220), camp=get_s("camp", "qun"),
            ldr=get_i("ldr", 50), war=get_i("war", 50), intel=get_i("int", 50),
            pol=get_i("pol", 50), chr=get_i("chr", 50),
        )
        o["total"] = o["ldr"] + o["war"] + o["intel"] + o["pol"] + o["chr"]
        out.append(o)
    return out


def camp_colors(camp):
    if camp == "shu":
        return (1, 2), (1, 9)
    if camp == "wei":
        return (5, 6), (5, 14)
    if camp == "wu":
        return (3, 4), (3, 9)
    return (7, 8), (13, 8)


def choose_recipe(o, salt=0):
    if o["id"] in CUSTOM_RECIPES:
        return dict(CUSTOM_RECIPES[o["id"]])
    h = hashlib.sha256(f"face:{o['id']}:{salt}".encode("utf-8")).digest()
    is_fem = o["id"] in FEMALE_IDS
    bg_pair, robe_pair = camp_colors(o["camp"])
    if is_fem:
        face = 5
        brow = 5
        eye = 7
        nose = 3
        mouth = 4
        beard = 0
        hat = 10
        skin = "fair"
        hair = (0, 13)
    else:
        face = h[0] % 5
        brow = h[1] % 6
        eye = h[2] % 7
        nose = h[3] % 4
        mouth = h[4] % 5
        age_189 = 189 - o["born"]
        if age_189 >= 48 and h[5] % 3 == 0:
            beard = 9
            hair = (14, 15)
        elif o["war"] >= 82 and o["intel"] < 65:
            beard = [0, 2, 6, 8, 10][h[5] % 5]
            hair = (0, 13)
        elif o["intel"] >= 80:
            beard = [0, 1, 3, 4, 5, 11][h[5] % 6]
            hair = (0, 13)
        else:
            beard = h[5] % 12
            hair = (0, 13) if h[6] % 4 != 0 else (7, 8)
        if o["war"] >= o["intel"] + 10:
            hat = [1, 2, 6, 8, 11][h[7] % 5]
        elif o["intel"] >= o["war"] + 10:
            hat = [3, 4, 7, 9][h[7] % 4]
        else:
            hat = h[7] % 10
        skin = ["normal", "fair", "tanned", "dark"][h[8] % 4]
    bg_idx = h[9] % 4
    accent_opts = [bg_pair[1], robe_pair[1], 4, 6, 9, 8]
    accent = accent_opts[h[10] % len(accent_opts)]
    return dict(
        face=face, brow=brow, eye=eye, nose=nose, mouth=mouth, beard=beard,
        hat=hat, bg=bg_idx, robe=robe_pair, hair=hair, skin=skin, accent=accent,
        eyepatch=False,
    )


def fingerprint(rec):
    return (
        rec["face"], rec["brow"], rec["eye"], rec["nose"], rec["mouth"],
        rec["beard"], rec["hat"], rec["bg"], rec["skin"], rec["robe"],
        rec.get("accent", 0), rec.get("eyepatch", False),
    )


def render_portrait(o, rec):
    cv = Canvas(W, H, 0)
    bg_pair, _ = camp_colors(o["camp"])
    draw_bg(cv, rec["bg"], bg_pair[0], bg_pair[1])
    sk_sh, sk_mid, sk_hi = skin_palette(rec["skin"])
    is_fem = o["id"] in FEMALE_IDS
    robe_main, robe_trim = rec["robe"]
    accent = rec.get("accent", robe_trim)
    draw_shoulders(cv, robe_main, robe_trim, sk_mid, is_female=is_fem)
    draw_face(cv, rec["face"], sk_sh, sk_mid, sk_hi)
    draw_brows(cv, rec["brow"], rec["hair"][0])
    draw_eyes(cv, rec["eye"], eyepatch=rec.get("eyepatch", False))
    draw_nose(cv, rec["nose"], sk_sh, sk_hi)
    draw_mouth(cv, rec["mouth"], is_female=is_fem)
    if not is_fem:
        draw_beard(cv, rec["beard"], rec["hair"][0], rec["hair"][1])
    draw_hat(cv, rec["hat"], rec["hair"][0], rec["hair"][1], accent)
    return cv.to_image()


def main():
    OUT_SRC.mkdir(parents=True, exist_ok=True)
    OUT_BAKED.mkdir(parents=True, exist_ok=True)
    OUT_LG.mkdir(parents=True, exist_ok=True)
    (ROOT / "media").mkdir(parents=True, exist_ok=True)

    officers = parse_officers(OFFICERS_LUA) + parse_officers(OFFICERS_EXT_LUA)
    officers_sorted = sorted(officers, key=lambda x: (-x["total"], x["id"]))
    print(f"Loaded {len(officers_sorted)} officers")

    top150_fps = set()
    all_recipes = {}
    for rank, o in enumerate(officers_sorted):
        salt = 0
        rec = choose_recipe(o, salt)
        if rank < 150:
            fp = fingerprint(rec)
            while fp in top150_fps and salt < 200:
                salt += 1
                rec = choose_recipe(o, salt)
                fp = fingerprint(rec)
            top150_fps.add(fp)
        all_recipes[o["id"]] = rec

    assert len(top150_fps) == min(150, len(officers_sorted)), f"collision in top 150: {len(top150_fps)}"
    print(f"UNIQUE_TOP150={len(top150_fps)} (0 collisions)")

    # Remove stale portrait files not in roster
    valid_ids = {o["id"] for o in officers_sorted}
    for d in (OUT_SRC, OUT_BAKED, OUT_LG):
        for f in d.glob("*.png"):
            if f.stem not in valid_ids:
                f.unlink()

    max_colors = 0
    for o in officers_sorted:
        im_src = render_portrait(o, all_recipes[o["id"]])
        im_src.save(OUT_SRC / f"{o['id']}.png", "PNG")
        im_baked = im_src.resize((W * SCALE, H * SCALE), Image.NEAREST)
        im_baked.save(OUT_BAKED / f"{o['id']}.png", "PNG")
        im_lg = im_src.resize((W * SCALE_LG, H * SCALE_LG), Image.NEAREST)
        im_lg.save(OUT_LG / f"{o['id']}.png", "PNG")
        colors = im_baked.getcolors(maxcolors=256)
        assert colors is not None and len(colors) <= 16, f"{o['id']} exceeded 16 colors: {len(colors) if colors else '>256'}"
        max_colors = max(max_colors, len(colors))

    print(f"GENERATED={len(officers_sorted)} SRC={W}x{H} BAKED={W*SCALE}x{H*SCALE} LG={W*SCALE_LG}x{H*SCALE_LG} MAX_COLORS={max_colors}")

    # Build 2x36 = 72 face contact sheet (9x8 grid at 2x scale = 864x1152)
    sample_top = officers_sorted[:36]
    sample_proc = officers_sorted[200:236]
    samples = sample_top + sample_proc
    cols, rows = 9, 8
    tile_w, tile_h = W * 2, H * 2
    pad = 6
    sheet = Image.new("RGB", (cols * (tile_w + pad) + pad, rows * (tile_h + pad) + pad), (12, 12, 14))
    for i, o in enumerate(samples):
        r, c = divmod(i, cols)
        im = Image.open(OUT_SRC / f"{o['id']}.png").convert("RGB").resize((tile_w, tile_h), Image.NEAREST)
        sheet.paste(im, (pad + c * (tile_w + pad), pad + r * (tile_h + pad)))
    sheet.save(SHEET_PATH, "PNG")
    print(f"SHEET={SHEET_PATH} ({sheet.size[0]}x{sheet.size[1]})")


if __name__ == "__main__":
    main()
