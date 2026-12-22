#!/usr/bin/env python3
"""Dominant colours of a region in two captures: colors.py <a.png> <b.png> <x0,y0,x1,y1 in pt> [scale] [top-k]

Prints the k most frequent colours (quantised to 4 levels) of the region in each image, so fills (capsule,
platter, glyph interiors, tint) can be compared without anti-aliased edge pixels.
"""
import sys
from collections import Counter
import numpy as np
from PIL import Image

a_path, b_path, box = sys.argv[1:4]
scale = float(sys.argv[4]) if len(sys.argv) > 4 else 3.0
k = int(sys.argv[5]) if len(sys.argv) > 5 else 6
x0, y0, x1, y1 = (float(v) for v in box.split(","))
for path in (a_path, b_path):
    img = np.asarray(Image.open(path).convert("RGB"))
    reg = img[int(y0 * scale):int(y1 * scale), int(x0 * scale):int(x1 * scale)].reshape(-1, 3)
    q = (reg // 4) * 4
    c = Counter(map(tuple, q))
    total = len(reg)
    print(path.split("/")[-2] + "/" + path.split("/")[-1], " ".join(f"{col}:{n * 100 / total:.1f}%" for col, n in c.most_common(k)))
