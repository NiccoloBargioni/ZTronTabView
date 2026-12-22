#if os(iOS)
public import SwiftUI

/// A pure-SwiftUI `TabView` look-alike: same bars as the native control on every iOS and iPadOS release from 15
/// to 27, including Liquid Glass (26+), the iPad top bar with sidebar adaptation (18+) and overflow ("More" on
/// iPhone, paging on iPad). Declare tabs with `ZTronTab` inside the builder, exactly like `Tab` in `TabView`.
///
/// Pages are created lazily and kept alive once visited; hidden pages receive `ztronTabIsSelected == false`.
public struct ZTronTabView<Selection: Hashable, Content: ZTronTabContent>: View where Content.Selection == Selection {
    private let externalSelection: Binding<Selection>?
    private let content: Content

    @State private var internalSelection: Selection?
    @State private var visited: Set<Selection> = []
    /// Whether the "More" item is the active slot (its list is shown until an overflow tab is picked).
    @State private var moreActive = false
    /// The sidebar's visibility as last set by the user; nil means the default for the current layout (shown when
    /// it sits beside the content, hidden when it would cover it).
    @State private var sidebarShown: Bool?

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.displayScale) private var displayScale
    @Environment(\.ztronTabViewStyle) private var style
    @Environment(\.ztronTabBarPlacement) private var placement
    @Environment(\.ztronTabBarVisibility) private var visibility
    @Environment(\.ztronTabBarGeneration) private var generationOverride
    @Environment(\.ztronTabBarIdiom) private var idiom
    @Environment(\.ztronTabBarBackground) private var barBackground
    @Environment(\.ztronDefaultAdaptableTabBarPlacement) private var defaultAdaptablePlacement

    public init(selection: Binding<Selection>, @ZTronTabContentBuilder<Selection> content: () -> Content) {
        self.externalSelection = selection
        self.content = content()
    }

    public init(@ZTronTabContentBuilder<Selection> content: () -> Content) {
        self.externalSelection = nil
        self.content = content()
    }

    public var body: some View {
        let descriptors = content.ztronTabDescriptors
        if let first = descriptors.first {
            let current = externalSelection?.wrappedValue ?? internalSelection ?? first.value
            let generation = generationOverride ?? .current
            let kind = ZTronTabChromeKind.resolve(generation: generation, horizontal: horizontalSizeClass,
                                                  vertical: verticalSizeClass, placement: placement, visibility: visibility)
            let searchIndex = descriptors.firstIndex { $0.role == .search }
            let overflow = kind.isCompactBar
                ? ZTronTabBarOverflow.compute(count: descriptors.count, searchIndex: searchIndex, generation: generation,
                                              maximumVisible: kind == .classicPadBottom ? ZTronTabBarOverflow.maximumVisiblePad
                                                                                        : ZTronTabBarOverflow.maximumVisible)
                : ZTronTabBarOverflow(visible: Array(descriptors.indices), overflow: [], bubble: nil)
            let overflowValues = Set(overflow.overflow.map { descriptors[$0].value })
            GeometryReader { geometry in
                let resolvedIdiom = ZTronTabBarIdiom.resolve(idiom, containerSize: geometry.size, displayScale: displayScale)
                ZStack {
                    content.ztronTabBody(ZTronTabPageContext(selection: current, visited: visited.union([current]),
                                                             overflow: overflowValues, rendersOverflow: false))
                    if overflow.hasMore, moreActive || overflowValues.contains(current) {
                        ZTronMoreScreen(descriptors: descriptors, overflow: overflow.overflow, content: content,
                                        current: current, visited: visited, generation: generation,
                                        listShown: $moreActive, select: { select(.tab($0)) })
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .modifier(ZTronTabChrome(descriptors: descriptors, overflow: overflow, current: current, kind: kind,
                                         generation: generation, idiom: resolvedIdiom, style: style,
                                         barBackground: barBackground, defaultAdaptablePlacement: defaultAdaptablePlacement,
                                         containerSize: geometry.size,
                                         safeAreaInsets: geometry.safeAreaInsets, moreActive: moreActive,
                                         sidebarShown: $sidebarShown, select: select))
            }
            .onChange(of: current) { newValue in
                visited.insert(newValue)
            }
            .onAppear { visited.insert(current) }
        }
    }

    private func select(_ item: ZTronTabBarItem<Selection>) {
        switch item {
        case .more:
            // Tapping More shows its list, also when one of its tabs is showing (UIKit pops to the list).
            moreActive = true
        default:
            guard let value = item.selectionValue else { return }
            moreActive = false
            if let externalSelection {
                externalSelection.wrappedValue = value
            } else {
                internalSelection = value
            }
        }
    }
}

/// Adds the bar of the resolved kind around the pages, with the safe-area insets the native bar would produce.
struct ZTronTabChrome<Selection: Hashable>: ViewModifier {
    typealias Item = ZTronTabBarItem<Selection>

    let descriptors: [ZTronTabDescriptor<Selection>]
    let overflow: ZTronTabBarOverflow
    let current: Selection
    let kind: ZTronTabChromeKind
    let generation: ZTronTabBarGeneration
    let idiom: ZTronTabBarIdiom
    let style: ZTronTabViewStyle
    let barBackground: Visibility
    let defaultAdaptablePlacement: ZTronAdaptableTabBarPlacement
    let containerSize: CGSize
    let safeAreaInsets: EdgeInsets
    let moreActive: Bool
    @Binding var sidebarShown: Bool?
    let select: (Item) -> Void

    private var searchIndex: Int? { descriptors.firstIndex { $0.role == .search } }

    /// The items of a compact bar: visible tabs, then "More".
    private var compactItems: [Item] {
        let overflow = overflow
        var items: [Item] = overflow.visible.map { .tab(descriptors[$0]) }
        if overflow.hasMore { items.append(.more) }
        return items
    }

    private var bubbleItem: Item? {
        overflow.bubble.map { .tab(descriptors[$0]) }
    }

    private var compactSelectedID: Item.ID {
        let overflow = overflow
        if moreActive { return .more }
        if let index = descriptors.firstIndex(where: { $0.value == current }), overflow.overflow.contains(index) { return .more }
        return .tab(current)
    }

    /// The cells of the iPad bar: top-level tabs, then each section as one cell (its representative is the
    /// selected member, or its first member).
    private var topCells: [Item] {
        var cells: [Item] = []
        var seenSections: Set<String> = []
        for descriptor in descriptors where descriptor.role != .search {
            if let section = descriptor.section {
                guard !seenSections.contains(section.key) else { continue }
                seenSections.insert(section.key)
                let members = descriptors.filter { $0.section?.key == section.key }
                let representative = members.first { $0.value == current } ?? members[0]
                cells.append(.section(section, representative: representative))
            } else {
                cells.append(.tab(descriptor))
            }
        }
        return cells
    }

    private var topSelectedID: Item.ID {
        if let descriptor = descriptors.first(where: { $0.value == current }), let section = descriptor.section {
            return .section(section.key)
        }
        return .tab(current)
    }

    private var metrics: ZTronGlassBottomBarLayout.Metrics { idiom == .pad ? .pad : .phone }

    private func setSidebar(_ shown: Bool) {
        withAnimation(.easeInOut(duration: 0.3)) { sidebarShown = shown }
    }

    func body(content: Content) -> some View {
        switch kind {
        case .glassStacked, .glassInline:
            let inline = kind == .glassInline
            let contentInset = inline ? ZTronGlassInlineBarMetrics.contentInset : metrics.contentInset
            let bottomInset = inline ? ZTronGlassInlineBarMetrics.bottomInset : metrics.bottomInset
            content
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    Color.clear.frame(height: max(contentInset - safeAreaInsets.bottom, 0))
                }
                .overlay(alignment: .bottom) {
                    if #available(iOS 26.0, *) {
                        ZTronGlassBottomBar(items: compactItems, bubble: bubbleItem, selectedID: compactSelectedID,
                                            generation: generation, metrics: metrics, containerWidth: containerSize.width,
                                            compactHeight: inline, onSelect: select)
                            .padding(.bottom, bottomInset - safeAreaInsets.bottom)
                    }
                }
        case .topGlass, .topClassic:
            let topMetrics: ZTronGlassTopBarLayout.Metrics = kind == .topGlass ? .glass : .classic
            let topOffset = ZTronGlassTopBarLayout.topOffset(safeAreaTop: safeAreaInsets.top, metrics: topMetrics)
            let inline = style == .sidebarAdaptable && ZTronTabSidebarPlacement.isInline(containerSize: containerSize)
            let defaultShown: Bool = {
                guard style == .sidebarAdaptable else { return false }
                switch defaultAdaptablePlacement {
                case .automatic: return inline
                case .sidebar: return true
                case .tabBar: return false
                }
            }()
            let shown = sidebarShown ?? defaultShown
            // While the sidebar shows, beside or over the content, the bar is gone and so is its inset: UIKit's
            // content moves up to the status bar even under the transient overlay.
            HStack(spacing: 0) {
                if inline, shown {
                    ZTronTabSidebar(descriptors: descriptors, current: current, safeAreaTop: safeAreaInsets.top,
                                    generation: generation, inline: true,
                                    onSelect: { select(.tab($0)) }, onDismiss: { setSidebar(false) })
                        .transition(.move(edge: .leading))
                }
                content
                    .safeAreaInset(edge: .top, spacing: 0) {
                        if !shown {
                            Color.clear.frame(height: max(ZTronGlassTopBarLayout.contentInset(safeAreaTop: safeAreaInsets.top, metrics: topMetrics) - safeAreaInsets.top, 0))
                        }
                    }
                    .overlay(alignment: .top) {
                        if !shown {
                            ZTronGlassTopBar(cells: topCells, search: searchIndex.map { .tab(descriptors[$0]) }, selectedID: topSelectedID,
                                             generation: generation, showsSidebarToggle: style == .sidebarAdaptable,
                                             containerWidth: containerSize.width, onSelect: select, onToggleSidebar: { setSidebar(true) })
                                .padding(.top, topOffset - safeAreaInsets.top)
                        }
                    }
                    .overlay(alignment: .leading) {
                        if !inline, shown {
                            ZStack(alignment: .leading) {
                                ZTronTabSidebarScrim(generation: generation)
                                    .ignoresSafeArea()
                                    .onTapGesture { setSidebar(false) }
                                ZTronTabSidebar(descriptors: descriptors, current: current, safeAreaTop: safeAreaInsets.top,
                                                generation: generation, inline: false,
                                                onSelect: { select(.tab($0)) }, onDismiss: { setSidebar(false) })
                                    .transition(.move(edge: .leading))
                            }
                        }
                    }
            }
            .onChange(of: inline) { _ in sidebarShown = nil }
        case .classicStacked, .classicCompactInline, .classicPadBottom:
            let mode: ZTronClassicBottomBar<Selection>.Mode = kind == .classicCompactInline ? .inline : (kind == .classicPadBottom ? .padInline : .stacked)
            let pad = idiom == .pad
            let height = ZTronClassicBottomBar<Selection>.height(mode: mode, pad: pad)
            content
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    Color.clear.frame(height: height)
                }
                .overlay(alignment: .bottom) {
                    ZTronClassicBottomBar(items: compactItems, selectedID: compactSelectedID, containerWidth: containerSize.width,
                                          mode: mode, pad: pad, backgroundVisible: barBackground == .visible, onSelect: select)
                        .background {
                            if barBackground == .visible {
                                Rectangle().fill(.bar).ignoresSafeArea(edges: .bottom)
                            }
                        }
                }
        default:
            content
        }
    }
}
#endif
