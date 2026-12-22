/// Which tabs the compact (iPhone) bar shows directly and which go behind "More", like UITabBarController:
/// at most five items in the bar (eight in the iPad bottom bar of iPadOS 15-17); with more tabs the last slot
/// becomes "More".
///
/// iOS 26 draws a search tab in its own bubble beside the capsule when everything else fits (at most four other
/// tabs); otherwise, and always on iOS 27, the search tab is an ordinary item that can end up behind More.
public struct ZTronTabBarOverflow: Equatable, Sendable {
    public static let maximumVisible = 5
    /// UITabBarController on iPad (regular width, iPadOS 17 and earlier) shows up to eight items.
    public static let maximumVisiblePad = 8

    /// Indices (into the descriptor list) shown in the bar, in order.
    public let visible: [Int]
    /// Indices shown in the More list, in order. Empty when everything fits.
    public let overflow: [Int]
    /// Index of the search tab drawn in its own bubble (iOS 26), if any.
    public let bubble: Int?

    public var hasMore: Bool { !overflow.isEmpty }

    public static func compute(count: Int, searchIndex: Int?, generation: ZTronTabBarGeneration,
                               maximumVisible: Int = ZTronTabBarOverflow.maximumVisible) -> ZTronTabBarOverflow {
        if generation == .glass26, let searchIndex, count <= maximumVisible {
            return ZTronTabBarOverflow(visible: Array(0..<count).filter { $0 != searchIndex }, overflow: [], bubble: searchIndex)
        }
        if count <= maximumVisible {
            return ZTronTabBarOverflow(visible: Array(0..<count), overflow: [], bubble: nil)
        }
        return ZTronTabBarOverflow(visible: Array(0..<(maximumVisible - 1)), overflow: Array((maximumVisible - 1)..<count), bubble: nil)
    }
}
