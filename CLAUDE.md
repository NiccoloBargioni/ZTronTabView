# ZTronTabView — pure-SwiftUI `TabView` look-alike (`ZTronTabView`), iOS 15+

## Non-negotiables (library = `Sources/ZTronTabView`)
- Banned: UIKit (any `UI*` name), `ObservableObject` / `@StateObject` / `@ObservedObject` / `@EnvironmentObject`, Combine,
  `AnyObject` and classes, `AnyView` / `AnyShape` / `AnyTransition` / `AnyHashable`, `any P` existentials, reflection,
  private API, `unsafeFlags`. `Scripts/check-bans.sh` enforces this (fixtures first, then the scan); CI runs it.
- State model: `@State`, `@Binding`, `@Environment`, `PreferenceKey` only. `@Observable` is unavailable at iOS 15.
- Every file that imports SwiftUI starts with `#if os(iOS)` so `swift build` / `swift test` run on macOS; pure
  geometry lives in `TabView/Model` (Foundation only) and is unit-tested there.
- Swift 6 language mode, `ExistentialAny`, `MemberImportVisibility`, `InternalImportsByDefault`: `public import SwiftUI`
  only in files whose public API exposes SwiftUI types. Warnings are errors in CI, not in the manifest.
- Demo (`Demo/`) and tests may use anything (the demo's `HierarchyDump` uses UIKit on purpose to measure the native bar).

## Commands
- Host: `Scripts/test.sh` (ban gate + `swift test`). iOS: `Scripts/build.sh`, `Scripts/build-demo.sh`, `Scripts/test-ui.sh [simulator]`.
- Parity instruments (`Scripts/parity/`): `capture.sh` (screenshot of a demo scenario), `dump.sh` (view-hierarchy dump of
  the native bar via `-ZTDump 1`), `dump-sweep-*.sh` (iPhone, iPad, iPad wide/narrow/landscape/classic), `diff.py <native>
  <ztron> <out.png> [bottom:N|top:N|box:x0,y0,x1,y1|full] [scale]` (pixel diff + bbox), `colors.py <a> <b> <x0,y0,x1,y1 pt>
  [scale] [k]` (dominant colours of a region), `analyze_dump.py`, `sheet.py`, `measure_*.py`, `calibrate.py`.
- Interactive states (More list, pushed page, open sidebar, page 2): `xcrun simctl launch <udid> dev.ztron.ZTronTabViewDemo
  … -ZTDump 1 -ZTDumpDelay 60`, perform the taps (iOS Simulator MCP: always pass `device`; x/y taps need a prior
  screenshot of that device; marker taps fail under load), then copy `<app container>/Documents/dump.txt`
  (`xcrun simctl get_app_container <udid> dev.ztron.ZTronTabViewDemo data`) and `xcrun simctl io <udid> screenshot`.
- Before measuring on a simulator check its text size: `xcrun simctl spawn <udid> defaults read com.apple.UIKit
  UIPreferredContentSizeCategoryName` must be `UICTContentSizeCategoryL` (one iPad had AccessibilityXXXL set, which scales
  the iPad top bar and sidebar but not the iPhone bars); fix with `defaults write … UICTContentSizeCategoryL`.
- Demo scenarios are launch arguments: `-ZTEngine native|ztron|calib -ZTTabs N -ZTStyle automatic|sidebarAdaptable|tabBarOnly
  -ZTScheme dark|light -ZTTint red|… -ZTBadge 1 -ZTBadgeAll 1 -ZTBackground plain|photo|list -ZTSections 1 -ZTSearch 1
  -ZTSelect i -ZTWidth W -ZTHeight H -ZTCompact 1 -ZTSidebarOpen 1 -ZTDump 1 -ZTDumpDelay s`.
- Pitfalls met while matching pixels: a view added after `.glassEffect` is taken as backdrop and fogs the glass (badges go
  before it); a bar overlaid at the bottom must take the container's full width or SwiftUI centres the shrunken stack; the
  host's overlay container already ends at the safe-area edge (do not pad by the inset again); UIKit's sidebar glass is
  much less clear than a bar's (a 60 % blue-grey wash over `.regular` glass reproduces it over white, grey and black);
  the iPad bottom bar of iPadOS 15–17 uses the stacked bar's 23 pt symbol beside its 13 pt label (not the 17 pt one of the
  iPhone's inline bar) and overflows after eight items, so `ZTronTabChromeKind.isCompactBar` must list it; an unqualified
  `overlayPreferenceValue` call inside a `View` extension's closure applies to `self` and draws the whole view again (the
  glass bars were drawn twice that way, which the iOS Simulator MCP's `inspect` betrayed as duplicated accessibility
  elements, and which had skewed the platter calibration), so preference-reading overlays are `ViewModifier` structs. An `.accessibilityElement(children: .contain)`
  container exposes every descendant element, `.accessibilityHidden(true)` ones included (the demo's
  `-ZTEngine probe` screen shows it), so the "Tab Bar" container is applied before the hidden overlays (the glass
  bar's lens copy, the badges) are added, never around them.
- Capture pitfalls: hosted-width and list scenarios on the iPadOS 17 iPad need `ZT_SETTLE=14` or the native capture shows
  the previous layout; the iOS Simulator MCP takes screenshots of that iPad but its taps do not register there.
  Pass launch arguments to `capture.sh` literally or from a bash script: in zsh an unquoted `$args` stays one word,
  so `-ZTTabs 2` arrives as a single unknown argument and every capture silently shows the default five-tab
  scenario (byte-identical PNGs across scenarios are the tell).
- Accessibility checks: the iOS Simulator MCP's `inspect` reads the accessibility runtime's tree (what a screen
  reader gets); XCUITest still snapshots a page hidden with `.accessibilityHidden`, so the UI tests check hittability
  for hidden pages, and `exists` only for what should be present. UITabBar's buttons carry a badge as their value
  ("1 item", "3 items"); `-ZTEngine probe` is a demo-only screen of accessibility constructs to inspect.
- Measured data lives per runtime/device in `docs/parity/dumps`: `27.0-iPhone15`, `27.0-iPad10-L` (+`-wide`,
  `-landscape`; the plain `27.0-iPad10` set is at an accessibility text size: do not use it for the top bar or sidebar),
  `18.6-iPhone15` (+`-landscape`), `18.6-iPad10`, `17.5-iPad10`.
- Simulators are named `ztron-parity-<runtime>-<device>`; boot at most two or three at a time (this Mac thrashes beyond
  that) and run sweeps in the background. Rotation: iOS Simulator MCP `rotate`; the orientation persists across relaunches.

## Layout of the source
- `TabView/API`: `ZTronTabView`'s public surface (`ZTronTab`, `ZTronTabSection`, `ZTronTabForEach`, builder, styles, environment).
- `TabView/Model`: measured geometry tables and policies (`ZTronGlassBottomBarLayout`, `ZTronTabBarOverflow`, generation).
- `TabView/Chrome`: the bars (glass bottom, classic bottom, iPad top bar, sidebar, More screen, badge, platter).
- `TabView/Host`: `ZTronTabView` itself and the chrome resolution.
- `docs/API-parity.md`: the SwiftUI → ZTron API mapping and the per-release backport designs (the spec for new API: no empty fallbacks).
- `docs/parity/`: measurement notes; `docs/parity/captures` and `docs/parity/dumps` are gitignored raw data.
