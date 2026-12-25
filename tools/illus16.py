#!/usr/bin/env python3
"""Event illustration converter: Nano Banana wide CG -> dense 16-color pixel art.

Usage: illus16.py SRC.png OUT.png [WxH]     (default 512x384)
Same pipeline as cel16.py (LANCZOS 4:3 center-crop, unsharp, 16 MEDIANCUT,
error-diffusion 0.35) but landscape aspect and high pixel density.
"""
import sys
from PIL import Image, ImageFilter

ED = 0.35


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    src, out = sys.argv[1], sys.argv[2]
    W, H = (512, 384)
    if len(sys.argv) > 3:
        W, H = (int(v) for v in sys.argv[3].lower().split("x"))
    im = Image.open(src).convert("RGB")
    w, h = im.size
    target_w = h * W / H
    if w > target_w:
        left = (w - target_w) / 2
        im = im.crop((int(left), 0, int(left + target_w), h))
    else:
        target_h = w * H / W
        top = (h - target_h) / 2
        im = im.crop((0, int(top), w, int(top + target_h)))
    im = im.resize((W, H), Image.LANCZOS)
    im = im.filter(ImageFilter.UnsharpMask(radius=1.2, percent=120, threshold=2))
    pal = im.quantize(colors=16, method=Image.MEDIANCUT, dither=Image.Dither.NONE)
    q = pal.getpalette()
    pal_rgb = [q[i * 3:i * 3 + 3] for i in range(16)]

    def nearest(c):
        r, g, b = c
        best, bi = 1 << 30, 0
        for i, (pr, pg, pb) in enumerate(pal_rgb):
            d = (r - pr) * (r - pr) * 2 + (g - pg) * (g - pg) * 3 + (b - pb) * (b - pb) * 2
            if d < best:
                best, bi = d, i
        return bi

    sx = im.load()
    err = [[0, 0, 0] for _ in range(W * H)]
    outim = Image.new("P", (W, H))
    outim.putpalette([v for c in pal_rgb for v in c] + [0] * (768 - 48))
    ol = outim.load()
    for y in range(H):
        for x in range(W):
            p = y * W + x
            r, g, b = sx[x, y]
            e = err[p]
            r = 0 if r + e[0] < 0 else 255 if r + e[0] > 255 else r + e[0]
            g = 0 if g + e[1] < 0 else 255 if g + e[1] > 255 else g + e[1]
            b = 0 if b + e[2] < 0 else 255 if b + e[2] > 255 else b + e[2]
            i = nearest((r, g, b))
            ol[x, y] = i
            pr, pg, pb = pal_rgb[i]
            qr, qg, qb = int((r - pr) * ED), int((g - pg) * ED), int((b - pb) * ED)
            if x + 1 < W:
                o = err[p + 1]
                o[0] += qr // 16; o[1] += qg // 16; o[2] += qb // 16
            if y + 1 < H:
                if x > 0:
                    o = err[p + W - 1]
                    o[0] += qr * 5 // 256; o[1] += qg * 5 // 256; o[2] += qb * 5 // 256
                o = err[p + W]
                o[0] += qr * 7 // 16; o[1] += qg * 7 // 16; o[2] += qb * 7 // 16
                if x + 1 < W:
                    o = err[p + W + 1]
                    o[0] += qr * 3 // 16; o[1] += qg * 3 // 16; o[2] += qb * 3 // 16
    outim.save(out)
    print(out)


if __name__ == "__main__":
    main()
