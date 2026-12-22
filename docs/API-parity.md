# API parity with SwiftUI's `TabView`

`ZTronTabView` already matches the *look* of `TabView` on iOS and iPadOS 15 through 27. This document designs the
matching *API*: what a caller writes, how each SwiftUI entry point maps to a `ZTron` one, and what every entry point
does on every release, including the releases where Apple's version of it did not exist yet. There is no empty
fallback: a feature a release never had is backported in that release's own idiom. The "Today" column of each table
says what the package does at the time of writing; everything else is the specification for the next iterations.

## Goals

1. **Prefix migration.** Code written against `TabView` ports by adding a prefix: `TabView` → `ZTronTabView`, `Tab` →
   `ZTronTab`, `TabSection` → `ZTronTabSection`, `.tabViewStyle` → `.ztronTabViewStyle`. Argument labels, order,
   defaults and generic shapes stay those of SwiftUI's declarations.
2. **One floor, no `#available` at the call site.** Every entry point is declared at iOS 15. The package decides at run
   time how a release shows a feature; callers never gate on availability.
3. **Every feature works on every release.** Where Apple's API exists, ZTron renders Apple's result. Where it does not,
   ZTron renders the feature in the idiom of that release's chrome, following the closest UIKit precedent of that era
   (the More screen, `UISplitViewController`'s sidebar, `UITabBarController`'s Configure screen, Music's mini player)
   so that the result looks like something the OS could have shown. Nothing is silently dropped.
4. **The default look stays faithful.** A caller who uses none of the newer API gets exactly the native chrome of the
   running release. Backports change what is drawn only when the caller used the feature they backport.
5. **Never trap, never leave a hole.** Unsupported *combinations* resolve to a defined state; nothing asserts, and the
   page content keeps its layout and safe-area insets.

## Naming rules

| SwiftUI | ZTron | Rule |
| --- | --- | --- |
| Container, tab and section types (`TabView`, `Tab`, `TabSection`, `TabRole`, `TabViewCustomization`, `TabCustomizationBehavior`, `TabPlacement`, `AdaptableTabBarPlacement`, `TabBarMinimizeBehavior`, `TabViewBottomAccessoryPlacement`, `TabViewSearchActivation`) | the same name with the `ZTron` prefix | Types are prefixed because the SwiftUI ones exist in the same namespace from iOS 18 or 26 and would collide or confuse completion. |
| Methods on `Tab` / `TabSection` (`.badge`, `.hidden`, `.customizationID`, `.customizationBehavior`, `.defaultVisibility`, `.tabPlacement`, `.sectionActions`, `.swipeActions`, `.springLoadingBehavior`, `.dropDestination`, the `.accessibility…` family) | the same name, unprefixed, on `ZTronTab` / `ZTronTabSection` | They are methods of ZTron's own types, so nothing is shadowed. |
| `View` modifiers (`.tabViewStyle`, `.tabViewCustomization`, `.defaultAdaptableTabBarPlacement`, `.tabViewSidebarHeader`, `.tabViewSidebarFooter`, `.tabViewSidebarBottomBar`, `.tabBarMinimizeBehavior`, `.tabViewBottomAccessory`, `.tabViewSearchActivation`, `.indexViewStyle`) | `ztron` + the SwiftUI name (`.ztronTabViewStyle`, …) | A `View` extension of the SwiftUI name would shadow the real modifier for native `TabView`s in the same module, and several take SwiftUI-only types. |
| `.toolbar(.hidden, for: .tabBar)`, `.toolbarBackground(_:for: .tabBar)`, `.toolbarColorScheme(_:for: .tabBar)` | `.ztronTabBarVisibility(_:)`, `.ztronTabBarBackground(_:)`, `.ztronTabBarColorScheme(_:)` | `.tabBar` is the only placement ZTron owns, so the placement argument is dropped. |
| Value types that exist at iOS 15 (`Visibility`, `LocalizedStringKey`, `Text`, `Image`, `Binding`, `ColorScheme`, `UTType`, `NSItemProvider`) | used as-is | No wrapper where SwiftUI's or Foundation's type is available on the floor. |
| Environment values (`\.tabViewBottomAccessoryPlacement`) | `\.ztronTabViewBottomAccessoryPlacement`, plus ZTron's own `\.ztronTabIsSelected` | Same prefix rule as modifiers. |
| ZTron-only helpers that the backports need (`ZTronSidebarToggle`, `ZTronScrollView`, `.ztronTracksScrolling()`, `.ztronSearchActivationTarget()`, `.ztronSearchable`, `.ztronBackports`) | `ZTron` prefix, documented as extras | They have no SwiftUI counterpart and are listed in their own section of the README. |

## Fidelity classes

Every cell of the inventory is one of three classes. The generations are the ones the chrome already distinguishes:
**classic** (iOS 15–18 on iPhone; iPadOS 15–17 bottom bar; iPadOS 18 top bar), **glass26**, **glass27**.

| Class | Meaning | Reference for pixels |
| --- | --- | --- |
| **N** native | Apple's API exists on that release and ZTron renders the same result. | SwiftUI's `TabView`, measured with the demo's native engine. |
| **B** backport, with a reference | Apple's SwiftUI API does not exist there, but the OS of that release shows the same thing elsewhere (a UIKit control or a system app's pattern). ZTron reproduces that rendition. | The UIKit control, hosted by the demo's native engine (the demo may use UIKit) and measured like the bars were. |
| **S** backport, fixed by this spec | Apple's API does not exist there and the release has no rendition to copy. ZTron draws the feature with the metrics this document fixes, built from the bar's own measured parts. | This document; self-consistency across releases is the test. |

Two rules decide the cells:

- **What Apple renders on a release stays as Apple renders it.** A backport never changes the look of a feature the
  release already has (sections stay flattened in a compact bar, because iOS 18+ flattens them; the glass bar ignores
  `toolbarBackground`, because SwiftUI ignores it there).
- **A backport lives on the surface that release uses for the same job.** In compact widths that surface is the More
  screen; on iPadOS 15–17 in regular widths it is a split-view sidebar; above the classic bar it is a strip, as
  Music's mini player was.

### Opting out

`.ztronBackports(_ set: ZTronBackports)` restricts the backports, for teams that want SwiftUI's own availability
fallback instead. The default is `.all`. Members and what disabling each leaves:

| Member | Disabled, the release shows SwiftUI's fallback |
| --- | --- |
| `.sidebar` | iPadOS 15–17: the bottom bar, no sidebar; compact widths: no sidebar surrogate in the More screen |
| `.customization` | releases without a sidebar: the customization value is stored and applied to nothing |
| `.bottomAccessory` | iOS 15–18: no accessory |
| `.minimizeBehavior` | iOS 15–18: the bar never moves |
| `.searchActivation` | iOS 15–18: selecting the search tab shows its page without focusing the field |
| `.prominentRole` | iOS 15–26: a regular tab |

## The surfaces a backport uses

| Release × width | Chrome Apple gives | Sidebar surrogate | Customization surface | Accessory surface |
| --- | --- | --- | --- | --- |
| iPhone 15–18, iPad compact 15–18 | classic bottom bar, More screen | the More screen (**B**: UIKit's More list) | the Configure screen (**B**: `UITabBarController`'s More › Edit) | strip above the bar (**S**, after Music's mini player) |
| iPadOS 15–17 regular | classic inline bottom bar | split-view sidebar (**B**: `UISplitViewController` + `.sidebar` list) | sidebar edit mode (**B**: `List` edit mode) | strip above the bar (**S**) |
| iPadOS 18 regular | top bar, sidebar (N) | native | native | strip at the bottom edge (**S**) |
| iPhone 26–27 | glass bar, More screen (N) | the More screen (**B**) | the Configure screen (**B**, if UIKit still offers it on that release; else the 18 layout at the release's row metrics) | native |
| iPad compact 26–27 | glass bar | the More screen (**B**) | as iPhone | native |
| iPadOS 26–27 regular | glass top bar, sidebar (N) | native | native | native |

The iPhone has no sidebar on any release, so sidebar-related API on a compact bar is always a backport, even on
iOS 27: "the More screen is the compact sidebar" is the single rule that gives it a home.

## Inventory and mapping

Columns: the SwiftUI entry point and the release that introduced it, the ZTron spelling, what each generation shows
(class in bold, then the rendition), the state of the package today. "Compact" means an iPhone or an iPad in a
compact width on any release.

### The container

| SwiftUI (since) | ZTron | iOS / iPadOS 15–17 | 18 | 26 | 27 | Today |
| --- | --- | --- | --- | --- | --- | --- |
| `TabView(selection:content:)` with `Tab` content (18) | `ZTronTabView(selection:content:)` | **B** the `Tab` API on the classic bar | **N** | **N** | **N** | done |
| `TabView(content:)` (13) | `ZTronTabView(content:)` | **N** | **N** | **N** | **N** | done |
| `TabContentBuilder` (18): `Tab`, `TabSection`, `ForEach`, `if`, `if-else`, `switch`, `if #available` | `ZTronTabContentBuilder` | **N** | **N** | **N** | **N** | `buildLimitedAvailability` to add |
| `.tabViewStyle(.automatic)` (13) | `.ztronTabViewStyle(.automatic)` | **N** | **N** | **N** | **N** | done |
| `.tabViewStyle(.sidebarAdaptable)` (18) | `.ztronTabViewStyle(.sidebarAdaptable)` | iPad regular: **B** split-view sidebar (design B1); compact: **B** the More screen as sidebar (B2) | **N** iPad; compact **B** (B2) | **N** / **B** | **N** / **B** | iPad 18+ done; B1, B2 to do |
| `.tabViewStyle(.tabBarOnly)` (18) | `.ztronTabViewStyle(.tabBarOnly)` | **N** | **N** | **N** | **N** | done |
| `.tabViewStyle(.page)`, `.page(indexDisplayMode:)`, `.indexViewStyle(.page(backgroundDisplayMode:))` (14) | `.ztronTabViewStyle(.page)`, `.page(indexDisplayMode:)`, `.ztronIndexViewStyle(.page(backgroundDisplayMode:))` | **N** paging container with page dots (B10) | **N** | **N** | **N** | to do |
| `.defaultAdaptableTabBarPlacement(_:)` (18) | `.ztronDefaultAdaptableTabBarPlacement(_:)` | iPad: **B** `.sidebar` starts with the split sidebar, `.tabBar` with the bar (B1); compact: inert (no sidebar to start in, as on 18+) | **N** | **N** | **N** | 18+ done |
| `.tabViewCustomization(_:)` (18), `TabViewCustomization` | `.ztronTabViewCustomization(_:)`, `ZTronTabViewCustomization` | iPad: **B** sidebar edit mode; compact: **B** Configure screen (B3) | **N** iPad; compact **B** | **N** / **B** | **N** / **B** | to do |
| `.tabViewSidebarHeader { }` (18) | `.ztronTabViewSidebarHeader { }` | iPad: **B** above the split sidebar's rows; compact: **B** header of the More list (B2) | **N** / **B** | **N** / **B** | **N** / **B** | to do |
| `.tabViewSidebarFooter { }` (18) | `.ztronTabViewSidebarFooter { }` | **B** below the rows / footer of the More list | **N** / **B** | **N** / **B** | **N** / **B** | to do |
| `.tabViewSidebarBottomBar { }` (18) | `.ztronTabViewSidebarBottomBar { }` | **B** pinned at the sidebar's bottom / a bottom toolbar of the More screen | **N** / **B** | **N** / **B** | **N** / **B** | to do |
| `.tabBarMinimizeBehavior(_:)` (26), `TabBarMinimizeBehavior` | `.ztronTabBarMinimizeBehavior(_:)`, `ZTronTabBarMinimizeBehavior` | **S** the classic bottom bar slides off the edge on scroll (B5); iPad top bar: none, as on 26 | **S** / none | **N** | **N** | to do |
| `.tabViewBottomAccessory { }` (26), `\.tabViewBottomAccessoryPlacement` | `.ztronTabViewBottomAccessory { }`, `\.ztronTabViewBottomAccessoryPlacement` | **S** strip above the bottom bar, placement `.expanded` (B4) | **S** iPhone: strip above the bar; iPad: strip at the bottom edge | **N** | **N** | to do |
| `.tabViewSearchActivation(_:)` (26), `TabViewSearchActivation` | `.ztronTabViewSearchActivation(_:)`, `ZTronTabViewSearchActivation` | **B** selecting the search tab focuses the page's search field (B6) | **B** | **N** | **N** | to do |
| `.toolbar(.hidden, for: .tabBar)` on a page or a pushed view (16) | `.ztronTabBarVisibility(_:)` from any page | **N** (16+); iOS 15: **B** the `hidesBottomBarWhenPushed` slide | **N** | **N** | **N** | view-level done; per-page preference to do (B11) |
| `.toolbarBackground(_ visibility:for: .tabBar)` (16) | `.ztronTabBarBackground(_:)` | **N** | **N** | **N** ignored, as SwiftUI ignores it on glass | **N** ignored | done |
| `.toolbarBackground(_ style: some ShapeStyle, for: .tabBar)` (16) | `.ztronTabBarBackground(_ style:)` | **N** | **N** | **N** ignored | **N** ignored | to do |
| `.toolbarColorScheme(_:for: .tabBar)` (16) | `.ztronTabBarColorScheme(_:)` | **N** | **N** | **N** | **N** | to do |
| `.tint(_:)` (15) | SwiftUI's `.tint`, read from the environment | **N** | **N** | **N** | **N** | done |
| Other toolbar placements, `toolbarTitleDisplayMode`, navigation chrome | not ZTron's | – | – | – | – | out of scope |

### A tab

| SwiftUI (since) | ZTron | 15–17 | 18 | 26 | 27 | Today |
| --- | --- | --- | --- | --- | --- | --- |
| `Tab(_:systemImage:value:content:)`, `(_:image:…)`, `(_:image: Image, …)`, `LocalizedStringKey` or `StringProtocol` titles (18) | `ZTronTab(…)`, the same six | **B** | **N** | **N** | **N** | done |
| `Tab(_:systemImage:value:role:content:)` (18) | same | **B** | **N** | **N** | **N** | done |
| `Tab(value:role:content:)`, `TabRole.search` (18) | `ZTronTab(value:role:content:)`, `ZTronTabRole.search` | **B** trailing "Search" item, pinned | **N** | **N** glass bubble | **N** inside the capsule | done |
| `Tab(value:content:)`, no title or image (18) | `ZTronTab(value:content:)` | **B** an empty item of full slot width | **N** | **N** | **N** | to do |
| `TabRole.prominent` (27) | `ZTronTabRole.prominent` | **S** pinned trailing item (B7) | **S** | **S** in the 26 search bubble's geometry | **N** | fallback today; B7 to do |
| `.badge(_: Int)`, `.badge(_: Text?)`, `.badge(_: LocalizedStringKey)`, `.badge(_: StringProtocol)` (15 / 18) | the same four | **N** | **N** | **N** | **N** | done |
| `.hidden(_:)` (18) | `.hidden(_:)` | **B** absent from the bar, the More list and the sidebar; its page stays alive if visited | **N** | **N** | **N** | to do |
| `.customizationID(_:)` (18) | `.customizationID(_:)` | **B** the key under which the Configure screen or the sidebar edit mode stores the tab (B3) | **N** | **N** | **N** | to do |
| `.customizationBehavior(_:for:)` (18), `TabCustomizationBehavior` `.automatic` `.reorderable` `.disabled` | `.customizationBehavior(_:for:)`, `ZTronTabCustomizationBehavior` | **B** `.disabled` for `.tabBar`: fixed in the Configure screen; `.reorderable`: movable, never hideable (B3) | **N** | **N** | **N** | to do |
| `.defaultVisibility(_:for:)` (18) | `.defaultVisibility(_:for:)` | **B** `.hidden` for `.tabBar`: starts behind More (compact) or in the sidebar only (iPad); `.hidden` for `.sidebar`: absent from the More list or sidebar (B8) | **N** | **N** | **N** | to do |
| `.tabPlacement(_:)` (18), `TabPlacement` `.automatic` `.pinned` `.sidebarOnly` | `.tabPlacement(_:)`, `ZTronTabPlacement` | **B** `.pinned`: trailing, exempt from overflow; `.sidebarOnly`: behind More (compact) or sidebar only (iPad) (B8) | **N** | **N** | **N** | to do |
| `.swipeActions(edge:allowsFullSwipe:content:)` (18) | `.swipeActions(…)` | **B** on the tab's row in the More list and the split sidebar (`List.swipeActions`, iOS 15) | **N** sidebar; compact **B** | **N** / **B** | **N** / **B** | to do |
| `.accessibilityLabel`, `.accessibilityHint`, `.accessibilityValue`, `.accessibilityIdentifier`, `.accessibilityInputLabels` (18) | the same | **N** | **N** | **N** | **N** | to do (label and value come from the title and badge today) |
| `.springLoadingBehavior(_:)` (18) | `.springLoadingBehavior(_:)` | **B** a drag hovering an item 0.6 s selects it, as `UISpringLoadedInteraction` on `UITabBar` (B9) | **N** | **N** | **N** | to do |
| `.dropDestination(for:action:)` (18) | `.dropDestination(for:action:)` (`Transferable`, iOS 16+) and `.onDrop(of:isTargeted:perform:)` (`UTType`, iOS 15) (B9) | **B** | **N** | **N** | **N** | to do |
| `.popover`, `.sheet` and other presentation modifiers | apply them to the page content | – | – | – | – | by construction |

### A section

| SwiftUI (since) | ZTron | 15–17 | 18 | 26 | 27 | Today |
| --- | --- | --- | --- | --- | --- | --- |
| `TabSection(_:content:)` with a key or string title (18) | `ZTronTabSection(_:content:)` | iPad: **B** a collapsible header in the split sidebar; compact: **N**-style flattening in the bar and the More list | **N** | **N** | **N** | done |
| `TabSection(content:header:)` with a header view (18) | `ZTronTabSection(content:header:)` | iPad: **B** the view as the sidebar header row; compact: **B** the view as a section header in the More list (B2) | **N** / **B** | **N** / **B** | **N** / **B** | to do |
| `.sectionActions { }` (18) | `.sectionActions { }` | **B** trailing controls of the section header in the split sidebar / the More list (B2) | **N** / **B** | **N** / **B** | **N** / **B** | to do |
| `.hidden(_:)`, `.customizationID(_:)`, `.defaultVisibility(_:for:)`, `.tabPlacement(_:)` on a section (18) | the same | as for a tab, applied to all its tabs | **N** | **N** | **N** | to do |
| `.dropDestination(for:action:)` on a section (18) | `.dropDestination`, `.onDrop` | **B** on the header row | **N** | **N** | **N** | to do |

### Legacy, pre-18 shape

| SwiftUI (since) | ZTron | Decision |
| --- | --- | --- |
| `View.tabItem { Label }` + `.tag(_:)` inside `TabView { }` (13) | not offered | Not an availability question: the `Tab` API is available at iOS 15 through ZTron, so a port replaces `.tabItem`/`.tag` with `ZTronTab`. Supporting both shapes would need a second builder over plain `View`s and a second way to read titles, for no visual gain. The README carries the one-line migration. |
| `.badge(_:)` on the page view (15) | `.badge(_:)` on `ZTronTab` | Same move. |

### Environment and state inside a page

| SwiftUI | ZTron | Notes |
| --- | --- | --- |
| none | `\.ztronTabIsSelected` | ZTron extra; kept. |
| `\.tabViewBottomAccessoryPlacement` (26) | `\.ztronTabViewBottomAccessoryPlacement` | `nil` without an accessory; `.expanded` or `.inline` with one. The classic strip always reports `.expanded`. |
| none | `\.ztronSidebarIsPresented: Binding<Bool>?` | `nil` where the view has no sidebar; otherwise the sidebar's presentation, for `ZTronSidebarToggle` and for apps that place the toggle themselves (B1). |
| `\.horizontalSizeClass` drives the layout | read by ZTron | plus the ZTron-only `.ztronTabBarPlacement`, `.ztronTabBarIdiom`, `.ztronTabBarGeneration` overrides, kept as testing hooks. |

## Backport designs

### B1. The sidebar on iPadOS 15–17 (`sidebarAdaptable`, `defaultAdaptableTabBarPlacement`)

Reference: `UISplitViewController` in `.doubleColumn` style with a `.sidebar` list, the layout Apple's own apps used
on iPadOS 14–17 (Music, Photos, News), hosted by the demo's native engine for measurement.

- **Two states**, as on iPadOS 18: *sidebar* and *bar*. `defaultAdaptableTabBarPlacement` picks the initial one
  (`.automatic`: sidebar when the container is wider than 1024 pt, bar otherwise; the rule the sidebar already uses).
- **Sidebar state.** In containers wider than 1024 pt the sidebar is a 320 pt column beside the content (the split
  view's tile mode), the bottom bar is absent and the content takes the remaining width. In narrower containers the
  sidebar overlays the content with the scrim the iPadOS 18 sidebar uses, over the bottom bar.
- **Rows.** The iPadOS 18 sidebar's metrics are those of the `.sidebar` list style of iPadOS 14–17 (320 pt, 16 pt
  insets, radius-10 selection, 10 pt section gaps, disclosure chevrons), so the panel is the existing iPadOS 18 sidebar
  with the release's material instead of iPadOS 18's; the demo measures the `.sidebar` list on 15.x and 17.x to confirm
  the row metrics and fixes any difference in `ZTronTabSidebar`'s classic branch.
- **Toggle.** The split view's display-mode button (`sidebar.leading`, tinted) at the position `UISplitViewController`
  gives it in the secondary column's navigation bar, drawn by ZTron as an overlay at the top-leading corner of the
  content below the status bar. Apps whose pages have their own navigation bars hide it with
  `.ztronSidebarToggleVisibility(.hidden)` and place `ZTronSidebarToggle()` in their own toolbar; the toggle reads
  `\.ztronSidebarIsPresented`. Hiding the sidebar shows the bottom bar (bar state); the toggle stays to bring it back.
- **Sections** render as the collapsible headers the sidebar already draws. The header, footer and bottom-bar views of
  `ztronTabViewSidebarHeader`, `…Footer`, `…BottomBar` go above the rows, below them, and pinned to the panel's bottom
  edge above the safe area.
- **Selection** from a row selects the tab and, in overlay mode, dismisses the sidebar, as on 18.

### B2. The More screen as the compact sidebar

Reference: UIKit's More list (already measured for the overflow case) and the `.insetGrouped` list headers of the
release.

- **What goes behind More.** Besides the overflow of a bar with more than five items (eight on the iPad bottom bar),
  the More list holds every tab that is `.tabPlacement(.sidebarOnly)`, `.defaultVisibility(.hidden, for: .tabBar)`
  (until the user restores it), or moved off the bar in the Configure screen. The More item appears as soon as the
  list is non-empty, even with two tabs on the bar. A tab `.hidden(true)` or `.defaultVisibility(.hidden, for:
  .sidebar)` is not listed.
- **Header and footer.** `ztronTabViewSidebarHeader` is the list's header view (above the first row, after the
  navigation bar), `ztronTabViewSidebarFooter` its footer; `ztronTabViewSidebarBottomBar` is a toolbar pinned to the
  More screen's bottom edge, above the tab bar, in the release's bar material.
- **Sections.** iOS 18+ flattens sections in compact widths and ZTron keeps that. A section that carries something
  only a header can show, a `header:` view or `sectionActions`, is drawn as a group in the More list with that header
  (the release's grouped-list section header: the view, or the title in the release's header font, with the actions
  as trailing borderless buttons in the header's row). Plain titled sections stay flattened.
- **Swipe actions** of a tab apply to its More row with `List.swipeActions`.
- **Accessibility.** The list's rows keep their titles and badges as values, as today.

### B3. Customization everywhere

The value type exists on every release; each surface edits it in its own idiom.

- **`ZTronTabViewCustomization`**: a `struct` holding the tab order (by `customizationID`), the hidden set, the
  section order and the collapsed sections; `Codable`, `RawRepresentable` as a JSON `String`, so `@AppStorage("tabs")
  var tabs = ZTronTabViewCustomization()` works like Apple's; `resetTabOrder()`, `resetVisibility()`,
  `resetSectionOrder()`; `init(_ native: TabViewCustomization)` under `#available(iOS 18, *)` for apps that already hold
  one. Tabs without a `customizationID` are never moved or hidden by the user, as in SwiftUI.
- **iPadOS 18+, native.** The sidebar's own editing (drag to reorder, hide and show, drag onto the top bar), measured
  against the native engine as the bars were.
- **iPadOS 15–17, split sidebar.** An "Edit" button at the panel's top trailing corner (the navigation bar position
  `UISplitViewController`'s primary column gives it) toggles `List` edit mode: reorder grips at the trailing edge for
  `.reorderable` and `.automatic` tabs, a leading checkmark circle toggling visibility for `.automatic` tabs; `.disabled`
  tabs show no controls. Sections reorder as blocks.
- **Compact, every release: the Configure screen.** Reference: `UITabBarController`'s More › Edit screen (title
  "Configure", "Drag the icons to organize tabs." below the navigation bar, every customisable tab as an item in a grid
  on the system background, and a copy of the bar at the bottom whose slots accept drops; "Done" top trailing), hosted
  by the demo's native engine with `customizableViewControllers` and measured on each runtime that still offers it. On
  a runtime where UIKit no longer shows it, the iOS 18 measurements are used with that release's list row heights and
  glass bar. Dropping an item on a bar slot swaps it with the slot's tab, which goes to the list; `.disabled` items are
  dimmed and fixed; the search and prominent roles and `.pinned` tabs are fixed in their slots. Order within the More
  list follows the configuration. The Edit button appears in the More list's navigation bar only when a
  `ztronTabViewCustomization` binding is set and at least one tab has a `customizationID`.
- **Persistence across an upgrade.** The same value drives all three surfaces: a user who arranged tabs in the
  Configure screen on iOS 18 sees that order in the sidebar after moving to iPadOS 26.

### B4. The bottom accessory before iOS 26

Reference for the classic strip: none in SwiftUI; the pattern is Music's mini player of iOS 15–18, and the metrics are
fixed here.

- **Classic bottom bars (iPhone 15–18, iPad bottom bar 15–17).** A full-width strip directly above the bar, in the
  bar's material with the bar's hairline above it and no hairline between strip and bar (the bar's own top hairline is
  dropped while the strip shows, so the two read as one surface, as Music's did). Height: the content's intrinsic
  height clamped to 44–64 pt; horizontal content insets 16 pt. The page's safe area grows by the strip's height.
- **iPadOS 18 (top bar).** The same strip at the bottom edge of the content over the safe area, since the bar is on
  top; height and material as above.
- **Minimised bar (B5).** When the classic bar slides away, the strip follows it down to the edge and stays visible;
  `\.ztronTabViewBottomAccessoryPlacement` keeps `.expanded`, because the strip keeps its width.
- **iOS 26+**: native, including `.inline` beside the minimised capsule.

### B5. Minimize on scroll before iOS 26

Reference: none in SwiftUI; the bar's own measured geometry and `hidesBarsOnSwipe`'s motion, fixed here.

- `.onScrollDown` slides the classic bottom bar off the bottom edge once the tracked scroll view has moved 44 pt
  downward, and back as soon as it moves upward; `.onScrollUp` mirrors it; `.never` keeps the bar; `.automatic` is
  `.never` on classic bars, as it is on iOS 26 iPads. The motion is a 0.25 s ease-out, the page's bottom safe area
  shrinks with the bar so content can use the space, and a tap in the uncovered area does not bring the bar back
  (scrolling does), as in Safari of iOS 15.
- **iPad top bars** (18 and 26+) do not minimise, as on iPadOS 26.
- **Scroll tracking.** ZTron is not the host of the page's scroll view on any release, so iOS 26's native behaviour and
  this backport share one mechanism: a page tells the bar how it scrolls. On iOS 18+ `.ztronTracksScrolling()` on any
  `ScrollView` or `List` uses `onScrollGeometryChange`. On iOS 15–17 a `ScrollView` cannot be observed from outside, so
  `ZTronScrollView` (the same initialisers as `ScrollView`) reports its offset through a preference from inside;
  `.ztronTracksScrolling()` on a plain `ScrollView` is a documented no-op there and a `List` cannot be tracked at
  15–17. Without a tracked scroll view the bar stays put, which is the `.never` state, not an error.

### B6. Search activation before iOS 26

Reference: iOS 26's behaviour (selecting the search tab focuses the page's search field) reproduced with what each
release offers.

- The host publishes `\.ztronSearchActivation`, a token incremented when the search tab is selected while
  `.ztronTabViewSearchActivation(.searchTabSelection)` is set (or `.automatic` on iOS 26+, where that is Apple's
  default).
- `.ztronSearchActivationTarget()` on any `TextField` focuses it when the token changes: a `ViewModifier` owning a
  `@FocusState` (iOS 15) and applying `.focused`. No reference type is needed.
- `.ztronSearchable(text:prompt:)` on the page reproduces `.searchable` and reacts to the token: on iOS 17+ it is
  `.searchable(text:isPresented:prompt:)`; on iOS 15–16, where `.searchable` cannot be presented programmatically, it
  draws ZTron's own field (the navigation-bar search field of the release: 36 pt, radius 10, tertiary fill,
  `magnifyingglass`, "Search" placeholder, measured with the native engine) at the top of the page and focuses it.

### B7. The prominent role before iOS 27

- **iOS 26**: the tab takes the search bubble's geometry (the separate trailing glass circle, measured for the search
  tab on 26). With both roles present the bar adopts the 27 arrangement, search inside the capsule and the prominent
  tab in the bubble, since that is Apple's own resolution of the two.
- **Classic bars**: the tab is a regular item pinned at the trailing end and exempt from overflow (**S**); the classic
  bar has no emphasised-item idiom to copy, so the role shows as position and accessibility (`.isSelected` as usual,
  plus an "emphasised" hint), not as a different drawing.

### B8. Placement and visibility on every bar

Applies `tabPlacement`, `defaultVisibility`, `hidden` and the customization's hidden set to the descriptor list before
layout, in a pure-Foundation `ZTronTabArrangement` model (unit-tested):

| Input | Compact bar | iPadOS 15–17 regular (B1) | iPadOS 18+ regular |
| --- | --- | --- | --- |
| `.pinned` | trailing, never behind More | trailing in the bar; listed in the sidebar | **N** trailing in the top bar |
| `.sidebarOnly` | More list only | sidebar only | **N** sidebar only |
| `.defaultVisibility(.hidden, for: .tabBar)` | More list until restored | sidebar only until restored | **N** |
| `.defaultVisibility(.hidden, for: .sidebar)` | not in the More list (bar only) | not in the sidebar | **N** |
| `.hidden(true)` | absent everywhere; reachable only through the binding, as in SwiftUI | absent | **N** absent |
| a section with placement or visibility | applied to each of its tabs | applied to the section | **N** |

The search and prominent roles count as `.pinned`.

### B9. Drops and spring loading on tab items

- `.dropDestination(for: T.self, action:)` is `Transferable`-based and declared `@available(iOS 16, *)`; apps with an
  iOS 15 floor use `.onDrop(of: [UTType], isTargeted:perform:)` (`NSItemProvider`, Foundation), which the bar supports
  on every release. Both apply to the tab's item in the bar, its More row and its sidebar row.
- `.springLoadingBehavior(.enabled)` selects the tab when a drag hovers its item for 0.6 s (the `UISpringLoadedInteraction`
  timing); `.disabled` leaves it; `.automatic` enables it on tabs that have a drop destination.

### B10. The page style

`.page` is part of `TabView` and exists natively on every release ZTron targets, so this is native parity, not a
backport: `.ztronTabViewStyle(.page)` and `.page(indexDisplayMode:)` render the pages in a horizontal paging container
with the page control (`UIPageControl`'s dots, measured with the native engine: 7 pt dots, 9 pt apart, current dot in
the label colour, others at 30 %, on the optional 24 pt capsule of `.page(backgroundDisplayMode: .always)`). Paging
uses `scrollTargetBehavior(.paging)` on iOS 17+ and a drag-driven offset with the system's deceleration on 15–16.
`ZTronTab` labels and badges are ignored in this style, as `TabView` ignores `tabItem` there.

### B11. Per-page bar control

- `.ztronTabBarVisibility(.hidden)` inside a page (or a view pushed from it) hides the bar for as long as that view is
  on screen, travelling up as a preference: UIKit's `hidesBottomBarWhenPushed`, SwiftUI's `.toolbar(.hidden, for:
  .tabBar)` of iOS 16. The classic bar slides off with the push; the glass bar fades, as on 26. Available at iOS 15.
- `.ztronTabBarColorScheme(_:)` forces the bar's scheme (classic material and glass alike) from any page.
- `.ztronTabBarBackground(_ style:)` paints a `ShapeStyle` under the classic bar's hairline; glass bars ignore it, as
  SwiftUI does.

## Behaviour per generation when the full API is used

With every backport on, a caller using the complete iOS 27 API sees:

| Feature | iPhone 15–18 | iPadOS 15–17 | iPadOS 18 | iPhone 26–27 | iPadOS 26–27 |
| --- | --- | --- | --- | --- | --- |
| `.sidebarAdaptable`, sidebar header, footer, bottom bar, section views and actions | More screen with header, footer, bottom toolbar, grouped sections | split-view sidebar with all of them | native sidebar | More screen as on 15–18 | native |
| Customization | Configure screen | sidebar edit mode | native | Configure screen | native |
| `.hidden`, `.defaultVisibility`, `.tabPlacement` | bar and More list | bar and sidebar | native | bar and More list | native |
| Bottom accessory | strip above the bar | strip above the bar | strip at the bottom edge | native | native |
| Minimize on scroll | bar slides away | bar slides away | none (as 26 iPads) | native | native (none) |
| Search activation | field focused | field focused | field focused | native | native |
| `TabRole.prominent` | pinned trailing item | pinned trailing item | pinned trailing cell | 26: bubble; 27: native | 26: bubble; 27: native |
| `.page` style | native | native | native | native | native |
| Drops and spring loading | on items and rows | on items and rows | native | native | native |

## Implementation notes

- **Where each value travels.** Container-level settings stay environment values, so they can be set on the view or
  above it. Requests that must reach the bar from *inside* a page (per-page visibility, scroll offsets, the search
  field's presence) travel upward as `PreferenceKey`s, the pattern the bars already use for anchors. Values the host
  hands to pages (the accessory placement, the search token, the sidebar binding) go down the environment. No
  `ObservableObject`, no classes: the bans hold.
- **Descriptor.** `hidden`, `customizationID`, `customizationBehavior`, `defaultVisibility`, `tabPlacement`,
  `swipeActions`, drop handlers, spring loading and the accessibility strings join `ZTronTabDescriptor`.
  `ZTronTabArrangement` (Foundation only) turns descriptors plus customization into the bar items, the More list and
  the sidebar rows, and is unit-tested like the overflow policy.
- **Native references in the demo.** The native engine gains hosts for the UIKit references: `UISplitViewController`
  with a `.sidebar` list (`-ZTNativeHost split`), `UITabBarController` with `customizableViewControllers`
  (`-ZTNativeHost uikitTabs`, for the Configure screen), `UIPageControl` (`-ZTNativeHost pages`), and the search field
  (`-ZTNativeHost search`). New scenarios: `-ZTCustomize 1`, `-ZTAccessory 1`, `-ZTMinimize down|up|never`,
  `-ZTSidebarHeader 1`, `-ZTHidden i,j`, `-ZTPinned i`, `-ZTSidebarOnly i`, `-ZTProminent i`, `-ZTPage 1`,
  `-ZTSearchActivation 1`. Spec-fixed backports (**S**) are checked for self-consistency across releases with the same
  diff tooling, native and backport captures side by side in `docs/parity`.
- **Availability bridges.** All new enums are ZTron's own and compile at iOS 15. Where a SwiftUI type of the same role
  exists from iOS 18 or 26, a one-line `init(_ native:)` under `#available` converts it.
- **Scroll tracking** is the one place a page must cooperate (`ZTronScrollView` or `.ztronTracksScrolling()`), and it is
  needed for native parity on iOS 26 as much as for the classic backport, since ZTron never hosts the page's scroll
  view.

## Delivery order

1. Tab metadata every bar can show, with `ZTronTabArrangement`: `hidden`, `tabPlacement`, `defaultVisibility`,
   accessibility strings, `ZTronTab(value:content:)`, `buildLimitedAvailability`; the More list as the compact home
   of off-bar tabs (B8, the first half of B2). Unit tests on the arrangement.
2. Per-page bar control: visibility as a preference, colour scheme, background style (B11).
3. Sidebar surfaces: header, footer, bottom bar, section header views, section actions, swipe actions on iPadOS 18+
   (native, measured), then in the More list (B2) and the iPadOS 15–17 split sidebar with `ZTronSidebarToggle` (B1).
4. Customization: the value type, the binding, the native iPadOS 18+ editing, the split sidebar's edit mode, the
   Configure screen (B3).
5. iOS 26 behaviours and their classic renditions: scroll tracking, minimize (B5), bottom accessory (B4), search
   activation (B6), prominent role (B7).
6. Drops and spring loading (B9); the page style (B10).

Each step adds its rows to the README's modifier table and to `Tests/ZTronTabViewTests`, and the parity sweep gains
its scenarios so the native engine stays the reference wherever one exists.

## Not planned

- The pre-18 `.tabItem`/`.tag` shape (see "Legacy"): an API-shape decision, not an availability one.
- macOS, tvOS, watchOS and visionOS styles (`.grouped`, the watch's vertical pages): the package is `#if os(iOS)`.
