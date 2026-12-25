#!/usr/bin/env python3
"""청크-2 도착분 검수 대기 스테이징: /tmp/agy_batch2/<id>.png 신규분만
/tmp/agy_batch2/staged_src/ 로 복사 + 타일 변환(data/portraits,_lg).
완료 판정용 processed 로그 유지. 눈검수는 별도(蒙太奇)."""
import os, shutil, subprocess, sys

SRC = sys.argv[1] if len(sys.argv) > 1 else "/tmp/agy_batch2"
REPO = "/home/bc/.openclaw/workspace/rottk2"
STAGED = f"{SRC}/staged_src"
PROCESSED = f"{SRC}/processed.txt"
MIN_BYTES = 100_000

VALID = set()
import glob
for f in glob.glob(f"{SRC}/p_*.id"):
    VALID.add(open(f).read().strip())

os.makedirs(STAGED, exist_ok=True)
done = set(open(PROCESSED).read().split()) if os.path.exists(PROCESSED) else set()

for f in sorted(os.listdir(SRC)):
    if not f.endswith(".png"):
        continue
    oid = f[:-4]
    if oid not in VALID:
        continue
    if oid in done:
        continue
    path = os.path.join(SRC, f)
    if os.path.getsize(path) < MIN_BYTES:
        print(f"skip-tiny {oid}")
        continue
    shutil.copy2(path, os.path.join(STAGED, f))
    r = subprocess.run(["python3", f"{REPO}/tools/cel16.py", path,
                        f"{REPO}/data/portraits/{f}", f"{REPO}/data/portraits_lg/{f}"],
                       capture_output=True, text=True)
    if r.returncode != 0:
        print(f"FAIL-cel16 {oid}: {r.stderr.strip()[:200]}")
        os.remove(os.path.join(STAGED, f))
        continue
    with open(PROCESSED, "a") as fh:
        fh.write(oid + "\n")
    done.add(oid)
    print(f"staged {oid}")
print(f"total processed: {len(done)}")
