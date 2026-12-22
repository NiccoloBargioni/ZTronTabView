#if os(iOS)
import SwiftUI

/// The Liquid Glass bottom bar of iOS 26+ in compact width: a floating capsule whose items are either stacked
/// (regular height) with equal widths from `ZTronGlassBottomBarLayout`, or inline (compact height) and sized by
/// their content. Like UIKit, the bar draws its items twice: a plain layer with a hole where the selection is, and
/// a tinted, semibold layer masked to the selection, under a clear glass lens that slides between items.
@available(iOS 26.0, *)
struct ZTronGlassBottomBar<Selection: Hashable>: View {
    typealias Item = ZTronTabBarItem<Selection>

    let items: [Item]
    /// The search tab drawn in its own bubble beside the capsule (iOS 26 only).
    let bubble: Item?
    let selectedID: Item.ID
    let generation: ZTronTabBarGeneration
    let metrics: ZTronGlassBottomBarLayout.Metrics
    let containerWidth: CGFloat
    let compactHeight: Bool
    let onSelect: (Item) -> Void

    static var bubbleSize: CGFloat { 62 }
    static var bubbleGap: CGFloat { 8 }

    var body: some View {
        HStack(spacing: Self.bubbleGap) {
            if compactHeight {
                inlineCapsule
            } else {
                stackedCapsule
            }
            if let bubble {
                bubbleButton(bubble)
            }
        }
    }

    // MARK: Stacked (regular height)

    private var stackedLayout: ZTronGlassBottomBarLayout {
        let available = bubble == nil ? containerWidth : containerWidth - Self.bubbleSize - Self.bubbleGap
        return ZTronGlassBottomBarLayout.compute(containerWidth: available, count: items.count, generation: generation, metrics: metrics)
    }

    private var stackedCapsule: some View {
        let layout = stackedLayout
        return ZTronGlassSelectionCapsule(items: items, selectedID: selectedID, badgeRule: .stacked, content: { emphasized in
            HStack(spacing: layout.itemSpacing) {
                ForEach(items) { item in
                    ZTronStackedTabItemContent(item: item, emphasized: emphasized)
                        .frame(width: layout.itemWidth, height: ZTronGlassBottomBarLayout.itemHeight)
                        .contentShape(Rectangle())
                        .onTapGesture { onSelect(item) }
                        .ztronTabItemAnchor(item.id)
                        .modifier(ZTronTabItemAccessibility(label: item.title, badge: item.badge, selected: item.id == selectedID, exposed: !emphasized))
                }
            }
            .padding(ZTronGlassBottomBarLayout.innerInset)
            .frame(width: layout.capsuleWidth, height: ZTronGlassBottomBarLayout.capsuleHeight)
        })
    }

    // MARK: Inline (compact height)

    private var inlineCapsule: some View {
        ZTronGlassSelectionCapsule(items: items, selectedID: selectedID, badgeRule: .inline, content: { emphasized in
            HStack(spacing: ZTronGlassInlineBarMetrics.itemSpacing) {
                ForEach(items) { item in
                    ZTronInlineTabItemContent(item: item, emphasized: emphasized)
                        .contentShape(Rectangle())
                        .onTapGesture { onSelect(item) }
                        .ztronTabItemAnchor(item.id)
                        .modifier(ZTronTabItemAccessibility(label: item.title, badge: item.badge, selected: item.id == selectedID, exposed: !emphasized))
                }
            }
            .padding(ZTronGlassInlineBarMetrics.innerInset)
            .frame(height: ZTronGlassInlineBarMetrics.capsuleHeight)
            .fixedSize()
        })
    }

    // MARK: iOS 26 search bubble

    private func bubbleButton(_ item: Item) -> some View {
        let selected = item.id == selectedID
        return ZTronTabIcon(image: item.image, size: 23)
            .modifier(ZTronTabItemForeground(emphasized: selected))
            .frame(width: Self.bubbleSize, height: Self.bubbleSize)
            .glassEffect(.regular, in: .circle)
            .contentShape(Circle())
            .onTapGesture { onSelect(item) }
            .accessibilityLabel(item.title)
            .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }
}

/// A glass capsule holding a row of items drawn in two layers: `content(false)` with a hole at the selected
/// item, `content(true)` masked to it, and a flat platter under the selected item's bounds (reported through
/// `ZTronTabItemAnchorsKey`). Selection changes slide the platter and both masks together. The items' badges are
/// drawn above all of that, still inside the glass, as UIKit's badge views are.
@available(iOS 26.0, *)
struct ZTronGlassSelectionCapsule<Selection: Hashable, Content: View>: View {
    typealias ID = ZTronTabBarItem<Selection>.ID
    let items: [ZTronTabBarItem<Selection>]
    let selectedID: ID
    let badgeRule: ZTronGlassBadgeRule
    @ViewBuilder let content: (_ emphasized: Bool) -> Content

    @Environment(\.colorScheme) private var colorScheme

    @State private var frames: [ID: CGRect] = [:]

    var body: some View {
        let frame = frames[selectedID] ?? .null
        content(false)
            // The native bar's plain layer reads a little softer than the label colour (black → 12, white → 248).
            .opacity(colorScheme == .dark ? 0.972 : 0.953)
            // The "Tab Bar" container holds the plain layer's buttons only. It is applied before the lens copy and
            // the badges are overlaid: a `.contain` container exposes every descendant element, hidden ones included.
            .accessibilityElement(children: .contain)
            .accessibilityLabel(Text("Tab Bar", bundle: .module))
            // The items' frames, resolved once per layout, for the lens overlay below.
            .backgroundPreferenceValue(ZTronTabItemAnchorsKey<ID>.self) { anchors in
                GeometryReader { proxy in
                    let resolved = anchors.mapValues { proxy[$0] }
                    Color.clear
                        .onAppear { frames = resolved }
                        .onChange(of: resolved) { frames = $0 }
                }
            }
            .overlay {
                if !frame.isNull {
                    ZStack(alignment: .topLeading) {
                        ZTronGlassLens()
                            .frame(width: frame.width, height: frame.height)
                            .offset(x: frame.minX, y: frame.minY)
                        content(true)
                            // Under the lens the tinted layer renders slightly darker in light mode
                            // (0,136,255 → 0,128,248), unchanged in dark mode.
                            .brightness(colorScheme == .dark ? 0 : -0.03)
                            // A clip, not a mask: elements under `.mask` ignore `.accessibilityHidden`.
                            .clipShape(ZTronCapsuleAt(frame: frame))
                    }
                    .animation(.spring(response: 0.4, dampingFraction: 0.78), value: frame)
                    // The lens and the clipped copy are decoration; the plain layer carries the items' accessibility.
                    .accessibilityHidden(true)
                }
            }
            .ztronGlassBadges(items, rule: badgeRule)
            .glassEffect(.regular, in: .capsule)
    }
}

/// A capsule at a given frame of the view it clips, animatable so the selection slides between items.
struct ZTronCapsuleAt: Shape {
    var frame: CGRect

    var animatableData: AnimatablePair<AnimatablePair<CGFloat, CGFloat>, AnimatablePair<CGFloat, CGFloat>> {
        get { AnimatablePair(AnimatablePair(frame.minX, frame.minY), AnimatablePair(frame.width, frame.height)) }
        set {
            frame = CGRect(x: newValue.first.first, y: newValue.first.second,
                           width: newValue.second.first, height: newValue.second.second)
        }
    }

    func path(in rect: CGRect) -> Path {
        Capsule().path(in: frame)
    }
}

/// The platter that marks the selected item (UIKit's `_UITabSelectionView` under its liquid lens): at rest a flat
/// darkening of the capsule, measured at 252 → 232 in light mode and 32 → 8 in dark mode: a black fill of 8 %
/// and 75 %.
@available(iOS 26.0, *)
struct ZTronGlassLens: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Capsule()
            .fill(Color.black.opacity(ZTronGlassLens.opacity(dark: colorScheme == .dark)))
            .allowsHitTesting(false)
    }

    static func opacity(dark: Bool) -> Double { dark ? 0.75 : 0.08 }
}
#endif
