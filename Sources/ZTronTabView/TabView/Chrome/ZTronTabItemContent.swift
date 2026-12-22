#if os(iOS)
import SwiftUI

/// The icon-above-label content of a stacked bar item (iOS 26+ bottom bar), laid out as UIKit does:
/// a 28 pt icon box 6 pt from the top, a 1 pt gap, a 12 pt label line (10 pt text), 7 pt at the bottom.
/// The selected rendering (semibold, tinted) is drawn by the bar in a second layer, so `emphasized` only
/// changes weight and colour, never size. Badges are drawn by the bar above both layers (`ztronGlassBadges`).
struct ZTronStackedTabItemContent<Selection: Hashable>: View {
    let item: ZTronTabBarItem<Selection>
    let emphasized: Bool
    var iconSize: CGFloat = 23

    var body: some View {
        VStack(spacing: 1) {
            ZTronTabIcon(image: item.image, size: iconSize)
                .frame(height: 28)
                .ztronTabIconAnchor(item.id)
            item.title
                .font(.system(size: 10, weight: emphasized ? .semibold : .medium))
                .lineLimit(1)
                .fixedSize()
                .frame(height: 12)
        }
        .padding(.top, 6)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .modifier(ZTronTabItemForeground(emphasized: emphasized))
    }
}

/// The icon-beside-label content of an inline bar item (iOS 26+ bottom bar in compact height): 6 pt, a 17 pt
/// symbol, 8 pt, a 12 pt label, 12 pt; 36 pt tall. The label's size comes from its regular-weight version so the
/// semibold selected rendering does not change the item's width, as in UIKit.
struct ZTronInlineTabItemContent<Selection: Hashable>: View {
    let item: ZTronTabBarItem<Selection>
    let emphasized: Bool

    var body: some View {
        HStack(spacing: ZTronGlassInlineBarMetrics.iconLabelGap) {
            ZTronTabIcon(image: item.image, size: ZTronGlassInlineBarMetrics.iconSize)
            item.title
                .font(.system(size: ZTronGlassInlineBarMetrics.labelSize, weight: .regular))
                .lineLimit(1)
                .fixedSize()
                .hidden()
                .overlay(alignment: .leading) {
                    item.title
                        .font(.system(size: ZTronGlassInlineBarMetrics.labelSize, weight: emphasized ? .semibold : .regular))
                        .lineLimit(1)
                        .fixedSize()
                }
        }
        .padding(.leading, ZTronGlassInlineBarMetrics.leadingPadding)
        .padding(.trailing, ZTronGlassInlineBarMetrics.trailingPadding)
        .frame(height: ZTronGlassInlineBarMetrics.itemHeight)
        .modifier(ZTronTabItemForeground(emphasized: emphasized))
    }
}

/// A tab icon as the native bar draws it: the filled symbol variant at a fixed point size, medium weight.
struct ZTronTabIcon: View {
    let image: Image
    let size: CGFloat
    var weight: Font.Weight = .medium

    var body: some View {
        image
            .symbolVariant(.fill)
            .font(.system(size: size, weight: weight))
            .imageScale(.medium)
    }
}

/// What the glass bars do to their content's colour, measured against UIKit: the plain layer reads a little
/// softer than the label colour (black → 12, white → 248), and the tinted selected content renders slightly
/// darker in light mode (0,136,255 → 0,128,248) but unchanged in dark mode.
struct ZTronGlassContentShading: ViewModifier {
    let emphasized: Bool
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .opacity(emphasized ? 1 : 0.96)
            .brightness(emphasized && colorScheme != .dark ? -0.03 : 0)
    }
}

/// Selected items take the tint (what `.tint(_:)` sets, system blue by default), the others the label colour.
struct ZTronTabItemForeground: ViewModifier {
    let emphasized: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if emphasized {
            content.foregroundStyle(.tint)
        } else {
            content.foregroundStyle(.primary)
        }
    }
}
#endif
