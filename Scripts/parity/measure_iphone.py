#!/usr/bin/env python3 -I
"""Measure the floating tab bar in an iPhone screenshot: python3 -I measure_iphone.py <png> <scale> [dark]
Prints bounding boxes in points for: capsule (non-background), selection indicator, per-slot icon/label clusters, plus sampled colors."""
import sys
import numpy as np
from PIL import Image
f, scale = sys.argv[1], float(sys.argv[2]); dark = len(sys.argv) > 3 and sys.argv[3] == "dark"
im = np.asarray(Image.open(f).convert("RGB")).astype(int)
H, W, _ = im.shape
bg = np.array([0, 0, 0]) if dark else np.array([255, 255, 255])
region_top = H - int(300 * scale)
sub = im[region_top:, :, :]
diff = np.abs(sub - bg).sum(axis=2)
mask = diff > 6
ys, xs = np.where(mask)
def pt(v): return round(v / scale, 2)
print(f"file {f} size {W}x{H} px, scale {scale}")
print(f"capsule+shadow bbox (pt): x {pt(xs.min())}..{pt(xs.max()+1)}  y {pt(region_top+ys.min())}..{pt(region_top+ys.max()+1)}  (w {pt(xs.max()+1-xs.min())}, h {pt(ys.max()+1-ys.min())})")
# stronger threshold = the visible capsule body (ignore the faint drop shadow)
mask2 = diff > 18
ys2, xs2 = np.where(mask2)
print(f"capsule body bbox (diff>18) (pt): x {pt(xs2.min())}..{pt(xs2.max()+1)}  y {pt(region_top+ys2.min())}..{pt(region_top+ys2.max()+1)}  (w {pt(xs2.max()+1-xs2.min())}, h {pt(ys2.max()+1-ys2.min())})")
# row profile: for each row in the region, count masked pixels -> find capsule vertical extent by rows with wide coverage
cov = mask2.sum(axis=1)
rows = np.where(cov > W * 0.5)[0]
if len(rows): print(f"rows with >50% coverage (pt): y {pt(region_top+rows.min())}..{pt(region_top+rows.max()+1)}")
# colors: tint (saturated), text/icon (dark or light), indicator (grey)
r, g, b = sub[..., 0], sub[..., 1], sub[..., 2]
mx = np.maximum(np.maximum(r, g), b); mn = np.minimum(np.minimum(r, g), b)
sat = (mx - mn)
blue = (sat > 60) & (b > r + 40)
red = (sat > 60) & (r > b + 40) & (r > g + 40)
tint = blue | red
ty, tx = np.where(tint)
if len(ty):
    print(f"tinted pixels bbox (pt): x {pt(tx.min())}..{pt(tx.max()+1)} y {pt(region_top+ty.min())}..{pt(region_top+ty.max()+1)}")
    # split icon vs label by the biggest vertical gap
    rows_t = np.unique(ty); gaps = np.diff(rows_t); 
    if len(gaps) and gaps.max() > 3:
        k = gaps.argmax(); top_rows = rows_t[:k+1]; bot_rows = rows_t[k+1:]
        for name, rr in (("tint icon", top_rows), ("tint label", bot_rows)):
            m = tint.copy(); m[~np.isin(np.arange(sub.shape[0]), rr), :] = False
            yy, xx = np.where(m)
            print(f"  {name} bbox (pt): x {pt(xx.min())}..{pt(xx.max()+1)} y {pt(region_top+yy.min())}..{pt(region_top+yy.max()+1)} (w {pt(xx.max()+1-xx.min())}, h {pt(yy.max()+1-yy.min())})")
    vals = sub[tint]; print(f"  tint color median RGB {np.median(vals, axis=0).astype(int)}  darkest {vals[vals.sum(1).argmin()]}  most saturated {vals[(vals.max(1)-vals.min(1)).argmax()]}")
# unselected glyph/text pixels: near black (light) or near white (dark), low saturation
if dark: glyph = (sat < 30) & (mn > 200)
else: glyph = (sat < 30) & (mx < 90)
gy, gx = np.where(glyph)
# cluster columns into slots by gaps > 12px
cols = np.unique(gx); splits = np.where(np.diff(cols) > int(10 * scale))[0]
starts = np.r_[cols[0], cols[splits + 1]]; ends = np.r_[cols[splits], cols[-1]]
print("unselected clusters (x ranges, pt):")
for s, e in zip(starts, ends):
    m = glyph.copy(); m[:, :s] = False; m[:, e+1:] = False
    yy, xx = np.where(m); rows_u = np.unique(yy); gaps = np.diff(rows_u)
    line = f"  x {pt(s)}..{pt(e+1)} (center {pt((s+e+1)/2)}) y {pt(region_top+yy.min())}..{pt(region_top+yy.max()+1)}"
    if len(gaps) and gaps.max() > 3:
        k = gaps.argmax(); icon_rows = rows_u[:k+1]; label_rows = rows_u[k+1:]
        mi = m.copy(); mi[~np.isin(np.arange(sub.shape[0]), icon_rows), :] = False; iy, ix = np.where(mi)
        ml = m.copy(); ml[~np.isin(np.arange(sub.shape[0]), label_rows), :] = False; ly, lx = np.where(ml)
        line += f" | icon x {pt(ix.min())}..{pt(ix.max()+1)} y {pt(region_top+iy.min())}..{pt(region_top+iy.max()+1)} (w {pt(ix.max()+1-ix.min())} h {pt(iy.max()+1-iy.min())}) | label x {pt(lx.min())}..{pt(lx.max()+1)} y {pt(region_top+ly.min())}..{pt(region_top+ly.max()+1)} (h {pt(ly.max()+1-ly.min())})"
    print(line)
    vals = sub[m]; print(f"     glyph darkest/lightest RGB {vals[vals.sum(1).argmin()]} / {vals[vals.sum(1).argmax()]}")
# indicator: grey pixels inside the capsule distinct from the capsule fill. Sample a horizontal line through the icon row center
def sample(x_pt, y_pt):
    x, y = int(x_pt * scale), int(y_pt * scale); return im[y, x]
print("samples (pt -> RGB):")
for (x, y) in [(5, 760), (196, 760), (196, 790), (196, 835), (70, 779), (70, 822), (24, 800), (30, 800), (40, 800), (120, 800), (150, 800)]:
    print(f"  ({x},{y}) -> {sample(x, y)}")
