#!/usr/bin/env python3
"""Summarise a view-hierarchy dump written by the demo's HierarchyDump (-ZTDump 1).

usage: analyze_dump.py <dump.txt>... [--all]
Prints, per dump: the window line, the tab bar's frames (bar, platter/capsule, item buttons, selection view), the
labels (text, font, size, colour), the image views (frame, image size, tint) and badge / glass / lens / sidebar
views. --all prints every line that mentions a tab-bar related class.
"""
import re, sys

FRAME = re.compile(r"frame=\(([-\d.]+),([-\d.]+) ([-\d.]+)x([-\d.]+)\)")
INTERESTING = re.compile(r"TabBar|Platter|TabButton|Selection|Lens|Glass|Badge|Label |UIImageView|Sidebar|Pag|Chevron|"
                         r"Toggle|Separator|Shadow|Barrier|Background|Floating|More", re.I)

def frame(line):
    m = FRAME.search(line)
    return tuple(float(x) for x in m.groups()) if m else None

def fmt(f):
    x, y, w, h = f
    return f"x{x:g} y{y:g} w{w:g} h{h:g} (right {x + w:g}, center {x + w / 2:g})"

def summarise(path, show_all):
    lines = open(path, encoding="utf-8").read().splitlines()
    print(f"==== {path}")
    print(lines[0])
    seen = set()
    for line in lines[1:]:
        stripped = line.strip()
        cls = stripped.split(" ")[0]
        f = frame(line)
        if show_all and INTERESTING.search(line):
            print("  " + re.sub(r"symbol=traits=\([^)]*\)", "", stripped)[:220])
            continue
        key = None
        if cls in ("UITabBar", "_UITabBarItemPlatterView", "_UITabSelectionView", "_UILiquidLensView", "_UIBottomTabBarGroupView",
                   "_UITopTabBarGroupView", "BadgeContainerView", "DestOutView") or "Badge" in cls or "Sidebar" in cls or "Pag" in cls.lower():
            key = (cls, f)
            label = cls
        elif cls == "_UITabButton" or cls.endswith("TabButton") or "TabBarButton" in cls:
            key = (cls, f)
            label = cls
        elif cls == "Label" or cls == "UILabel":
            m = re.search(r'text="([^"]*)" font=(\S+) color=(\S+)', line)
            key = ("label", m.groups() if m else None, f)
            label = f"label {m.group(1)!r} {m.group(2)} {m.group(3)}" if m else "label"
        elif cls == "UIImageView":
            m = re.search(r"image=(\S+) tint=(\S+)", line)
            key = ("image", m.groups() if m else None, f)
            label = f"image {m.group(1)} tint={m.group(2)}" if m else "image"
        elif "Glass" in cls or "Lens" in cls or "Effect" in cls or "Chevron" in cls or "Separator" in cls:
            key = (cls, f)
            label = cls + (" " + re.search(r"effect=(.*)", line).group(1)[:80] if "effect=" in line else "")
        if key is None or key in seen or f is None:
            continue
        seen.add(key)
        extras = " ".join(p for p in stripped.split(" ")[2:] if p.startswith(("bg=", "corner=", "alpha=", "hidden", "shadow=", "filter=")))
        print(f"  {label:60s} {fmt(f)} {extras}")

if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    for p in args:
        summarise(p, "--all" in sys.argv)
