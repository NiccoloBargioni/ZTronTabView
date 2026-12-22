public import Foundation

/// Geometry of the Liquid Glass bottom bar in its stacked form (iOS 26+, compact width, regular height),
/// reproduced from the frames UIKit lays out (view-hierarchy dumps on iOS 27.0: every tab count from 1 to 7,
/// container widths from 200 to 820 pt, iPhone and iPad idioms).
///
/// iPhone idiom:
/// - The capsule is 62 pt tall, inset 21 pt from the container's sides and 21 pt above its bottom edge; its items
///   are 54 pt tall, 4 pt inside it, all the same width, overlapping each other; the first and last touch the inset.
/// - "Natural" layout (enough room): item width 94, centre-to-centre stride 86 (an 8 pt overlap), capsule width
///   86·n + 16, centred. It is used while 86·n + 16 is strictly less than the available width.
/// - Otherwise the capsule fills the available width and, with `slot = inner / n` (inner = capsule − 8):
///   1–3 tabs keep the 8 pt overlap (stride = (inner − 8) / n); 4 or more tabs use a 20 pt overlap while
///   slot < 74, then a fixed 94 pt item while slot < 84, then an item 10 pt wider than its slot.
/// iOS 26.x: the same, except that the 20 pt overlap zone never makes an item wider than 74 pt.
/// iPad idiom (Split View / Slide Over, measured at every count from 2 to 7 and widths 240–820): edge inset 10,
/// 15 pt above the bottom, natural stride 86 up to three tabs and 78 (16 pt overlap) beyond; compression keeps the
/// natural overlap. The bar reserves capsule height + bottom inset above the container's bottom edge for content.
public struct ZTronGlassBottomBarLayout: Equatable, Sendable {
    /// Idiom-dependent constants.
    public struct Metrics: Equatable, Sendable {
        /// Distance from the container's sides to the capsule when it is as wide as it can be.
        public let edgeInset: CGFloat
        /// Distance from the container's bottom edge to the capsule.
        public let bottomInset: CGFloat
        /// Natural stride for one to three tabs, and for four or more.
        public let naturalStrideFew: CGFloat
        public let naturalStrideMany: CGFloat
        /// Overlap used while compressing one to three tabs, and four or more.
        public let compressedOverlapFew: CGFloat
        public let compressedOverlapMany: CGFloat
        /// Whether the fixed-94 / slot+10 zones apply (iPhone only; the iPad idiom compresses uniformly).
        public let hasWideZones: Bool

        /// iPhone: inset 21, stride 86 (8 pt overlap), 20 pt overlap under compression with 4+ tabs, zones.
        public static let phone = Metrics(edgeInset: 21, bottomInset: 21, naturalStrideFew: 86, naturalStrideMany: 86,
                                          compressedOverlapFew: 8, compressedOverlapMany: 20, hasWideZones: true)
        /// iPad in Split View / Slide Over: inset 10, 15 pt above the bottom, stride 78 (16 pt overlap) with 4+ tabs.
        public static let pad = Metrics(edgeInset: 10, bottomInset: 15, naturalStrideFew: 86, naturalStrideMany: 78,
                                        compressedOverlapFew: 8, compressedOverlapMany: 16, hasWideZones: false)

        public func naturalStride(count: Int) -> CGFloat { count <= 3 ? naturalStrideFew : naturalStrideMany }
        public func compressedOverlap(count: Int) -> CGFloat { count <= 3 ? compressedOverlapFew : compressedOverlapMany }
        /// Height the bar reserves above the container's bottom edge for scrolling content (the native bar's frame).
        public var contentInset: CGFloat { ZTronGlassBottomBarLayout.capsuleHeight + bottomInset }
    }

    public let generation: ZTronTabBarGeneration
    public let metrics: Metrics
    /// Width of the container the bar is laid out in.
    public let containerWidth: CGFloat
    /// The capsule's x origin and width inside the container.
    public let capsuleX: CGFloat
    public let capsuleWidth: CGFloat
    /// Width of every item (and of the selection lens).
    public let itemWidth: CGFloat
    /// Centre-to-centre distance between neighbouring items.
    public let stride: CGFloat
    public let count: Int

    public static let capsuleHeight: CGFloat = 62
    public static let innerInset: CGFloat = 4
    public static let itemHeight: CGFloat = 54
    public static let itemWidthNatural: CGFloat = 94

    public static func compute(containerWidth: CGFloat, count: Int, generation: ZTronTabBarGeneration,
                               metrics: Metrics = .phone) -> ZTronGlassBottomBarLayout {
        let n = max(count, 1)
        let naturalStride = metrics.naturalStride(count: n)
        let maxCapsule = max(containerWidth - 2 * metrics.edgeInset, 0)
        let naturalCapsule = naturalStride * CGFloat(n) + 2 * innerInset + (itemWidthNatural - naturalStride)
        if naturalCapsule < maxCapsule {
            return ZTronGlassBottomBarLayout(generation: generation, metrics: metrics, containerWidth: containerWidth,
                                             capsuleX: (containerWidth - naturalCapsule) / 2, capsuleWidth: naturalCapsule,
                                             itemWidth: itemWidthNatural, stride: naturalStride, count: n)
        }
        let inner = max(maxCapsule - 2 * innerInset, 0)
        let slot = inner / CGFloat(n)
        let overlap = metrics.compressedOverlap(count: n)
        let item: CGFloat
        if n <= 3 || !metrics.hasWideZones {
            item = min((inner - overlap) / CGFloat(n), naturalStride) + overlap
        } else if slot < 74 {
            let compressed = slot + overlap * CGFloat(n - 1) / CGFloat(n)
            item = generation == .glass26 ? min(compressed, 74) : compressed
        } else if slot < 84 {
            item = itemWidthNatural
        } else {
            item = slot + 10
        }
        let width = min(max(item, 0), inner)
        let stride = n > 1 ? (inner - width) / CGFloat(n - 1) : 0
        return ZTronGlassBottomBarLayout(generation: generation, metrics: metrics, containerWidth: containerWidth,
                                         capsuleX: metrics.edgeInset, capsuleWidth: maxCapsule,
                                         itemWidth: width, stride: stride, count: n)
    }

    /// Centre of item `index`, in container coordinates.
    public func center(of index: Int) -> CGFloat {
        capsuleX + Self.innerInset + itemWidth / 2 + CGFloat(index) * stride
    }

    /// Leading edge of item `index`, in container coordinates.
    public func minX(of index: Int) -> CGFloat {
        capsuleX + Self.innerInset + CGFloat(index) * stride
    }

    /// Spacing between item frames; negative when items overlap.
    public var itemSpacing: CGFloat { stride - itemWidth }
}
