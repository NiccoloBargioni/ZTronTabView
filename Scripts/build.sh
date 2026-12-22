#!/bin/bash
# usage: Scripts/build.sh [extra xcodebuild args]
# Builds the library for the iOS Simulator with warnings as errors (the manifest itself stays warning-neutral).
cd "$(dirname "$0")/.." || exit 1
xcodebuild build -quiet -scheme ZTronTabView -destination "generic/platform=iOS Simulator" \
  -derivedDataPath .build/xcode SWIFT_TREAT_WARNINGS_AS_ERRORS=YES "$@"
