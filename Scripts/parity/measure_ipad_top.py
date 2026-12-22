#!/usr/bin/env python3 -I
"""Measure the iPad top tab bar: python3 -I measure_ipad_top.py <png> <scale> [dark]"""
import sys
import numpy as np
from PIL import Image
f, scale = sys.argv[1], float(sys.argv[2]); dark = len(sys.argv) > 3 and sys.argv[3] == "dark"
im = np.asarray(Image.open(f).convert("RGB")).astype(int); H, W, _ = im.shape
bg = np.array([0, 0, 0]) if dark else np.array([255, 255, 255])
y0, y1 = int(20 * scale), int(110 * scale)          # below the status bar text, above the content
sub = im[y0:y1, int(100*scale):int((W/scale-100)*scale), :]; xoff = int(100*scale)
diff = np.abs(sub - bg).sum(axis=2)
def pt(v): return round(v / scale, 2)
m = diff > 18; ys, xs = np.where(m)
print(f"capsule body bbox (pt): x {pt(xoff+xs.min())}..{pt(xoff+xs.max()+1)} y {pt(y0+ys.min())}..{pt(y0+ys.max()+1)} (w {pt(xs.max()+1-xs.min())} h {pt(ys.max()+1-ys.min())})")
m = diff > 6; ys, xs = np.where(m)
print(f"capsule+shadow bbox (pt): x {pt(xoff+xs.min())}..{pt(xoff+xs.max()+1)} y {pt(y0+ys.min())}..{pt(y0+ys.max()+1)}")
r, g, b = sub[..., 0], sub[..., 1], sub[..., 2]
mx = np.maximum(np.maximum(r, g), b); mn = np.minimum(np.minimum(r, g), b); sat = mx - mn
tint = (sat > 60) & (b > r + 40); ty, tx = np.where(tint)
if len(ty): print(f"tinted text bbox (pt): x {pt(xoff+tx.min())}..{pt(xoff+tx.max()+1)} y {pt(y0+ty.min())}..{pt(y0+ty.max()+1)} (w {pt(tx.max()+1-tx.min())} h {pt(ty.max()+1-ty.min())}) median {np.median(sub[tint],axis=0).astype(int)}")
glyph = ((sat < 30) & (mn > 200)) if dark else ((sat < 30) & (mx < 90))
gy, gx = np.where(glyph); cols = np.unique(gx); splits = np.where(np.diff(cols) > int(14 * scale))[0]
starts = np.r_[cols[0], cols[splits + 1]]; ends = np.r_[cols[splits], cols[-1]]
for s, e in zip(starts, ends):
    mm = glyph.copy(); mm[:, :s] = False; mm[:, e+1:] = False; yy, xx = np.where(mm)
    print(f"text cluster x {pt(xoff+s)}..{pt(xoff+e+1)} (c {pt(xoff+(s+e+1)/2)}, w {pt(e+1-s)}) y {pt(y0+yy.min())}..{pt(y0+yy.max()+1)} (h {pt(yy.max()+1-yy.min())}) darkest {sub[mm][sub[mm].sum(1).argmin()]}")
# indicator scan along the capsule's vertical center
yc = int((y0 + ys.min() + y0 + ys.max()) / 2)
row = im[yc, :, 0]; fill = row[int(W/2)]
mm = (np.abs(row - fill) > 6) & (np.abs(row - fill) < 80)
runs = []; start = None
for i, v in enumerate(mm):
    if v and start is None: start = i
    if not v and start is not None: runs.append((start, i)); start = None
print(f"center row y={pt(yc)} fill={fill} runs:", [(pt(a), pt(b), int(row[a:b].mean())) for a, b in runs if b - a > 3 * scale])
for xpt in (190, 200):
    col = im[:, int(xpt*scale), 0]; yy = np.where((np.abs(col - fill) > 6) & (np.abs(col - fill) < 80))[0]; yy = yy[(yy > y0) & (yy < y1)]
    if len(yy): print(f" x={xpt}pt indicator rows {pt(yy.min())}..{pt(yy.max()+1)} mean {int(col[yy].mean())}")
print("samples:", [(x, y, tuple(im[int(y*scale), int(x*scale)])) for (x, y) in [(410, 30), (410, 52), (410, 74), (200, 52), (180, 52), (175, 52)]])
