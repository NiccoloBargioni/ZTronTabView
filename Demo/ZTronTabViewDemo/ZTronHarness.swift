import SwiftUI
import ZTronTabView

/// The same scenario rendered by ZTronTabView.
struct ZTronHarness: View {
    let scenario: Scenario
    @State private var selection: Int

    init(scenario: Scenario) {
        self.scenario = scenario
        _selection = State(initialValue: scenario.select)
    }

    var body: some View {
        ZTronTabView(selection: $selection) {
            ZTronTabForEach(scenario.topLevel) { tab in
                ZTronTab(tab.title, systemImage: tab.symbol, value: tab.id) {
                    PageContent(title: tab.title, background: scenario.background)
                }
                .badge(scenario.badgeCount(for: tab))
                .badge(scenario.badgeText(for: tab).map { Text($0) })
            }
            if scenario.sections {
                ZTronTabSection("Media") {
                    ZTronTabForEach(scenario.sectioned) { tab in
                        ZTronTab(tab.title, systemImage: tab.symbol, value: tab.id) {
                            PageContent(title: tab.title, background: scenario.background)
                        }
                    }
                }
            }
            if scenario.search {
                ZTronTab(value: DemoTab.searchID, role: .search) {
                    PageContent(title: "Search", background: scenario.background)
                }
            }
        }
        .ztronTabViewStyle(style)
        .ztronTabBarBackground(scenario.background == .list ? .visible : .automatic)
        .ztronDefaultAdaptableTabBarPlacement(scenario.sidebarOpen ? .sidebar : .automatic)
    }

    private var style: ZTronTabViewStyle {
        switch scenario.style {
        case .automatic: return .automatic
        case .sidebarAdaptable: return .sidebarAdaptable
        case .tabBarOnly: return .tabBarOnly
        }
    }
}
