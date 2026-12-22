import SwiftUI

/// SwiftUI's own TabView, configured from the scenario. The reference for every comparison.
struct NativeHarness: View {
    let scenario: Scenario
    @State private var selection: Int

    init(scenario: Scenario) {
        self.scenario = scenario
        _selection = State(initialValue: scenario.select)
    }

    var body: some View {
        if #available(iOS 18.0, *) {
            modern
        } else {
            legacy
        }
    }

    @available(iOS 18.0, *)
    @ViewBuilder private var modern: some View {
        let tabView = TabView(selection: $selection) {
            ForEach(scenario.topLevel) { tab in
                Tab(tab.title, systemImage: tab.symbol, value: tab.id) {
                    PageContent(title: tab.title, background: scenario.background)
                }
                .badge(scenario.badgeCount(for: tab))
                .badge(scenario.badgeText(for: tab).map { Text($0) })
            }
            if scenario.sections {
                TabSection("Media") {
                    ForEach(scenario.sectioned) { tab in
                        Tab(tab.title, systemImage: tab.symbol, value: tab.id) {
                            PageContent(title: tab.title, background: scenario.background)
                        }
                    }
                }
            }
            if scenario.search {
                Tab(value: DemoTab.searchID, role: .search) {
                    PageContent(title: "Search", background: scenario.background)
                }
            }
        }
        switch scenario.style {
        case .automatic: tabView
        case .sidebarAdaptable:
            tabView.tabViewStyle(.sidebarAdaptable)
                .defaultAdaptableTabBarPlacement(scenario.sidebarOpen ? .sidebar : .automatic)
        case .tabBarOnly: tabView.tabViewStyle(.tabBarOnly)
        }
    }

    private var legacy: some View {
        TabView(selection: $selection) {
            ForEach(scenario.visibleTabs) { tab in
                PageContent(title: tab.title, background: scenario.background)
                    .tabItem { Label(tab.title, systemImage: tab.symbol) }
                    .tag(tab.id)
                    .badge(scenario.badgeCount(for: tab))
            }
        }
    }
}
