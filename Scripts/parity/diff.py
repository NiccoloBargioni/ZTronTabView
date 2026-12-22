#!/usr/bin/env python3
"""Compare two captures: diff.py <native.png> <ztron.png> <out.png> [region] [scale]

region: bottom:N (bottom N pt), top:N, box:x0,y0,x1,y1 (pt) or full. Writes a sheet native | ztron | diff
(differences highlighted) and prints the share of differing pixels and the bounding box of the differences.
"""
import sys
import numpy as np
from PIL import Image

a_path, b_path, out = sys.argv[1:4]
region = sys.argv[4] if len(sys.argv) > 4 else "full"
scale = float(sys.argv[5]) if len(sys.argv) > 5 else 3.0
a = np.asarray(Image.open(a_path).convert("RGB")).astype(int)
b = np.asarray(Image.open(b_path).convert("RGB")).astype(int)
if a.shape != b.shape:
    print(f"size mismatch {a.shape} vs {b.shape}"); sys.exit(1)
H, W, _ = a.shape
y0, y1, x0, x1 = 0, H, 0, W
if region.startswith("bottom:"): y0 = H - int(float(region[7:]) * scale)
elif region.startswith("top:"): y1 = int(float(region[4:]) * scale)
elif region.startswith("box:"):
    bx0, by0, bx1, by1 = (float(v) for v in region[4:].split(","))
    x0, y0, x1, y1 = int(bx0 * scale), int(by0 * scale), int(bx1 * scale), int(by1 * scale)
ra, rb = a[y0:y1, x0:x1], b[y0:y1, x0:x1]
d = np.abs(ra - rb).max(axis=2)
mask = d > 24
share = mask.mean()
print(f"differing pixels (>24 levels): {share * 100:.2f}%  mean abs diff {np.abs(ra - rb).mean():.2f}")
ys, xs = np.where(mask)
if len(ys):
    print(f"diff bbox (pt): x {x0 / scale + xs.min() / scale:.2f}..{x0 / scale + (xs.max() + 1) / scale:.2f}  y {y0 / scale + ys.min() / scale:.2f}..{y0 / scale + (ys.max() + 1) / scale:.2f}")
    # column / row profile of differences, in 10 pt bins
    cols = mask.sum(axis=0); rows = mask.sum(axis=1)
    bins = int(10 * scale)
    colbins = [int(cols[i:i + bins].sum()) for i in range(0, cols.shape[0], bins)]
    rowbins = [int(rows[i:i + bins].sum()) for i in range(0, rows.shape[0], bins)]
    print("diff per 10pt column bin:", colbins)
    print("diff per 10pt row bin:", rowbins)
vis = rb.copy()
vis[mask] = [255, 0, 255]
sheet = np.concatenate([ra, np.full((ra.shape[0], 6, 3), 128), rb, np.full((ra.shape[0], 6, 3), 128), vis], axis=1).astype(np.uint8)
img = Image.fromarray(sheet)
if img.width > 2400: img = img.resize((2400, int(img.height * 2400 / img.width)))
img.save(out)
print(out)
