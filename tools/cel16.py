#!/usr/bin/env python3
"""Cel-style source PNG -> game portrait tiles (16 colors, ED dither 0.35).

Usage:
  cel16.py SRC.png OUT.png                        # 144x216 (data/portraits)
  cel16.py SRC.png OUT.png LG.png                 # + 288x432 (data/portraits_lg)
  cel16.py SRC.png OUT.png [--size 96x144] [--disp DISP.png]
    --size WxH: override tile size (LG.png implies 288x432 as second output)
    --disp: 3x nearest preview of the main tile
Pipeline (validated 2026-12-25, style FINAL):
  center-crop 2:3 -> LANCZOS resize -> Unsharp -> quantize 16 MEDIANCUT
  (no dither) -> manual Floyd error-diffusion strength 0.35 vs 16-color palette.
"""
import sys
from PIL import Image, ImageFilter

ED_STRENGTH = 0.35


def to_tile(src_path: str, W: int, H: int) -> Image.Image:
    im = Image.open(src_path).convert("RGB")
    # center-crop to 2:3 then downscale
    w, h = im.size
    target = w * 3 / 2
    if h > target:
        top = (h - target) / 2
        im = im.crop((0, int(top), w, int(top + target)))
    else:
        tw = h * 2 / 3
        left = (w - tw) / 2
        im = im.crop((int(left), 0, int(left + tw), h))
    im = im.resize((W, H), Image.LANCZOS)
    im = im.filter(ImageFilter.UnsharpMask(radius=1.2, percent=120, threshold=2))
    pal = im.quantize(colors=16, method=Image.MEDIANCUT, dither=Image.Dither.NONE)
    qpal = pal.getpalette()
    pal_rgb = [qpal[i * 3: i * 3 + 3] for i in range(16)]

    def nearest(c):
        r, g, b = c
        best, bi = 1 << 30, 0
        for i, (pr, pg, pb) in enumerate(pal_rgb):
            d = (r - pr) * (r - pr) * 2 + (g - pg) * (g - pg) * 3 + (b - pb) * (b - pb) * 2
            if d < best:
                best, bi = d, i
        return bi

    src = im.load()
    err = [[(0, 0, 0) for _ in range(W)] for _ in range(H)]
    out = Image.new("P", (W, H))
    out.putpalette([v for c in pal_rgb for v in c] + [0] * (768 - 48))
    ol = out.load()
    for y in range(H):
        for x in range(W):
            r, g, b = src[x, y]
            er, eg, eb = err[y][x]
            r, g, b = max(0, min(255, r + er)), max(0, min(255, g + eg)), max(0, min(255, b + eb))
            i = nearest((r, g, b))
            ol[x, y] = i
            pr, pg, pb = pal_rgb[i]
            qr, qg, qb = r - pr, g - pg, b - pb
            qr, qg, qb = int(qr * ED_STRENGTH), int(qg * ED_STRENGTH), int(qb * ED_STRENGTH)
            for dx, wgt in ((1, 7), (2, 3), (-1, 5)):
                nx = x + dx
                if 0 <= nx < W and y + 1 < H:
                    o = err[y + 1][nx]
                    err[y + 1][nx] = (o[0] + qr * wgt // 16, o[1] + qg * wgt // 16, o[2] + qb * wgt // 16)
            if x + 1 < W:
                o = err[y][x + 1]
                err[y][x + 1] = (o[0] + qr // 16, o[1] + qg // 16, o[2] + qb // 16)
    return out


def main():
    args = sys.argv[1:]
    if len(args) < 2:
        sys.exit(__doc__)
    src = args[0]
    out = args[1]
    size = (144, 216)
    if "--size" in args:
        s = args[args.index("--size") + 1]
        size = tuple(int(v) for v in s.lower().split("x"))
    tile = to_tile(src, size[0], size[1])
    tile.save(out)
    # second positional = lg output (288x432)
    positional = [a for i, a in enumerate(args) if i >= 2 and not a.startswith("--") and args[i - 1] not in ("--size", "--disp")]
    if len(positional) >= 1:
        to_tile(src, 288, 432).save(positional[0])
    if "--disp" in args:
        d = args[args.index("--disp") + 1]
        tile.resize((size[0] * 3, size[1] * 3), Image.NEAREST).convert("RGB").save(d)


if __name__ == "__main__":
    main()
