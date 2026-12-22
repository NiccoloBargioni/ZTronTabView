#if os(iOS)
import SwiftUI

/// The classic `UITabBar` of iOS 15–18: 49 pt with stacked items in compact width (45 pt on iPad), 32 pt with
/// inline items in compact height, and the iPad's 45 pt bottom bar with inline items (iPadOS 15–17, regular
/// width), above the bottom safe area, with the bar material and a hairline when scrollable content runs under
/// it (`ztronTabBarBackground`). Geometry: `ZTronClassicBottomBarLayout` (stacked) and
/// `ZTronClassicInlineBarLayout` (inline). Measured on an iPhone 15 (iOS 18.6) and an iPad (10th generation,
/// iPadOS 17.5 and 18.6).
struct ZTronClassicBottomBar<Selection: Hashable>: View {
    typealias Item = ZTronTabBarItem<Selection>

    enum Mode {
        /// Icon above label: iPhone, and iPad in compact width.
        case stacked
        /// Icon beside label in a 32 pt bar: iPhone in compact height.
        case inline
        /// Icon beside label in the iPad's 45 pt bottom bar (iPadOS 15–17).
        case padInline
    }

    let items: [Item]
    let selectedID: Item.ID
    let containerWidth: CGFloat
    let mode: Mode
    /// iPad metrics for the stacked bar (45 pt instead of 49).
    let pad: Bool
    let backgroundVisible: Bool
    let onSelect: (Item) -> Void

    @Environment(\.displayScale) private var displayScale
    @State private var inlineContentWidths: [Item.ID: CGFloat] = [:]

    static func height(mode: Mode, pad: Bool) -> CGFloat {
        switch mode {
        case .stacked: return ZTronClassicBottomBarLayout.barHeight(pad: pad)
        case .inline: return ZTronClassicInlineBarLayout.Metrics.phoneLandscape.barHeight
        case .padInline: return ZTronClassicInlineBarLayout.Metrics.padBottom.barHeight
        }
    }

    private var inlineMetrics: ZTronClassicInlineBarLayout.Metrics { mode == .padInline ? .padBottom : .phoneLandscape }

    var body: some View {
        ZStack(alignment: .topLeading) {
            if backgroundVisible {
                Rectangle().fill(.bar)
                Rectangle().fill(Color.black.opacity(0.3))
                    .frame(height: 1 / displayScale)
                    .offset(y: -1 / displayScale)
            }
            if mode == .stacked {
                stackedItems
            } else {
                inlineItems
            }
        }
        // The full width even without the material, or the stack would shrink to one item and be centred.
        .frame(width: containerWidth, height: Self.height(mode: mode, pad: pad), alignment: .topLeading)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text("Tab Bar", bundle: .module))
    }

    // MARK: Stacked (regular height)

    private var stackedItems: some View {
        let layout = ZTronClassicBottomBarLayout.compute(containerWidth: containerWidth, count: items.count)
        return ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
            let selected = item.id == selectedID
            VStack(spacing: 0) {
                ZTronTabIcon(image: item.image, size: 23)
                    .ztronBadgeAnchor()
                    .frame(height: 28)
                    .padding(.top, ZTronClassicBottomBarLayout.iconCenterY(displayScale: displayScale) - ZTronClassicBottomBarLayout.itemTop - 14)
                item.title
                    .font(.system(size: ZTronClassicBottomBarLayout.labelSize, weight: .medium))
                    .lineLimit(1)
                    .fixedSize()
                    .frame(height: ZTronClassicBottomBarLayout.labelHeight)
                    .padding(.top, ZTronClassicBottomBarLayout.labelTop(displayScale: displayScale) - ZTronClassicBottomBarLayout.itemTop - 28
                             - (ZTronClassicBottomBarLayout.iconCenterY(displayScale: displayScale) - ZTronClassicBottomBarLayout.itemTop - 14))
            }
            .frame(width: layout.width(of: index), height: ZTronClassicBottomBarLayout.itemHeight, alignment: .top)
            .modifier(ZTronClassicItemForeground(selected: selected))
            .ztronBadge(item.badge, placement: .classicStacked)
            .contentShape(Rectangle())
            .onTapGesture { onSelect(item) }
            .offset(x: layout.minX(of: index), y: ZTronClassicBottomBarLayout.itemTop)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(item.title)
            .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
            .modifier(ZTronTabBadgeValue(badge: item.badge))
        }
    }

    // MARK: Inline (compact height, and the iPad bottom bar)

    private var inlineItems: some View {
        let metrics = inlineMetrics
        let widths = items.map { inlineContentWidths[$0.id] ?? 60 }
        let layout = ZTronClassicInlineBarLayout.compute(containerWidth: containerWidth, contentWidths: widths)
        return ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
            let selected = item.id == selectedID
            inlineContent(item)
                .frame(width: layout.width(of: index), height: metrics.itemHeight)
                .modifier(ZTronClassicItemForeground(selected: selected))
                .ztronBadge(item.badge, placement: mode == .padInline ? .classicPad : .classicInline)
                .contentShape(Rectangle())
                .onTapGesture { onSelect(item) }
                .offset(x: layout.minX(of: index), y: metrics.itemTop)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
                .modifier(ZTronTabBadgeValue(badge: item.badge))
        }
        .background {
            // Natural content widths, measured off-screen, drive the distribution of the bar's width.
            HStack(spacing: 0) {
                ForEach(items) { item in
                    inlineContent(item)
                        .background {
                            GeometryReader { proxy in
                                Color.clear.preference(key: ZTronTopBarWidthsKey<Item.ID>.self, value: [item.id: proxy.size.width])
                            }
                        }
                }
            }
            .hidden()
            .onPreferenceChange(ZTronTopBarWidthsKey<Item.ID>.self) { inlineContentWidths = $0 }
        }
    }

    /// Icon (in its slot), 6 pt, a regular label of the bar's size; the row is centred in the button.
    private func inlineContent(_ item: Item) -> some View {
        let metrics = inlineMetrics
        let padInline = mode == .padInline
        return HStack(spacing: ZTronClassicInlineBarLayout.iconLabelGap) {
            ZTronTabIcon(image: item.image, size: metrics.iconSize)
                .ztronBadgeAnchor(if: !padInline)
                .padding(.horizontal, metrics.iconSlotPadding)
            item.title
                .font(.system(size: metrics.labelSize, weight: .regular))
                .lineLimit(1)
                .fixedSize()
                // The iPad bottom bar's badge is placed from the label (see `ZTronBadgePlacement.classicPad`).
                .ztronBadgeAnchor(if: padInline)
                .padding(.top, 2 * metrics.labelShift)
        }
        .padding(.top, ZTronClassicInlineBarLayout.contentTopOffset)
    }
}

/// Selected items take the tint; the others UIKit's unselected item colour (146,146,146) as the bar's vibrancy
/// renders it: 152 on a light page, 116 on a dark one (146 and 128 over the bar material).
struct ZTronClassicItemForeground: ViewModifier {
    let selected: Bool
    @Environment(\.colorScheme) private var colorScheme

    @ViewBuilder
    func body(content: Content) -> some View {
        if selected {
            content.foregroundStyle(.tint)
        } else {
            content.foregroundStyle(Color(white: colorScheme == .dark ? 120 / 255 : 150 / 255))
        }
    }
}
#endif
