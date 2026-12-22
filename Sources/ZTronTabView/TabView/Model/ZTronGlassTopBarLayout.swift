public import Foundation

/// The floating top bar of iPadOS 26+ (regular × regular), measured on iPadOS 27.0 (iPad 10th generation,
/// 820 × 1180 pt, default text size): a 44 pt glass capsule at the top of the safe area, centred, holding 36 pt
/// text-only cells 4 pt inside it with no spacing between them; a cell is its title (17 pt medium) plus 16 pt on
/// each side. The capsule never grows past 5/8 of the container width, nor past 600 pt: cells that do not fit go to further pages,
/// reached with chevron buttons flush with the capsule's ends (36.5 pt, overlapping the neighbouring cell by 6 pt,
/// so a page button adds 30.5 pt to the capsule in place of the 4 pt inset). A sidebar toggle (56 pt) leads the
/// cells and a search tab (48.5 pt) trails them on every page. Content starts 20 pt below the capsule.
public struct ZTronGlassTopBarLayout: Equatable, Sendable {
    /// The vertical metrics that differ between the Liquid Glass bar (iPadOS 26+) and the translucent floating bar
    /// of iPadOS 18, measured on the same iPad: the glass capsule is 44 pt at the top of the safe area with 36 pt
    /// cells and content 20 pt below it; the iPadOS 18 pill is 40.5 pt, 5 pt below the safe area, with 32.5 pt
    /// cells and content 18.5 pt below it. Widths are the same in both.
    public struct Metrics: Equatable, Sendable {
        public var barHeight: CGFloat
        public var topGap: CGFloat
        public var cellHeight: CGFloat
        public var contentGap: CGFloat

        public static let glass = Metrics(barHeight: 44, topGap: 0, cellHeight: 36, contentGap: 20)
        public static let classic = Metrics(barHeight: 40.5, topGap: 5, cellHeight: 32.5, contentGap: 18.5)
    }

    public static let barHeight: CGFloat = Metrics.glass.barHeight
    public static let innerInset: CGFloat = 4
    public static let cellHeight: CGFloat = Metrics.glass.cellHeight
    public static let cellPadding: CGFloat = 16
    public static let labelSize: CGFloat = 17
    /// The page button's width; it overhangs the first or last cell of the page by 6 pt.
    public static let pageButtonWidth: CGFloat = 36.5
    /// What a page button adds to the capsule on its side, instead of the 4 pt inset.
    public static let pageButtonInset: CGFloat = 30.5
    public static let toggleWidth: CGFloat = 56
    public static let searchWidth: CGFloat = 48.5
    public static let maximumWidthFraction: CGFloat = 0.625
    /// The capsule also never exceeds 600 pt, however wide the container (1180 pt: six cells, not seven).
    public static let maximumWidth: CGFloat = 600
    /// Gap between the capsule's bottom and the content's top safe area.
    public static let contentGap: CGFloat = Metrics.glass.contentGap

    /// Distance from the container's top to the bar: the safe area's top (the status bar) plus the generation's
    /// gap, or 10 pt plus that gap when the container has no top safe area.
    public static func topOffset(safeAreaTop: CGFloat, metrics: Metrics = .glass) -> CGFloat {
        max(safeAreaTop, 10) + metrics.topGap
    }

    /// Space the bar takes from the top of the container: its offset, its height and the gap below it.
    public static func contentInset(safeAreaTop: CGFloat, metrics: Metrics = .glass) -> CGFloat {
        topOffset(safeAreaTop: safeAreaTop, metrics: metrics) + metrics.barHeight + metrics.contentGap
    }

    /// Indices of the cells on each page, in order.
    public let pages: [[Int]]
    private let leadingWidth: CGFloat
    private let trailingWidth: CGFloat
    private let cellWidths: [CGFloat]

    /// Width of the capsule on the first page (what is shown at rest).
    public var capsuleWidth: CGFloat { width(ofPage: 0) }

    /// Width of the capsule while `page` is shown: insets or page buttons, the fixed items and the page's cells.
    public func width(ofPage page: Int) -> CGFloat {
        guard pages.indices.contains(page) else { return 0 }
        let cells = pages[page].reduce(0) { $0 + cellWidths[$1] }
        let leading = page > 0 ? Self.pageButtonInset : Self.innerInset
        let trailing = page < pages.count - 1 ? Self.pageButtonInset : Self.innerInset
        return leading + leadingWidth + cells + trailingWidth + trailing
    }

    /// Splits `cellWidths` into pages so that every page, with the fixed leading / trailing items and a page
    /// button where another page follows or precedes, fits in 5/8 of `containerWidth`. A page holds at least
    /// one cell.
    public static func compute(containerWidth: CGFloat, cellWidths: [CGFloat], leadingWidth: CGFloat, trailingWidth: CGFloat) -> ZTronGlassTopBarLayout {
        let maxCapsule = min(containerWidth * maximumWidthFraction, maximumWidth)
        let fixed = leadingWidth + trailingWidth
        let total = 2 * innerInset + fixed + cellWidths.reduce(0, +)
        if total <= maxCapsule || cellWidths.count <= 1 {
            return ZTronGlassTopBarLayout(pages: [Array(cellWidths.indices)], leadingWidth: leadingWidth,
                                          trailingWidth: trailingWidth, cellWidths: cellWidths)
        }
        var pages: [[Int]] = []
        var index = 0
        while index < cellWidths.count {
            var page: [Int] = []
            var used: CGFloat = (pages.isEmpty ? innerInset : pageButtonInset) + fixed
            while index < cellWidths.count {
                let hasNext = index < cellWidths.count - 1
                let needed = used + cellWidths[index] + (hasNext ? pageButtonInset : innerInset)
                if !page.isEmpty && needed > maxCapsule { break }
                page.append(index)
                used += cellWidths[index]
                index += 1
            }
            pages.append(page)
        }
        return ZTronGlassTopBarLayout(pages: pages, leadingWidth: leadingWidth, trailingWidth: trailingWidth, cellWidths: cellWidths)
    }

    /// The page that shows cell `index`.
    public func page(containing index: Int) -> Int {
        pages.firstIndex { $0.contains(index) } ?? 0
    }
}
