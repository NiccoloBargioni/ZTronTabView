import XCTest
@testable import ZTronTabView

/// The classic (iOS 15–18) bar's button frames, against UIKit's on an iPhone 15 at several hosted widths.
final class ClassicBottomBarLayoutTests: XCTestCase {
    private typealias Layout = ZTronClassicBottomBarLayout

    /// (container width, tabs) → (button x positions, button widths).
    private let samples: [(CGFloat, Int, [CGFloat], [CGFloat])] = [
        (393, 1, [2], [389]),
        (393, 2, [2, 199], [193, 192]),
        (393, 3, [2, 133, 264], [127, 127, 127]),
        (393, 4, [2, 100, 199, 297], [94, 95, 94, 94]),
        (393, 5, [2, 81, 159, 238, 316], [75, 74, 75, 74, 75]),
        (375, 5, [2, 77, 152, 227, 302], [71, 71, 71, 71, 71]),
        (340, 5, [2, 70, 138, 206, 274], [64, 64, 64, 64, 64]),
        (300, 5, [2, 62, 122, 182, 242], [56, 56, 56, 56, 56]),
    ]

    func testMatchesUIKitButtonFrames() {
        for (width, count, xs, widths) in samples {
            let layout = Layout.compute(containerWidth: width, count: count)
            XCTAssertEqual(layout.items.map(\.lowerBound), xs, "x at width \(width), \(count) tabs")
            XCTAssertEqual((0..<count).map(layout.width(of:)), widths, "widths at width \(width), \(count) tabs")
        }
    }

    func testButtonsStayInsideTheBar() {
        for width in stride(from: CGFloat(200), through: 500, by: 7) {
            for count in 1...5 {
                let layout = Layout.compute(containerWidth: width, count: count)
                XCTAssertEqual(layout.items.first?.lowerBound, 2)
                XCTAssertEqual(layout.items.last?.upperBound ?? 0, width - 2, accuracy: 0.5)
                for (a, b) in zip(layout.items, layout.items.dropFirst()) {
                    XCTAssertEqual(b.lowerBound - a.upperBound, 4, accuracy: 1, "gap at width \(width), \(count) tabs")
                }
            }
        }
    }

    /// Measured: iPhone 15 (3x) icon frame at 4.67 pt (28 pt tall) and label at 35.33; iPad 10th gen (2x) at 5.5 and 36.5.
    func testPixelRoundedItemMetricsByScale() {
        XCTAssertEqual(ZTronClassicBottomBarLayout.iconCenterY(displayScale: 3), 18.5)
        XCTAssertEqual(ZTronClassicBottomBarLayout.labelTop(displayScale: 3), 35.33)
        XCTAssertEqual(ZTronClassicBottomBarLayout.iconCenterY(displayScale: 2), 19.5)
        XCTAssertEqual(ZTronClassicBottomBarLayout.labelTop(displayScale: 2), 36.5)
    }
}
