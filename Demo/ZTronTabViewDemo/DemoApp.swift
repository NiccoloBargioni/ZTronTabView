import SwiftUI

@main
struct DemoApp: App {
    var body: some Scene {
        WindowGroup { RootView() }
    }
}

struct RootView: View {
    let scenario = Scenario.fromLaunchArguments()

    var body: some View {
        Group {
            switch scenario.engine {
            case .native: NativeHarness(scenario: scenario)
            case .ztron: ZTronHarness(scenario: scenario)
            case .calib: CalibrationScreen(page: UserDefaults.standard.string(forKey: "ZTCalib") ?? "text")
            case .probe: AccessibilityProbe()
            }
        }
        .modifier(ForcedCompactWidth(enabled: scenario.compact))
        .frame(width: scenario.width, height: scenario.height)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .preferredColorScheme(scenario.scheme)
        .tint(scenario.tint)
        .onAppear { if scenario.dump { HierarchyDump.schedule(after: scenario.dumpDelay) } }
    }
}

/// `-ZTCompact 1`: forces the compact horizontal size class (the iPad Split View / Slide Over layout) without
/// touching the inherited size class otherwise.
private struct ForcedCompactWidth: ViewModifier {
    let enabled: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if enabled {
            content.environment(\.horizontalSizeClass, .compact)
        } else {
            content
        }
    }
}
