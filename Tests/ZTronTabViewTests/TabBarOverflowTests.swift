import XCTest
@testable import ZTronTabView

/// "More" policy of the compact bar, as UITabBarController: five slots, the fifth becomes More when needed.
final class TabBarOverflowTests: XCTestCase {
    func testUpToFiveTabsFit() {
        for count in 1...5 {
            let overflow = ZTronTabBarOverflow.compute(count: count, searchIndex: nil, generation: .glass27)
            XCTAssertEqual(overflow.visible, Array(0..<count))
            XCTAssertFalse(overflow.hasMore)
            XCTAssertNil(overflow.bubble)
        }
    }

    func testSixTabsShowFourAndMore() {
        let overflow = ZTronTabBarOverflow.compute(count: 6, searchIndex: nil, generation: .glass27)
        XCTAssertEqual(overflow.visible, [0, 1, 2, 3])
        XCTAssertEqual(overflow.overflow, [4, 5])
    }

    func testIOS27KeepsSearchInTheCapsule() {
        // Four tabs plus search: five items. Five plus search: four, More (with Maps and Search behind it).
        var overflow = ZTronTabBarOverflow.compute(count: 5, searchIndex: 4, generation: .glass27)
        XCTAssertEqual(overflow.visible, [0, 1, 2, 3, 4])
        XCTAssertNil(overflow.bubble)
        overflow = ZTronTabBarOverflow.compute(count: 6, searchIndex: 5, generation: .glass27)
        XCTAssertEqual(overflow.visible, [0, 1, 2, 3])
        XCTAssertEqual(overflow.overflow, [4, 5])
    }

    func testIOS26GivesSearchABubbleWhenEverythingFits() {
        var overflow = ZTronTabBarOverflow.compute(count: 5, searchIndex: 4, generation: .glass26)
        XCTAssertEqual(overflow.visible, [0, 1, 2, 3])
        XCTAssertEqual(overflow.bubble, 4)
        XCTAssertFalse(overflow.hasMore)
        // Five tabs plus search no longer fit: the search tab becomes an ordinary sixth tab behind More.
        overflow = ZTronTabBarOverflow.compute(count: 6, searchIndex: 5, generation: .glass26)
        XCTAssertEqual(overflow.visible, [0, 1, 2, 3])
        XCTAssertEqual(overflow.overflow, [4, 5])
        XCTAssertNil(overflow.bubble)
    }
}
