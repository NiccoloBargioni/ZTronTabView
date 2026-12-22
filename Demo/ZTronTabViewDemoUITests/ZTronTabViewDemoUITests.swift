import XCTest

/// Behavioural checks of `ZTronTabView` through the demo (`-ZTEngine ztron`): pages switch with the bar, the
/// selection binding is honoured, and six or more tabs go behind a "More" item that lists them.
final class ZTronTabViewDemoUITests: XCTestCase {
    /// Launch can take a while on a loaded CI machine; later waits are shorter.
    private let launchTimeout: TimeInterval = 60
    private let timeout: TimeInterval = 15

    private func launch(_ arguments: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-ZTEngine", "ztron"] + arguments
        app.launch()
        return app
    }

    private func tab(_ app: XCUIApplication, _ title: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label == %@", title)).firstMatch
    }

    func testTappingATabShowsItsPageAndHidesTheOthers() {
        let app = launch(["-ZTTabs", "5"])
        XCTAssertTrue(app.otherElements["page-Home"].waitForExistence(timeout: launchTimeout))
        tab(app, "Library").tap()
        XCTAssertTrue(app.otherElements["page-Library"].waitForExistence(timeout: timeout))
        // A hidden page is out of the accessibility runtime's tree (an inspector no longer lists it); XCUITest still
        // snapshots it, so hittability is what it can check.
        XCTAssertTrue(app.otherElements["page-Library"].isHittable)
        XCTAssertFalse(app.otherElements["page-Home"].isHittable, "hidden pages are not reachable")
        XCTAssertTrue(tab(app, "Library").isSelected)
        XCTAssertFalse(tab(app, "Home").isSelected)
    }

    func testInitialSelectionComesFromTheBinding() {
        let app = launch(["-ZTTabs", "5", "-ZTSelect", "2"])
        XCTAssertTrue(app.otherElements["page-Settings"].waitForExistence(timeout: launchTimeout))
        XCTAssertTrue(tab(app, "Settings").isSelected)
    }

    func testSevenTabsShowFourAndMore() throws {
        let app = launch(["-ZTTabs", "7"])
        XCTAssertTrue(app.otherElements["page-Home"].waitForExistence(timeout: launchTimeout))
        guard UIDevice.current.userInterfaceIdiom == .phone else { throw XCTSkip("iPad bars page instead of overflowing") }
        XCTAssertTrue(tab(app, "More").exists)
        XCTAssertFalse(tab(app, "Maps").exists, "the fifth tab is behind More")
        tab(app, "More").tap()
        let row = app.buttons.matching(NSPredicate(format: "label == %@", "Maps")).firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: timeout))
        row.tap()
        XCTAssertTrue(app.otherElements["page-Maps"].waitForExistence(timeout: timeout))
        XCTAssertTrue(tab(app, "More").isSelected, "an overflow tab keeps More highlighted")
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(row.waitForExistence(timeout: timeout), "back returns to the list")
    }

    func testSidebarAdaptableStyleOffersASidebarOnIPad() throws {
        guard UIDevice.current.userInterfaceIdiom == .pad else { throw XCTSkip("iPad only") }
        let app = launch(["-ZTTabs", "8", "-ZTSections", "1", "-ZTStyle", "sidebarAdaptable"])
        XCTAssertTrue(app.otherElements["page-Home"].waitForExistence(timeout: launchTimeout))
        let toggle = app.buttons["Toggle Sidebar"].firstMatch
        guard toggle.waitForExistence(timeout: timeout) else { throw XCTSkip("no sidebar toggle on this OS") }
        toggle.tap()
        XCTAssertTrue(app.otherElements["Sidebar"].waitForExistence(timeout: timeout))
        app.buttons.matching(NSPredicate(format: "label == %@", "Maps")).firstMatch.tap()
        XCTAssertTrue(app.otherElements["page-Maps"].waitForExistence(timeout: timeout))
    }
}
