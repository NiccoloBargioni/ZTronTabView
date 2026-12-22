#!/usr/bin/env python3 -I
"""Measure a CalibrationScreen capture: python3 -I calibrate.py <png> <page> <scale>
Replicates CalibrationScreen's cell order (4 columns of 96 x 40 pt) and prints each candidate's glyph bbox size in points,
then the best match for each known target."""
import sys
import numpy as np
from PIL import Image
f, page, S = sys.argv[1], sys.argv[2], float(sys.argv[3])
im = np.asarray(Image.open(f).convert("RGB")).astype(int)
weights = ["regular", "medium", "semibold", "bold"]
cells = []  # (group, label)
if page == "text":
    for word in ("Settings", "Home"):
        for size in (9.5, 10, 10.5, 11, 12):
            for w in weights: cells.append((word, f"{word} {size} {w}"))
elif page == "ipadtext":
    for word in ("Settings", "Library"):
        for size in (17, 18, 19, 20, 21, 22):
            for w in weights: cells.append((word, f"{word} {size} {w}"))
elif page in ("symbols", "symbols2"):
    wt = "regular" if page == "symbols" else "medium"
    for name in ("house.fill", "books.vertical.fill", "gear", "person.crop.circle.fill", "map.fill"):
        for size in (18, 19, 20, 21, 22, 23, 24, 25): cells.append((name, f"{name} {size} {wt}"))
elif page == "symbols3":
    for name in ("ellipsis", "magnifyingglass", "sidebar.leading", "chevron.right"):
        for size in (16, 17, 18, 19, 20, 21, 22, 24, 26): cells.append((name, f"{name} {size} regular"))
        for size in (16, 17, 18, 19, 20, 22): cells.append((name, f"{name} {size} semibold"))
targets = {  # measured on the native bars (pt): width, height
    "Settings": (39.33, 9.0) if page == "text" else (76.0, 19.0), "Home": (28.0, 7.33), "Library": (63.5, 19.0),
    "house.fill": (27.33, 24.0), "books.vertical.fill": (27.33, 24.67), "gear": (26.0, 26.0),
    "person.crop.circle.fill": (23.0, 23.0), "map.fill": (23.33, 21.67),
}
results = {}
for i, (group, label) in enumerate(cells):
    col, row = i % 4, i // 4
    x0, y0 = int(col * 96 * S), int(row * 40 * S); x1, y1 = int((col + 1) * 96 * S), int((row + 1) * 40 * S)
    cell = im[y0:y1, x0:x1, :]; mx = cell.max(axis=2); mask = mx < 90
    ys, xs = np.where(mask)
    if not len(ys): print(f"{label}: empty"); continue
    w, h = (xs.max() + 1 - xs.min()) / S, (ys.max() + 1 - ys.min()) / S
    results.setdefault(group, []).append((label, w, h))
    print(f"{label}: w {w:.2f} h {h:.2f}")
print("---- best matches")
for group, lst in results.items():
    if group in targets:
        tw, th = targets[group]
        best = sorted(lst, key=lambda r: abs(r[1] - tw) + abs(r[2] - th))[:3]
        print(f"{group} target {tw}x{th}: " + "; ".join(f"{l} ({w:.2f}x{h:.2f})" for l, w, h in best))
