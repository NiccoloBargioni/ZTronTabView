#!/usr/bin/env python3 -I
"""Contact sheet: python3 -I Scripts/parity/sheet.py <out.png> <region> <scale> <png>...
region: bottom:<px> | top:<px> | full | box:x0,y0,x1,y1 (pixels of the source). Each crop is labelled with its file name."""
import sys
from PIL import Image, ImageDraw
out, region, scale, files = sys.argv[1], sys.argv[2], float(sys.argv[3]), sys.argv[4:]
tiles = []
for f in files:
    im = Image.open(f).convert("RGB")
    w, h = im.size
    if region.startswith("bottom:"): im = im.crop((0, h - int(region[7:]), w, h))
    elif region.startswith("top:"): im = im.crop((0, 0, w, int(region[4:])))
    elif region.startswith("box:"): im = im.crop(tuple(int(v) for v in region[4:].split(",")))
    if scale != 1: im = im.resize((int(im.width * scale), int(im.height * scale)), Image.LANCZOS)
    d = ImageDraw.Draw(im); d.rectangle((0, 0, 7 * len(f) + 8, 16), fill=(255, 255, 0)); d.text((4, 2), f, fill=(0, 0, 0))
    tiles.append(im)
W = max(t.width for t in tiles); H = sum(t.height for t in tiles) + 4 * (len(tiles) - 1)
sheet = Image.new("RGB", (W, H), (255, 0, 255)); y = 0
for t in tiles: sheet.paste(t, (0, y)); y += t.height + 4
sheet.save(out); print(out, sheet.size)
