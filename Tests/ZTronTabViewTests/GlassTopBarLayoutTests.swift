import XCTest
@testable import ZTronTabView

/// Paging of the iPadOS 26+ top bar, against the native bar measured on an iPad (10th generation) at the default
/// text size: a cell is the 17 pt medium title plus 32, the capsule is the cells plus 4 on each side, capped at
/// 5/8 of the hosted width, and a page button replaces the 4 pt inset with 30.5 pt while there are more pages.
final class GlassTopBarLayoutTests: XCTestCase {
    private typealias Layout = ZTronGlassTopBarLayout
    /// Home, Library, Settings, Profile, Maps, Music, Photos as measured (78.5, 87, 97, 82.5, 75, 78.5, 87), then
    /// five cells summing to the rest of the native content width (985.5).
    private let catalog: [CGFloat] = [78.5, 87, 97, 82.5, 75, 78.5, 87, 73.5, 85, 80, 81.5, 80]

    private func layout(_ width: CGFloat, count: Int = 12, leading: CGFloat = 0, trailing: CGFloat = 0) -> Layout {
        Layout.compute(containerWidth: width, cellWidths: Array(catalog.prefix(count)), leadingWidth: leading, trailingWidth: trailing)
    }

    func testFiveTabsFitOnOnePage() {
        XCTAssertEqual(layout(820, count: 5).pages, [[0, 1, 2, 3, 4]])
        XCTAssertEqual(layout(820, count: 5).capsuleWidth, 428, accuracy: 0.01)                                    // n5
        XCTAssertEqual(layout(820, count: 5, trailing: Layout.searchWidth).capsuleWidth, 476.5, accuracy: 0.01)    // n5 + search
        XCTAssertEqual(layout(820, count: 5, leading: Layout.toggleWidth).capsuleWidth, 484, accuracy: 0.01)       // sidebarAdaptable
        XCTAssertEqual(layout(820, count: 4).capsuleWidth, 353, accuracy: 0.01)
    }

    func testTwelveTabsPageAtFiveEighthsOfTheHostedWidth() {
        let samples: [(width: CGFloat, page: [Int], capsule: CGFloat)] = [
            (820, [0, 1, 2, 3, 4], 454.5), (780, [0, 1, 2, 3, 4], 454.5), (760, [0, 1, 2, 3, 4], 454.5),
            (700, [0, 1, 2, 3], 379.5), (600, [0, 1, 2], 297), (560, [0, 1, 2], 297), (500, [0, 1, 2], 297),
            (450, [0, 1], 200), (400, [0, 1], 200),
            // Landscape (1180) and wide hosts: six cells, never seven (the 600 pt cap, not 5/8 of the width).
            (1180, [0, 1, 2, 3, 4, 5], 533), (1100, [0, 1, 2, 3, 4, 5], 533), (1000, [0, 1, 2, 3, 4, 5], 533), (900, [0, 1, 2, 3, 4, 5], 533),
        ]
        for sample in samples {
            let result = layout(sample.width)
            XCTAssertEqual(result.pages[0], sample.page, "page 0 at \(sample.width)")
            XCTAssertEqual(result.capsuleWidth, sample.capsule, accuracy: 0.01, "capsule at \(sample.width)")
            XCTAssertEqual(result.width(ofPage: 0), sample.capsule, accuracy: 0.01)
        }
        // Five tabs in 600 pt page too: three cells and the next-page button.
        XCTAssertEqual(layout(600, count: 5).pages[0], [0, 1, 2])
        XCTAssertEqual(layout(600, count: 5).capsuleWidth, 297, accuracy: 0.01)
        // Three tabs in 400 pt: two cells, then the third alone.
        XCTAssertEqual(layout(400, count: 3).pages, [[0, 1], [2]])
        XCTAssertEqual(layout(400, count: 3).capsuleWidth, 200, accuracy: 0.01)
    }

    func testSearchStaysOnEveryPage() {
        let result = layout(820, trailing: Layout.searchWidth)
        XCTAssertEqual(result.pages[0], [0, 1, 2, 3, 4])
        XCTAssertEqual(result.capsuleWidth, 503, accuracy: 0.01)                      // n12 + search
        XCTAssertEqual(result.width(ofPage: 1), 30.5 + 78.5 + 87 + 73.5 + 85 + 48.5 + 30.5, accuracy: 0.01)
        let landscape = layout(1180, trailing: Layout.searchWidth)
        XCTAssertEqual(landscape.pages[0], [0, 1, 2, 3, 4, 5])
        XCTAssertEqual(landscape.capsuleWidth, 581.5, accuracy: 0.01)                 // n12 + search at 1180
    }

    func testEveryCellLandsOnExactlyOnePage() {
        for width in stride(from: CGFloat(400), through: 1400, by: 50) {
            let result = layout(width, leading: Layout.toggleWidth, trailing: Layout.searchWidth)
            XCTAssertEqual(result.pages.flatMap { $0 }, Array(catalog.indices), "width \(width)")
            for index in catalog.indices {
                XCTAssertTrue(result.pages[result.page(containing: index)].contains(index))
            }
            for page in result.pages.indices where result.pages[page].count > 1 {
                XCTAssertLessThanOrEqual(result.width(ofPage: page), min(width * Layout.maximumWidthFraction, Layout.maximumWidth) + 0.01, "page \(page) at \(width)")
            }
        }
    }

    func testTopOffsetAndContentInsetFollowTheStatusBar() {
        XCTAssertEqual(Layout.topOffset(safeAreaTop: 32), 32)
        XCTAssertEqual(Layout.contentInset(safeAreaTop: 32), 96)   // list content starts at 96 under a 32 pt status bar
        XCTAssertEqual(Layout.topOffset(safeAreaTop: 0), 10)
        // iPadOS 18: the pill sits 5 pt under a 24 pt status bar and the list content starts at 88.
        XCTAssertEqual(Layout.topOffset(safeAreaTop: 24, metrics: .classic), 29)
        XCTAssertEqual(Layout.contentInset(safeAreaTop: 24, metrics: .classic), 88)
    }
}
