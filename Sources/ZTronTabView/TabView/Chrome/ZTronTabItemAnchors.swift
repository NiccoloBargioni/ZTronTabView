#if os(iOS)
import SwiftUI

/// Bounds of every bar item, reported by the items so the selection lens, the tinted layer's mask and the badges
/// can follow them without the bar knowing how items were sized.
struct ZTronTabItemAnchorsKey<ID: Hashable>: PreferenceKey {
    static var defaultValue: [ID: Anchor<CGRect>] { [:] }

    static func reduce(value: inout [ID: Anchor<CGRect>], nextValue: () -> [ID: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

/// The icon slots of a stacked bar's items (the 28 pt row the symbol is centred in, as wide as the symbol): the
/// badge of a stacked item hangs off its icon. A key of its own: an `anchorPreference` set on the item would
/// replace an icon anchor its content had reported under the same key.
struct ZTronTabIconAnchorsKey<ID: Hashable>: PreferenceKey {
    static var defaultValue: [ID: Anchor<CGRect>] { [:] }

    static func reduce(value: inout [ID: Anchor<CGRect>], nextValue: () -> [ID: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

/// Where a glass bar puts a badge, as measured on iOS 26+: relative to the item's icon slot in a stacked bar,
/// to the item's frame otherwise.
enum ZTronGlassBadgeRule {
    /// iPhone stacked bar: 5 pt before the icon's trailing edge, 2 pt below the item's top (the icon slot starts
    /// 6 pt below it).
    case stacked
    /// iPhone inline (landscape) bar: 17 pt before the item's trailing edge, at the item's top.
    case inline
    /// iPad top bar: 15.5 pt before the cell's trailing edge, 2 pt above the cell's top.
    case topCell

    var usesIconSlot: Bool { self == .stacked }

    func origin(frame: CGRect) -> CGPoint {
        switch self {
        case .stacked: return CGPoint(x: frame.maxX - 5, y: frame.minY - 4)
        case .inline: return CGPoint(x: frame.maxX - 17, y: frame.minY)
        case .topCell: return CGPoint(x: frame.maxX - 15.5, y: frame.minY - 2)
        }
    }
}

extension View {
    /// Reports this view's bounds as the frame of item `id`.
    func ztronTabItemAnchor<ID: Hashable>(_ id: ID) -> some View {
        anchorPreference(key: ZTronTabItemAnchorsKey<ID>.self, value: .bounds) { [id: $0] }
    }

    /// Reports this view's bounds as the icon slot of item `id`.
    func ztronTabIconAnchor<ID: Hashable>(_ id: ID) -> some View {
        anchorPreference(key: ZTronTabIconAnchorsKey<ID>.self, value: .bounds) { [id: $0] }
    }

    /// Draws the badges of `items` over a glass capsule, above both content layers and the selection platter,
    /// at the position `rule` gives from the frames reported through the anchor preferences.
    func ztronGlassBadges<Selection: Hashable>(_ items: [ZTronTabBarItem<Selection>], rule: ZTronGlassBadgeRule,
                                              style: ZTronTabBadgeView.Style = .compact) -> some View {
        modifier(ZTronGlassBadges(items: items, rule: rule, style: style))
    }
}

/// See `View.ztronGlassBadges(_:rule:style:)`. A modifier, not an inline chain: an unqualified
/// `overlayPreferenceValue` inside a `View` extension's closure applies to `self` and draws the whole bar again
/// (which is how the glass bars were drawn twice at first); here the overlay holds nothing but the badges.
struct ZTronGlassBadges<Selection: Hashable>: ViewModifier {
    typealias ID = ZTronTabBarItem<Selection>.ID
    let items: [ZTronTabBarItem<Selection>]
    let rule: ZTronGlassBadgeRule
    let style: ZTronTabBadgeView.Style

    @ViewBuilder
    func body(content: Content) -> some View {
        if rule.usesIconSlot {
            content.overlayPreferenceValue(ZTronTabIconAnchorsKey<ID>.self) { anchors in badges(anchors) }
        } else {
            content.overlayPreferenceValue(ZTronTabItemAnchorsKey<ID>.self) { anchors in badges(anchors) }
        }
    }

    private func badges(_ anchors: [ID: Anchor<CGRect>]) -> some View {
        GeometryReader { proxy in
            ForEach(items) { item in
                if let badge = item.badge, badge.isVisible, let anchor = anchors[item.id] {
                    let origin = rule.origin(frame: proxy[anchor])
                    ZTronTabBadgeView(badge: badge, style: style)
                        .fixedSize()
                        .offset(x: origin.x, y: origin.y)
                        .accessibilityHidden(true)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

/// The accessibility of a glass bar item: the plain layer's copy is the element (a button with the title, selected
/// when current, as UITabBar's buttons read); the tinted layer's copy under the lens is decoration and stays out.
struct ZTronTabItemAccessibility: ViewModifier {
    let label: Text
    let badge: ZTronTabBadge?
    let selected: Bool
    let exposed: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if exposed {
            content
                .accessibilityElement(children: .combine)
                .accessibilityLabel(label)
                .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
                .modifier(ZTronTabBadgeValue(badge: badge))
        } else {
            content.accessibilityHidden(true)
        }
    }
}
#endif
