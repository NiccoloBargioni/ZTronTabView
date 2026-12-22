#!/bin/bash
# usage: Scripts/parity/dump-sweep-ipad-wide.sh <udid> <outdir>
# Paging thresholds and content insets of the iPad top bar: twelve tabs at several hosted widths, a list page,
# a partly covered safe area, and five tabs plus search.
cd "$(dirname "$0")/../.." || exit 1
udid="${1:?udid}"; out="${2:?outdir}"; mkdir -p "$out"
export ZT_SKIP_INSTALL=1 ZT_APPEARANCE=light
for w in 820 800 780 760 700; do Scripts/parity/dump.sh "$udid" "$out/n12-w$w.txt" -ZTEngine native -ZTTabs 12 -ZTWidth $w; done
Scripts/parity/dump.sh "$udid" "$out/n5-list.txt" -ZTEngine native -ZTTabs 5 -ZTBackground list
Scripts/parity/dump.sh "$udid" "$out/n5-h1128.txt" -ZTEngine native -ZTTabs 5 -ZTHeight 1128
Scripts/parity/dump.sh "$udid" "$out/n5-badge-all.txt" -ZTEngine native -ZTTabs 5 -ZTBadge 1 -ZTBadgeAll 1
Scripts/parity/dump.sh "$udid" "$out/n12-search.txt" -ZTEngine native -ZTTabs 12 -ZTSearch 1
echo WIDE-SWEEP-DONE
