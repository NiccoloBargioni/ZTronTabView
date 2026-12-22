#!/bin/bash
# usage: Scripts/test.sh [swift test args]
# Host unit tests (macOS, no simulator): the layout models and the ban gate's fixtures.
cd "$(dirname "$0")/.." || exit 1
Scripts/check-bans.sh && swift test -Xswiftc -warnings-as-errors "$@"
