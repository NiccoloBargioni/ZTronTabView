import XCTest
@testable import ZTronTabView

/// Geometry of the Liquid Glass bottom bar against the frames UIKit lays out (iOS 27.0 view-hierarchy dumps).
final class GlassBottomBarLayoutTests: XCTestCase {
    typealias Layout = ZTronGlassBottomBarLayout

    /// (container width, tabs) → (capsule x, capsule width, item width, stride), as dumped from the native bar.
    private let samples: [(CGFloat, Int, CGFloat, CGFloat, CGFloat, CGFloat)] = [
        (393, 1, 145.5, 102, 94, 86),
        (393, 2, 102.5, 188, 94, 86), (200, 2, 21, 158, 79, 71), (220, 2, 21, 178, 89, 81),
        (393, 3, 59.5, 274, 94, 86), (260, 3, 21, 218, 75.33, 67.33), (300, 3, 21, 258, 88.67, 80.67), (310, 3, 21, 268, 92, 84),
        (300, 4, 21, 258, 77.5, 57.5), (345, 4, 21, 303, 88.75, 68.75), (350, 4, 21, 308, 94, 68.67),
        (375, 4, 21, 333, 94, 77), (385, 4, 21, 343, 94, 80.33), (387, 4, 21, 345, 94.25, 80.92),
        (393, 4, 21, 351, 95.75, 82.42), (402, 4, 21, 360, 98, 84.67),
        (300, 5, 21, 258, 66, 46), (375, 5, 21, 333, 81, 61), (393, 5, 21, 351, 84.6, 64.6),
    ]

    func testMatchesTheNativeFrames() {
        for (width, count, capsuleX, capsule, item, stride) in samples {
            let layout = Layout.compute(containerWidth: width, count: count, generation: .glass27)
            let label = "width \(width), \(count) tabs"
            XCTAssertEqual(layout.capsuleX, capsuleX, accuracy: 0.02, label)
            XCTAssertEqual(layout.capsuleWidth, capsule, accuracy: 0.02, label)
            XCTAssertEqual(layout.itemWidth, item, accuracy: 0.02, label)
            XCTAssertEqual(layout.stride, stride, accuracy: 0.02, label)
        }
    }

    /// iPad idiom (compact width on an iPad): (container width, tabs) → (capsule x, capsule width, item, stride).
    private let padSamples: [(CGFloat, Int, CGFloat, CGFloat, CGFloat, CGFloat)] = [
        (240, 2, 26, 188, 94, 86), (300, 3, 13, 274, 94, 86),
        (300, 4, 10, 280, 80, 64), (340, 4, 10, 320, 90, 74), (360, 4, 12, 336, 94, 78), (400, 4, 32, 336, 94, 78),
        (300, 5, 10, 280, 67.2, 51.2), (400, 5, 10, 380, 87.2, 71.2), (420, 5, 10, 400, 91.2, 75.2), (440, 5, 13, 414, 94, 78),
        (820, 5, 203, 414, 94, 78),
    ]

    func testMatchesTheNativeFramesOnIPad() {
        for (width, count, capsuleX, capsule, item, stride) in padSamples {
            let layout = Layout.compute(containerWidth: width, count: count, generation: .glass27, metrics: .pad)
            let label = "iPad width \(width), \(count) tabs"
            XCTAssertEqual(layout.capsuleX, capsuleX, accuracy: 0.02, label)
            XCTAssertEqual(layout.capsuleWidth, capsule, accuracy: 0.02, label)
            XCTAssertEqual(layout.itemWidth, item, accuracy: 0.02, label)
            XCTAssertEqual(layout.stride, stride, accuracy: 0.02, label)
        }
    }

    /// iOS 26.5 caps the compressed item at 74 pt: (container width, tabs) → (item, stride).
    func testIOS26CapsCompressedItems() {
        let samples: [(CGFloat, Int, CGFloat, CGFloat)] = [
            (300, 4, 74, 58.67), (340, 4, 74, 72), (360, 4, 94, 72), (393, 4, 95.75, 82.42),
            (300, 5, 66, 46), (340, 5, 74, 54), (375, 5, 74, 62.75), (393, 5, 74, 67.25), (393, 3, 94, 86),
        ]
        for (width, count, item, stride) in samples {
            let layout = Layout.compute(containerWidth: width, count: count, generation: .glass26)
            XCTAssertEqual(layout.itemWidth, item, accuracy: 0.02, "iOS 26, width \(width), \(count) tabs")
            XCTAssertEqual(layout.stride, stride, accuracy: 0.02, "iOS 26, width \(width), \(count) tabs")
        }
    }

    func testFirstAndLastItemsTouchTheInnerInset() {
        for width in stride(from: CGFloat(150), through: 1024, by: 3) {
            for count in 1...5 {
                let layout = Layout.compute(containerWidth: width, count: count, generation: .glass27)
                XCTAssertLessThanOrEqual(layout.capsuleWidth, width - 42 + 0.01)
                XCTAssertEqual(layout.minX(of: 0), layout.capsuleX + 4, accuracy: 0.01)
                XCTAssertEqual(layout.minX(of: count - 1) + layout.itemWidth, layout.capsuleX + layout.capsuleWidth - 4, accuracy: 0.01)
            }
        }
    }

    func testMoreThanFiveTabsLayOutLikeFive() {
        let five = Layout.compute(containerWidth: 393, count: 5, generation: .glass27)
        XCTAssertEqual(five.itemWidth, 84.6, accuracy: 0.01)
        XCTAssertEqual(five.center(of: 4), 25 + 343 - 42.3, accuracy: 0.01)
    }
}
