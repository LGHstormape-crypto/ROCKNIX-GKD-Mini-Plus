"""Shrink theme PNGs taller than MAX_H to MAX_H (aspect kept). usage: shrink_theme.py <src> <dst>"""
import shutil, sys
from pathlib import Path
from PIL import Image

MAX_H = 480
src, dst = Path(sys.argv[1]), Path(sys.argv[2])
if dst.exists():
    shutil.rmtree(dst)
shutil.copytree(src, dst)
n = before = after = 0
for p in dst.rglob("*.png"):
    with Image.open(p) as im:
        w, h = im.size
        if h <= MAX_H:
            continue
        before += p.stat().st_size
        nw = max(1, round(w * MAX_H / h))
        im.load()
        out = im.resize((nw, MAX_H), Image.LANCZOS)
        out.save(p, optimize=True)
    after += p.stat().st_size
    n += 1
print(f"shrunk {n} png: {before >> 20} MB -> {after >> 20} MB")
