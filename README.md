# ZTronTabView

`ZTronTabView` is a pure-SwiftUI reproduction of SwiftUI's own `TabView`, pixel-measured against the native bar on
every iOS and iPadOS release from 15 to 27. It draws the bar itself, so it looks and behaves like the system one
while staying a plain SwiftUI view you can host, restyle and test like any other.

- iOS 15: deployment floor. Swift 6 language mode, iPhone and iPad.
- No UIKit, no `ObservableObject`, no Combine, no classes, no `AnyView`: state is `@State` / `@Binding` /
  `@Environment` / preference keys only (`Scripts/check-bans.sh` enforces it; CI runs it).

## Usage

```swift
import ZTronTabView

struct Root: View {
    @State private var tab = Tab.home

    var body: some View {
        ZTronTabView(selection: $tab) {
            ZTronTab("Home", systemImage: "house", value: .home) { HomeScreen() }
            ZTronTab("Library", systemImage: "books.vertical", value: .library) { LibraryScreen() }
                .badge(3)
            ZTronTabSection("Media") {
                ZTronTab("Photos", systemImage: "photo", value: .photos) { PhotosScreen() }
                ZTronTab("Music", systemImage: "music.note", value: .music) { MusicScreen() }
            }
            ZTronTab(value: .search, role: .search) { SearchScreen() }
        }
        .ztronTabViewStyle(.sidebarAdaptable)
    }
}
```

`ZTronTabView(selection:content:)` mirrors `TabView(selection:content:)`: the builder accepts `ZTronTab`,
`ZTronTabSection`, `ZTronTabForEach`, `if` / `if-else`. Without a `selection` binding the view keeps its own.
`ZTronTab` takes a title (`LocalizedStringKey` or `String`), a system image, an asset image name or an `Image`, a
selection `value`, an optional `role` (`.search`) and the page content; `.badge(_:)` accepts an `Int`, a `Text?`,
a `LocalizedStringKey` or a `String` with `TabView`'s semantics (`0` and `nil` remove the badge).

Modifiers (all environment-based, apply them to the `ZTronTabView` or above it):

| Modifier | Values | Effect |
| --- | --- | --- |
| `ztronTabViewStyle` | `.automatic`, `.sidebarAdaptable`, `.tabBarOnly` | iPad: whether a sidebar toggle is offered |
| `ztronTabBarPlacement` | `.automatic`, `.bottom`, `.top` | Forces the bar's edge (iPad: top bar vs. bottom bar) |
| `ztronTabBarVisibility` | `.automatic`, `.visible`, `.hidden` | Hides the chrome (pages keep their layout) |
| `ztronTabBarBackground` | `.automatic`, `.visible`, `.hidden` | Classic bars only: `.visible` draws the material and hairline UIKit shows under scrolling content; `.automatic` draws nothing (the scroll-edge look); glass bars ignore it |
| `ztronDefaultAdaptableTabBarPlacement` | `.automatic`, `.sidebar`, `.tabBar` | iPad, `.sidebarAdaptable`: start with the sidebar or the bar (like `defaultAdaptableTabBarPlacement`) |
| `ztronTabBarGeneration` | `nil`, `.classic`, `.glass26`, `.glass27` | Previews another release's chrome on the current one |
| `ztronTabBarIdiom` | `.automatic`, `.phone`, `.pad` | Previews the other device family's metrics |

Inside a page, `@Environment(\.ztronTabIsSelected)` tells whether the page is the one on screen.

The full mapping of SwiftUI's `TabView` API to ZTron's is in [docs/API-parity.md](docs/API-parity.md). On a release
that predates an entry point, ZTron backports it in that release's own idiom (the More screen as the compact sidebar, a
split-view sidebar on iPadOS 15–17, a strip above the classic bar for the bottom accessory) instead of dropping it.

## What is reproduced

Everything is measured from UIKit's live view hierarchy (frames, fonts, colours, effects) through the demo's dump
instrument and then pixel-compared, per release and device; the numbers live in the `TabView/Model` tables and in
the chrome views' doc comments, with the unit tests pinning the measured layouts.

iPhone, iOS 26 and later (Liquid Glass): the floating capsule with 86 pt item strides, the 94 pt items that compress
toward 74 (iOS 26) / 54 (iOS 27) as the width shrinks, the two-layer rendering (plain layer, tinted semibold layer
under the selection platter), the sliding selection, iOS 26's separate search bubble, iOS 27's pinned search item,
landscape's inline (icon beside label) capsule, badges 5 pt into the icon, dark mode colours, and the 62 pt
content inset. Six or more tabs put the rest behind a "More" item whose list and pushed pages match the system
ones (52 pt rows, 80 % tinted symbols, tertiary chevrons, 1 pt separators).

iPhone, iOS 15 to 18 (classic bar): the 49 pt bar (32 pt inline in landscape), UIKit's rounded item slots, 10 pt
medium labels at 35.33 pt, the icon centre at 18.5 pt, the bar material and hairline that appear only when
content scrolls under the bar, unselected grey `(146,146,146)`, 18 pt badges (14 pt inline) with their positions,
the "More" list with 44 pt rows and hairline separators.

iPad, iPadOS 26 and later: the 44 pt text-cell top bar centred under the status bar (17 pt medium titles plus
16 pt padding, no spacing, platter under the selected cell), paging through chevron buttons when the cells exceed
5/8 of the width or 600 pt, the pinned search cell, sections as single cells, the 20 pt content gap, badges 15.5 pt
into the cell. `.sidebarAdaptable` adds the 56 pt toggle and the 280 pt sidebar (glass under a blue-grey wash,
measured over white, grey and black pages): over the content with a 20 % scrim (48 % in dark mode) in portrait,
beside it (and shown by default) when the container is wider than 1024 pt, with 44 pt rows, capsule selection,
collapsible sections and, in its own bar, the toggle showing the tab bar's glyph. While the sidebar shows, the bar
and its content inset are gone, as in UIKit. Compact widths (Split View, Slide Over) use the iPhone bar with the
iPad's compact metrics (10 pt edges, 78 pt strides past three items, the 2x icon and label positions).

iPad, iPadOS 18: the floating 40.5 pt pill 5 pt under the status bar (thin material tinted 6 %), 32.5 pt cells
with a shadowed white platter (36 % grey in dark mode), the same widths and paging as the glass bar, badges in
UIKit's classic red, the 18.5 pt content gap; `.sidebarAdaptable` opens a 320 pt system-material sidebar over the
content (never beside it on iPadOS 18) with 44 pt rows on a shadowed rounded platter, tinted symbols 22 pt in,
tinted section chevrons and a 64 pt navigation bar holding the toggle.

iPad, iPadOS 15 to 17: the 45 pt bottom bar with inline items (the stacked bar's 23 pt symbol in UIKit's wider
slot, 6 pt, 13 pt regular label 1 pt lower, centred 25 pt down), widths distributed as UIKit does (each button its content plus an equal share
of the spare width, 4 pt apart), up to eight items before "More", 18 pt badges 4 pt below the bar's top and 19 pt before the label. In
compact width every iPad release gets the 45 pt stacked bar whose items keep the iPhone's 49 pt positions.

Every OS version renders its own generation by default (`ZTronTabBarGeneration.current`), so an app built with a
newer SDK still gets the right chrome on an older system.

## Behaviour notes

- Pages are created on first visit and then kept alive (as `TabView` does); hidden pages are removed from hit
  testing and accessibility.
- "More" keeps the bar's More item highlighted while one of its tabs is showing, and tapping More again returns
  to the list; the pushed page's back button follows the system (chevron only on iOS 26, "< More" before).
- The selection binding is honoured in both directions; selecting a tab behind "More" programmatically pushes
  its page.
- Accessibility reads as UITabBar's: a "Tab Bar" container whose items are buttons with the tab's title, the
  selected trait and a badge as their value ("3 items"), page buttons and the sidebar toggle labelled, badges silent, hidden pages absent.
- Localizable strings ("More", "Search", "Tab Bar", "Toggle Sidebar", "Previous Page", "Next Page", "Sidebar",
  "1 item", "%lld items") ship in `Resources/en.lproj`.

## Package layout

- `Sources/ZTronTabView/TabView/API`: the public surface.
- `Sources/ZTronTabView/TabView/Model`: Foundation-only geometry tables, unit-tested on macOS (`swift test`).
- `Sources/ZTronTabView/TabView/Chrome`: the bars, sidebar, More screen, badges.
- `Sources/ZTronTabView/TabView/Host`: `ZTronTabView` and the resolution of which chrome applies.
- `Demo/`: the measurement app (native vs. ZTron scenarios through launch arguments, hierarchy dumps) and UI tests.
- `Scripts/`: `test.sh`, `build.sh`, `build-demo.sh`, `test-ui.sh`, `check-bans.sh`, and `parity/` for captures,
  dumps and pixel diffs. `CLAUDE.md` documents the measurement workflow.
