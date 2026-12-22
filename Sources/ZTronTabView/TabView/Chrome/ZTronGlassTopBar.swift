#if os(iOS)
import SwiftUI

/// The floating top bar of iPadOS in regular width: a capsule of text cells (17 pt) with a platter under the
/// selected one, pages reached through chevron buttons when the cells exceed 5/8 of the width (or 600 pt), an
/// optional leading sidebar toggle and an optional trailing search cell. Geometry: `ZTronGlassTopBarLayout`.
///
/// Two generations share the structure: Liquid Glass on iPadOS 26+ (44 pt capsule at the safe area's top, flat
/// black platter) and the translucent pill of iPadOS 18 (40.5 pt, 5 pt lower, thin material tinted 6 % navy, a
/// white shadowed platter in light mode and a 36 % grey one in dark mode, white selected and secondary unselected
/// titles in dark mode).
struct ZTronGlassTopBar<Selection: Hashable>: View {
    typealias Item = ZTronTabBarItem<Selection>

    /// Cells in order; a `TabSection` is one cell.
    let cells: [Item]
    let search: Item?
    let selectedID: Item.ID
    let generation: ZTronTabBarGeneration
    let showsSidebarToggle: Bool
    let containerWidth: CGFloat
    let onSelect: (Item) -> Void
    let onToggleSidebar: () -> Void

    @State private var cellWidths: [Item.ID: CGFloat] = [:]
    @State private var page = 0
    @Environment(\.colorScheme) private var colorScheme

    private typealias Layout = ZTronGlassTopBarLayout

    private var metrics: Layout.Metrics { generation.isGlass ? .glass : .classic }

    private var layout: Layout {
        let widths = cells.map { cellWidths[$0.id] ?? 100 }
        return Layout.compute(containerWidth: containerWidth, cellWidths: widths,
                              leadingWidth: showsSidebarToggle ? Layout.toggleWidth : 0,
                              trailingWidth: search == nil ? 0 : Layout.searchWidth)
    }

    var body: some View {
        let layout = layout
        let current = min(page, max(layout.pages.count - 1, 0))
        let indices = layout.pages.isEmpty ? [] : layout.pages[current]
        HStack(spacing: 0) {
            if current > 0 {
                pageButton(systemImage: "chevron.left", glyphAlignment: .leading) { page = current - 1 }
                    .accessibilityLabel(Text("Previous Page", bundle: .module))
            } else {
                Color.clear.frame(width: Layout.innerInset)
            }
            if showsSidebarToggle {
                sidebarToggle
            }
            ForEach(indices, id: \.self) { index in
                cell(cells[index])
            }
            if let search {
                searchCell(search)
            }
            if current < layout.pages.count - 1 {
                pageButton(systemImage: "chevron.right", glyphAlignment: .trailing) { page = current + 1 }
                    .accessibilityLabel(Text("Next Page", bundle: .module))
            } else {
                Color.clear.frame(width: Layout.innerInset)
            }
        }
        .padding(.vertical, Layout.innerInset)
        .frame(height: metrics.barHeight)
        .fixedSize()
        // The "Tab Bar" container goes on before the badges are overlaid: a `.contain` container exposes every
        // descendant element, hidden ones included, and the badges are hidden.
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text("Tab Bar", bundle: .module))
        .ztronGlassBadges(cells, rule: .topCell, style: generation.isGlass ? .compact : .classicTop)
        .modifier(ZTronTopBarPill(generation: generation))
        .background { measurementRow }
        .onChange(of: selectedID) { newValue in
            if let index = cells.firstIndex(where: { $0.id == newValue }) { page = layout.page(containing: index) }
        }
    }

    /// Lays every cell out once, invisibly, to learn its natural width for paging.
    private var measurementRow: some View {
        HStack(spacing: 0) {
            ForEach(cells) { item in
                cellLabel(item, emphasized: false)
                    .background {
                        GeometryReader { proxy in
                            Color.clear.preference(key: ZTronTopBarWidthsKey<Item.ID>.self, value: [item.id: proxy.size.width])
                        }
                    }
            }
        }
        .hidden()
        .onPreferenceChange(ZTronTopBarWidthsKey<Item.ID>.self) { cellWidths = $0 }
    }

    private func cell(_ item: Item) -> some View {
        let selected = item.id == selectedID
        return cellLabel(item, emphasized: selected)
            .background { if selected { platter } }
            .contentShape(Rectangle())
            .onTapGesture { onSelect(item) }
            .ztronTabItemAnchor(item.id)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(item.title)
            .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
            .modifier(ZTronTabBadgeValue(badge: item.badge))
    }

    /// The selected cell's background: a flat darkening on glass (the same reading as the bottom bar's lens,
    /// 252 → 232 light, 32 → 8 dark); on iPadOS 18 a white (light) or 36 % grey (dark) capsule with an 8 % shadow
    /// (radius 16, 2 pt down).
    @ViewBuilder private var platter: some View {
        if #available(iOS 26.0, *), generation.isGlass {
            Capsule().fill(Color.black.opacity(ZTronGlassLens.opacity(dark: colorScheme == .dark)))
        } else if generation.isGlass {
            Capsule().fill(Color.black.opacity(colorScheme == .dark ? 0.74 : 0.075))
        } else {
            Capsule()
                .fill(colorScheme == .dark ? Color(red: 120 / 255, green: 120 / 255, blue: 128 / 255).opacity(0.36) : Color.white)
                .shadow(color: Color.black.opacity(0.08), radius: 16, x: 0, y: 2)
        }
    }

    /// A text cell: its width comes from the medium-weight title; the semibold selected title overlays it.
    private func cellLabel(_ item: Item, emphasized: Bool) -> some View {
        item.title
            .font(.system(size: Layout.labelSize, weight: .medium))
            .lineLimit(1)
            .fixedSize()
            .hidden()
            .overlay {
                item.title
                    .font(.system(size: Layout.labelSize, weight: emphasized ? .semibold : .medium))
                    .lineLimit(1)
                    .fixedSize()
            }
            .padding(.horizontal, Layout.cellPadding)
            .frame(height: metrics.cellHeight)
            .modifier(ZTronTopBarForeground(generation: generation, emphasized: emphasized))
    }

    private func searchCell(_ item: Item) -> some View {
        let selected = item.id == selectedID
        return Image(systemName: "magnifyingglass")
            .font(.system(size: 17, weight: .medium))
            .modifier(ZTronTopBarForeground(generation: generation, emphasized: selected))
            .frame(width: Layout.searchWidth, height: metrics.cellHeight)
            .background { if selected { platter } }
            .contentShape(Rectangle())
            .onTapGesture { onSelect(item) }
            .accessibilityLabel(item.title)
            .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    /// A page button flush with the capsule's edge: UIKit's 36.5 pt button overhangs the neighbouring cell by 6 pt,
    /// so the slot is 30.5 pt wide with the 12.5 pt chevron 12 pt from the capsule's end.
    private func pageButton(systemImage: String, glyphAlignment: Alignment, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .semibold))
                .modifier(ZTronTopBarForeground(generation: generation, emphasized: false))
                .frame(width: 12.5)
                .padding(glyphAlignment == .leading ? .leading : .trailing, 12)
                .frame(width: Layout.pageButtonInset, height: metrics.cellHeight, alignment: glyphAlignment)
                .contentShape(Rectangle())
        }
        .buttonStyle(ZTronTabBarButtonStyle())
    }

    /// The 56 pt sidebar toggle (`sidebarAdaptable`): a 17 pt `sidebar.leading` glyph centred in its slot.
    private var sidebarToggle: some View {
        Button(action: onToggleSidebar) {
            Image(systemName: "sidebar.leading")
                .font(.system(size: 17, weight: .medium))
                .modifier(ZTronTopBarForeground(generation: generation, emphasized: false))
                .frame(width: Layout.toggleWidth, height: metrics.cellHeight)
                .contentShape(Rectangle())
        }
        .buttonStyle(ZTronTabBarButtonStyle())
        .accessibilityLabel(Text("Toggle Sidebar", bundle: .module))
    }
}

/// The bar's capsule: Liquid Glass on iPadOS 26+, else a thin material tinted 6 % with (0,0,64) in light mode and
/// (191,191,255) in dark mode, as UIKit's compound effect does.
private struct ZTronTopBarPill: ViewModifier {
    let generation: ZTronTabBarGeneration
    @Environment(\.colorScheme) private var colorScheme

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *), generation.isGlass {
            content.glassEffect(.regular, in: .capsule)
        } else {
            content.background {
                Capsule().fill(.thinMaterial)
                    .overlay {
                        Capsule().fill((colorScheme == .dark ? Color(red: 191 / 255, green: 191 / 255, blue: 1)
                                                             : Color(red: 0, green: 0, blue: 64 / 255)).opacity(0.06))
                    }
            }
        }
    }
}

/// Title and glyph colours of the top bar: on glass the tint for the selected cell and the primary colour
/// otherwise, with the glass bar's shading; on iPadOS 18 the tint (light) or white (dark) when selected and the
/// primary (light) or secondary (dark) colour otherwise.
private struct ZTronTopBarForeground: ViewModifier {
    let generation: ZTronTabBarGeneration
    let emphasized: Bool
    @Environment(\.colorScheme) private var colorScheme

    @ViewBuilder
    func body(content: Content) -> some View {
        if generation.isGlass {
            content
                .modifier(ZTronTabItemForeground(emphasized: emphasized))
                .modifier(ZTronGlassContentShading(emphasized: emphasized))
        } else if emphasized {
            if colorScheme == .dark { content.foregroundStyle(.white) } else { content.foregroundStyle(.tint) }
        } else {
            if colorScheme == .dark { content.foregroundStyle(.secondary) } else { content.foregroundStyle(.primary) }
        }
    }
}

/// Natural widths of the top bar's cells, measured off-screen.
struct ZTronTopBarWidthsKey<ID: Hashable>: PreferenceKey {
    static var defaultValue: [ID: CGFloat] { [:] }

    static func reduce(value: inout [ID: CGFloat], nextValue: () -> [ID: CGFloat]) {
        value.merge(nextValue()) { $1 }
    }
}

/// No highlight, no scaling: UIKit's bar buttons do not flash on press.
struct ZTronTabBarButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}
#endif
