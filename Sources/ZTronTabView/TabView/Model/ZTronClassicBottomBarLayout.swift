public import Foundation

/// Geometry of the classic `UITabBar` (iOS 15–18) in compact width: a 49 pt bar above the bottom safe area,
/// buttons 1 pt below its top and 48 pt tall, 2 pt in from each side, 4 pt apart, equal widths rounded to whole
/// points. Measured on an iPhone 15 (iOS 18.6): at 393 pt five buttons are 75, 74, 75, 74 and 75 wide at
/// x 2, 81, 159, 238 and 316; four are 94, 95, 94, 94 at 2, 100, 199, 297; three are 127 at 2, 133, 264.
public struct ZTronClassicBottomBarLayout: Equatable, Sendable {
    public static let barHeight: CGFloat = 49
    /// On iPad (compact width, iPadOS 15-18) the bar above the home indicator is 45 pt; its items keep the 49 pt
    /// bar's positions and overhang it (iPad 10th generation: bar 1115, icon 1119.5, label 1151.5 on iPadOS 17.5).
    public static func barHeight(pad: Bool) -> CGFloat { pad ? 45 : barHeight }
    public static let edgeInset: CGFloat = 2
    public static let itemSpacing: CGFloat = 4
    public static let itemTop: CGFloat = 1
    public static let itemHeight: CGFloat = 48
    /// Vertical centre of the icon and top of the label, from the bar's top.
    public static let iconCenterY: CGFloat = 18.5
    public static let labelTop: CGFloat = 35.33

    /// UIKit rounds the item's layout to pixels: on a 2x iPad the 28 pt icon frame starts 5.5 pt into the bar and
    /// the label 36.5 pt (iPad 10th generation), on a 3x iPhone 4.67 and 35.33 (iPhone 15).
    public static func iconCenterY(displayScale: CGFloat) -> CGFloat { displayScale < 2.5 ? 19.5 : iconCenterY }
    public static func labelTop(displayScale: CGFloat) -> CGFloat { displayScale < 2.5 ? 36.5 : labelTop }
    public static let labelHeight: CGFloat = 12
    public static let labelSize: CGFloat = 10

    public let containerWidth: CGFloat
    public let count: Int
    /// Horizontal extent of every button, in order.
    public let items: [ClosedRange<CGFloat>]

    public static func compute(containerWidth: CGFloat, count: Int) -> ZTronClassicBottomBarLayout {
        let n = max(count, 1)
        let available = max(containerWidth - 2 * edgeInset, 0)
        let stride = (available + itemSpacing) / CGFloat(n)
        var items: [ClosedRange<CGFloat>] = []
        for i in 0..<n {
            let start = edgeInset + (CGFloat(i) * stride).rounded(.toNearestOrAwayFromZero)
            let end = edgeInset + (CGFloat(i + 1) * stride - itemSpacing).rounded(.toNearestOrAwayFromZero)
            items.append(start...max(end, start))
        }
        return ZTronClassicBottomBarLayout(containerWidth: containerWidth, count: n, items: items)
    }

    public func width(of index: Int) -> CGFloat { items[index].upperBound - items[index].lowerBound }
    public func minX(of index: Int) -> CGFloat { items[index].lowerBound }
}
