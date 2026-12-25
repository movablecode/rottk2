#!/usr/bin/env python3
"""삽화 수집기: /tmp/illus/<id>.png -> data/illustrations/<id>.png (16-color 512x384).

화이트리스트 = /tmp/illus/prompts/<id>.txt가 존재하는 id만 (몽타주 등 오염 방지).
이미 변환된 파일(<=40KB, P-mode)은 스킵. MIN_BYTES로 빈 파일 방지.
"""
import os
import subprocess
import sys

SRC = "/tmp/illus"
OUT = "data/illustrations"
PROMPTS = "/tmp/illus/prompts"
MIN_BYTES = 100_000


def main():
    os.makedirs(OUT, exist_ok=True)
    valid = {f[:-4] for f in os.listdir(PROMPTS) if f.endswith(".txt")}
    new = 0
    for f in sorted(os.listdir(SRC)):
        if not f.endswith(".png"):
            continue
        sid = f[:-4]
        src = os.path.join(SRC, f)
        if sid not in valid:
            print(f"skip(non-whitelist) {sid}")
            continue
        if os.path.getsize(src) < MIN_BYTES:
            print(f"skip(small {os.path.getsize(src)}) {sid}")
            continue
        dst = os.path.join(OUT, sid + ".png")
        if os.path.exists(dst) and os.path.getsize(dst) <= 40_000:
            continue
        r = subprocess.run(
            ["python3", "tools/illus16.py", src, dst],
            capture_output=True, text=True)
        if r.returncode != 0:
            print(f"FAIL {sid}: {r.stderr.strip()[:120]}")
            continue
        print(f"OK {sid} {os.path.getsize(dst)}B")
        new += 1
    print(f"converted={new} total_valid={len(valid)}")


if __name__ == "__main__":
    sys.exit(main())
