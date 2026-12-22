#!/bin/bash
# usage: Scripts/parity/dump-sweep-ipad-landscape.sh <udid> <outdir>   (rotate the simulator to landscape first)
# The iPad top bar at a 24 pt safe area and 1180 pt of width, its paging thresholds in wide hosts, and the
# compact-width bar at the default text size.
cd "$(dirname "$0")/../.." || exit 1
udid="${1:?udid}"; out="${2:?outdir}"; mkdir -p "$out"
export ZT_SKIP_INSTALL=1 ZT_APPEARANCE=light
Scripts/parity/dump.sh "$udid" "$out/n5.txt" -ZTEngine native -ZTTabs 5
Scripts/parity/dump.sh "$udid" "$out/n12.txt" -ZTEngine native -ZTTabs 12
for w in 1000 900; do Scripts/parity/dump.sh "$udid" "$out/n12-w$w.txt" -ZTEngine native -ZTTabs 12 -ZTWidth $w; done
Scripts/parity/dump.sh "$udid" "$out/n5-search.txt" -ZTEngine native -ZTTabs 5 -ZTSearch 1
Scripts/parity/dump.sh "$udid" "$out/n8-sections-sidebarAdaptable.txt" -ZTEngine native -ZTTabs 8 -ZTSections 1 -ZTStyle sidebarAdaptable
Scripts/parity/dump.sh "$udid" "$out/n5-badge.txt" -ZTEngine native -ZTTabs 5 -ZTBadge 1
Scripts/parity/dump.sh "$udid" "$out/n5-list.txt" -ZTEngine native -ZTTabs 5 -ZTBackground list
Scripts/parity/dump.sh "$udid" "$out/n5-compact-w400.txt" -ZTEngine native -ZTTabs 5 -ZTCompact 1 -ZTWidth 400
Scripts/parity/dump.sh "$udid" "$out/n5-compact-w340.txt" -ZTEngine native -ZTTabs 5 -ZTCompact 1 -ZTWidth 340
Scripts/parity/dump.sh "$udid" "$out/n2-compact-w240.txt" -ZTEngine native -ZTTabs 2 -ZTCompact 1 -ZTWidth 240
ZT_APPEARANCE=dark Scripts/parity/dump.sh "$udid" "$out/n5-dark.txt" -ZTEngine native -ZTTabs 5
xcrun simctl ui "$udid" appearance light >/dev/null
echo LANDSCAPE-SWEEP-DONE
