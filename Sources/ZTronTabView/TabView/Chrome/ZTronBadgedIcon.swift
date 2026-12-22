#if os(iOS)
import SwiftUI

/// Where a bar puts the badge, relative to the anchored view's frame and the item's top edge, as UIKit does: the
/// badge's leading edge sits `leadingFromIconTrailing` points before the icon frame's trailing edge (or, with
/// `anchorsLabel`, `leadingBeforeLabel` points before the label's leading edge), its top `topInset` points below
/// the item's top.
struct ZTronBadgePlacement: Equatable {
    var leadingFromIconTrailing: CGFloat
    var topInset: CGFloat
    var style: ZTronTabBadgeView.Style
    /// The anchor is the label, not the icon: UIKit's image view in the iPad bottom bar is wider than the symbol's
    /// SwiftUI frame by an amount that varies per symbol, while the label, 6 pt after it, lands where UIKit's does.
    var anchorsLabel = false
    var leadingBeforeLabel: CGFloat = 0

    /// iOS 26+ stacked bar: 18.33 pt badge, 5 pt into the icon, 2 pt below the item's top.
    static let glassStacked = ZTronBadgePlacement(leadingFromIconTrailing: 5, topInset: 2, style: .compact)
    /// iOS 15–18 stacked bar: 18 pt badge, 5 pt into the icon, 2 pt below the button's top (3 below the bar's).
    static let classicStacked = ZTronBadgePlacement(leadingFromIconTrailing: 5, topInset: 2, style: .classic)
    /// iOS 15–18 inline bar: 14 pt badge, 9 pt into the icon, 1 pt below the button's top (2 below the bar's).
    static let classicInline = ZTronBadgePlacement(leadingFromIconTrailing: 9, topInset: 1, style: .classicInline)
    /// iPadOS 15–17 bottom bar: 18 pt badge whose leading edge is 19 pt before the label's (13 pt into UIKit's image
    /// view), 3 pt below the button's top (4 below the bar's).
    static let classicPad = ZTronBadgePlacement(leadingFromIconTrailing: 0, topInset: 3, style: .classic,
                                                anchorsLabel: true, leadingBeforeLabel: 19)
}

private struct ZTronIconBoundsKey: PreferenceKey {
    static var defaultValue: Anchor<CGRect>? { nil }
    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = nextValue() ?? value
    }
}

extension View {
    /// Marks the icon (or, for a label-anchored placement, the label) whose frame positions the badge.
    func ztronBadgeAnchor() -> some View {
        anchorPreference(key: ZTronIconBoundsKey.self, value: .bounds) { $0 }
    }

    /// `ztronBadgeAnchor()` when `active`, so a bar can anchor its badge to the icon or to the label by mode.
    @ViewBuilder
    func ztronBadgeAnchor(if active: Bool) -> some View {
        if active { ztronBadgeAnchor() } else { self }
    }

    /// Draws `badge` over the item at the UIKit position: use on the whole item, after `ztronBadgeAnchor()`.
    func ztronBadge(_ badge: ZTronTabBadge?, placement: ZTronBadgePlacement) -> some View {
        overlayPreferenceValue(ZTronIconBoundsKey.self) { anchor in
            if let badge, badge.isVisible, let anchor {
                GeometryReader { proxy in
                    let anchored = proxy[anchor]
                    let x = placement.anchorsLabel
                        ? anchored.minX - placement.leadingBeforeLabel
                        : anchored.maxX - placement.leadingFromIconTrailing
                    ZTronTabBadgeView(badge: badge, style: placement.style)
                        .fixedSize()
                        .offset(x: x, y: placement.topInset)
                }
            }
        }
    }
}
#endif
