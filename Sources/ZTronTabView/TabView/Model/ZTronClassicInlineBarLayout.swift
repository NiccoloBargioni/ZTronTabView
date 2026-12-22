public import Foundation

/// Geometry of the classic `UITabBar` (iOS 15–18) in compact height (iPhone landscape): a 32 pt bar whose
/// buttons, 1 pt below its top and 31 pt tall, show the icon beside a 12 pt label. Each button is its content
/// plus an equal share of the spare width: the spare width (bar width minus all content) is split into `n + 1`
/// parts; every button gets one part less 4 pt, the two edges half a part plus 2 pt, buttons 4 pt apart.
/// Measured on an iPhone 15 (iOS 18.6, 852 pt): five buttons 147, 153, 158, 145, 142 wide from x 45; three
/// 221, 227, 232 from x 82; at 600 pt five are 105, 111, 116, 103, 100 from x 24.5.
public struct ZTronClassicInlineBarLayout: Equatable, Sendable {
    /// The vertical metrics of the two inline bars: the iPhone's in compact height, and the iPad's bottom bar of
    /// iPadOS 15-17 in regular width. The latter, measured on an iPad (10th generation, iPadOS 17.5, 820 pt): a
    /// 45 pt bar above the home indicator whose 49 pt buttons start 1 pt down and overhang it, the 17 pt icon
    /// (in UIKit's image view, 1.5 pt wider than its SwiftUI frame) 6 pt before a 13 pt regular label, the row centred 26 pt below the
    /// bar's top; buttons 145, 151, 154, 142 and 137 wide from x 37 for five tabs, up to eight before "More".
    /// UIKit's image view there is about 1.5 pt wider than the symbol's SwiftUI frame (house 33.5 against 31.8,
    /// person 27.5 against 24.3), so the slot adds 0.75 pt a side; the label then lands where UIKit's does.
    public struct Metrics: Equatable, Sendable {
        public var barHeight: CGFloat
        public var itemTop: CGFloat
        public var itemHeight: CGFloat
        public var iconSize: CGFloat
        public var labelSize: CGFloat
        /// Extra width of the icon's slot on each side of the symbol's frame (UIKit's image view is wider than it).
        public var iconSlotPadding: CGFloat
        /// How far below the icon's centre the label's centre sits.
        public var labelShift: CGFloat

        public static let phoneLandscape = Metrics(barHeight: 32, itemTop: 1, itemHeight: 31, iconSize: 17, labelSize: 12,
                                                   iconSlotPadding: 0, labelShift: 0)
        public static let padBottom = Metrics(barHeight: 45, itemTop: 1, itemHeight: 49, iconSize: 23, labelSize: 13,
                                              iconSlotPadding: 0.75, labelShift: 1)
    }

    public static let barHeight: CGFloat = Metrics.phoneLandscape.barHeight
    public static let itemTop: CGFloat = 1
    public static let itemHeight: CGFloat = 31
    public static let itemSpacing: CGFloat = 4
    public static let iconSize: CGFloat = 17
    public static let iconLabelGap: CGFloat = 6
    public static let labelSize: CGFloat = 12
    /// The content row is centred 15 pt below the bar's top (icon centre at 16, label top at 8.67 for 14.33 tall).
    public static let contentTopOffset: CGFloat = 0

    public let containerWidth: CGFloat
    public let items: [ClosedRange<CGFloat>]

    public static func compute(containerWidth: CGFloat, contentWidths: [CGFloat]) -> ZTronClassicInlineBarLayout {
        let n = max(contentWidths.count, 1)
        let total = contentWidths.reduce(0, +)
        let part = (containerWidth - total) / CGFloat(n + 1)
        let padding = max(part - itemSpacing, 0)
        // Whole-point widths whose sum is the rounded exact sum (largest remainders first), as UIKit's are.
        let exact = contentWidths.map { $0 + padding }
        var widths = exact.map { $0.rounded(.down) }
        var extra = Int((exact.reduce(0, +)).rounded(.toNearestOrAwayFromZero) - widths.reduce(0, +))
        let order = exact.indices.sorted { (exact[$0] - widths[$0], -$0) > (exact[$1] - widths[$1], -$1) }
        for index in order where extra > 0 {
            widths[index] += 1
            extra -= 1
        }
        let span = widths.reduce(0, +) + itemSpacing * CGFloat(n - 1)
        var x = ((containerWidth - span) / 2).rounded(.down)
        var items: [ClosedRange<CGFloat>] = []
        for width in widths {
            items.append(x...(x + width))
            x += width + itemSpacing
        }
        return ZTronClassicInlineBarLayout(containerWidth: containerWidth, items: items)
    }

    public func width(of index: Int) -> CGFloat { items[index].upperBound - items[index].lowerBound }
    public func minX(of index: Int) -> CGFloat { items[index].lowerBound }
}
