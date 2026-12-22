#!/bin/bash
# usage: Scripts/parity/dump-sweep-ipad-classic.sh <udid> <outdir>
# iPadOS 15–18 bars: the top bar of iPadOS 18 (regular width), the bottom bar of iPadOS 17 and earlier, the
# sidebar of `sidebarAdaptable` (18+), sections, search, badges, selection, dark mode, a list page, compact width.
cd "$(dirname "$0")/../.." || exit 1
udid="${1:?udid}"; out="${2:?outdir}"; mkdir -p "$out"
export ZT_SKIP_INSTALL=1
xcrun simctl install "$udid" Demo/DerivedData/Build/Products/Debug-iphonesimulator/ZTronTabViewDemo.app || exit 1
export ZT_APPEARANCE=light
for n in 2 5 8 12; do Scripts/parity/dump.sh "$udid" "$out/n$n.txt" -ZTEngine native -ZTTabs $n; done
Scripts/parity/dump.sh "$udid" "$out/n5-sidebarAdaptable.txt" -ZTEngine native -ZTTabs 5 -ZTStyle sidebarAdaptable
Scripts/parity/dump.sh "$udid" "$out/n8-sections.txt" -ZTEngine native -ZTTabs 8 -ZTSections 1
Scripts/parity/dump.sh "$udid" "$out/n8-sections-sidebarAdaptable.txt" -ZTEngine native -ZTTabs 8 -ZTSections 1 -ZTStyle sidebarAdaptable
Scripts/parity/dump.sh "$udid" "$out/n5-search.txt" -ZTEngine native -ZTTabs 5 -ZTSearch 1
Scripts/parity/dump.sh "$udid" "$out/n5-badge.txt" -ZTEngine native -ZTTabs 5 -ZTBadge 1 -ZTBadgeAll 1
Scripts/parity/dump.sh "$udid" "$out/n5-sel2.txt" -ZTEngine native -ZTTabs 5 -ZTSelect 2
Scripts/parity/dump.sh "$udid" "$out/n5-list.txt" -ZTEngine native -ZTTabs 5 -ZTBackground list
Scripts/parity/dump.sh "$udid" "$out/n12-w600.txt" -ZTEngine native -ZTTabs 12 -ZTWidth 600
Scripts/parity/dump.sh "$udid" "$out/n5-compact-w400.txt" -ZTEngine native -ZTTabs 5 -ZTCompact 1 -ZTWidth 400
Scripts/parity/dump.sh "$udid" "$out/n7-compact-w400.txt" -ZTEngine native -ZTTabs 7 -ZTCompact 1 -ZTWidth 400
ZT_APPEARANCE=dark Scripts/parity/dump.sh "$udid" "$out/n5-dark.txt" -ZTEngine native -ZTTabs 5
xcrun simctl ui "$udid" appearance light >/dev/null
echo CLASSIC-SWEEP-DONE
