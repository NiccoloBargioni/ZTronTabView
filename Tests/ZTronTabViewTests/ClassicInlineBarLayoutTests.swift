import XCTest
@testable import ZTronTabView

/// The classic bar's inline (landscape) button frames against UIKit's on an iPhone 15 (iOS 18.6), given the
/// measured content widths (icon frame + 6 + label): Home 63.67, Library 70.67, Settings 74.67, Profile 62.33,
/// Maps 58.67, More 53.33. UIKit's own rounding of the fractional parts is not reproduced exactly, so frames
/// are checked to within a point and the group's span to within two (UIKit's content widths differ from the
/// measured frames by fractions of a point).
final class ClassicInlineBarLayoutTests: XCTestCase {
    private typealias Layout = ZTronClassicInlineBarLayout
    private let home: CGFloat = 63.67, library: CGFloat = 70.67, settings: CGFloat = 74.67
    private let profile: CGFloat = 62.33, maps: CGFloat = 58.67, more: CGFloat = 53.33

    private func check(_ layout: Layout, xs: [CGFloat], widths: [CGFloat], file: StaticString = #filePath, line: UInt = #line) {
        for (index, (x, width)) in zip(xs, widths).enumerated() {
            XCTAssertEqual(layout.minX(of: index), x, accuracy: 2, "x of item \(index)", file: file, line: line)
            XCTAssertEqual(layout.width(of: index), width, accuracy: 1, "width of item \(index)", file: file, line: line)
        }
        let span = layout.items.last!.upperBound - layout.items.first!.lowerBound
        let nativeSpan = xs.last! + widths.last! - xs.first!
        XCTAssertEqual(span, nativeSpan, accuracy: 2, "span", file: file, line: line)
    }

    func testFiveTabsAt852() {
        check(Layout.compute(containerWidth: 852, contentWidths: [home, library, settings, profile, maps]),
              xs: [45, 196, 353, 515, 664], widths: [147, 153, 158, 145, 142])
    }

    func testFourTabsAndMoreAt852() {
        check(Layout.compute(containerWidth: 852, contentWidths: [home, library, settings, profile, more]),
              xs: [45, 197, 355, 518, 668], widths: [148, 154, 159, 146, 138])
    }

    func testThreeTabs() {
        check(Layout.compute(containerWidth: 852, contentWidths: [home, library, settings]),
              xs: [82, 307, 538], widths: [221, 227, 232])
        check(Layout.compute(containerWidth: 600, contentWidths: [home, library, settings]),
              xs: [50, 212, 380], widths: [158, 164, 169])
    }

    func testNarrowerHosts() {
        check(Layout.compute(containerWidth: 700, contentWidths: [home, library, settings, profile, maps]),
              xs: [32, 158, 290, 427, 551], widths: [122, 128, 133, 120, 117])
        check(Layout.compute(containerWidth: 600, contentWidths: [home, library, settings, profile, maps]),
              xs: [24, 133, 248, 368, 475], widths: [105, 111, 116, 103, 100])
    }

    func testOneTabIsCentredWithHalfTheWidthSpare() {
        let layout = Layout.compute(containerWidth: 852, contentWidths: [home])
        XCTAssertEqual(layout.minX(of: 0), 199, accuracy: 1)
        XCTAssertEqual(layout.width(of: 0), 454, accuracy: 1)
    }

    /// iPad (10th generation), iPadOS 17.5, 820 pt: five buttons 145, 151, 154, 142, 137 wide from x 37 (UIKit's
    /// content widths: image view + 6 + label).
    func testPadBottomBarFiveTabs() {
        let layout = ZTronClassicInlineBarLayout.compute(containerWidth: 820, contentWidths: [75.5, 82, 85.5, 72.5, 68.5])
        let expectedX: [CGFloat] = [37, 186, 341, 499, 645]
        let expectedW: [CGFloat] = [145, 151, 154, 142, 137]
        for i in 0..<5 {
            XCTAssertEqual(layout.minX(of: i), expectedX[i], accuracy: 2, "x of \(i)")
            XCTAssertEqual(layout.width(of: i), expectedW[i], accuracy: 2, "width of \(i)")
        }
        XCTAssertEqual(ZTronClassicInlineBarLayout.Metrics.padBottom.barHeight, 45)
        XCTAssertEqual(ZTronClassicBottomBarLayout.barHeight(pad: true), 45)
        XCTAssertEqual(ZTronTabBarOverflow.compute(count: 12, searchIndex: nil, generation: .classic, maximumVisible: 8).visible.count, 7)
        XCTAssertEqual(ZTronTabBarOverflow.compute(count: 8, searchIndex: nil, generation: .classic, maximumVisible: 8).overflow, [])
    }
}
