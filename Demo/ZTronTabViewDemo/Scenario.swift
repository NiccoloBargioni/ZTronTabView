import SwiftUI

/// One demo configuration, read from launch arguments (`-ZTEngine native -ZTTabs 7 ...`), so the same
/// screen can be rendered by SwiftUI's TabView ("native") and by ZTronTabView ("ztron") for pixel comparison.
struct Scenario {
    enum Engine: String { case native, ztron, calib, probe }
    enum Style: String { case automatic, sidebarAdaptable, tabBarOnly }
    enum Background: String { case plain, photo, list }

    var engine: Engine = .native
    var tabs: Int = 5
    var style: Style = .automatic
    var scheme: ColorScheme? = nil
    var tint: Color? = nil
    var badge: Bool = false
    /// `-ZTBadgeAll 1` puts a count badge (id + 1) on every tab, to sample badge placement per icon.
    var badgeAll: Bool = false
    var background: Background = .plain
    var sections: Bool = false
    var search: Bool = false
    var select: Int = 0
    var sidebarOpen: Bool = false
    /// `-ZTWidth 320 -ZTHeight 600` host the tab view in a fixed frame to probe the layout at other sizes.
    var width: CGFloat? = nil
    var height: CGFloat? = nil
    var dump: Bool = false
    /// `-ZTCompact 1` forces the compact horizontal size class (iPhone layout on an iPad window).
    var compact: Bool = false
    /// `-ZTDumpDelay 8` waits that long before dumping, leaving time to interact with the bar first.
    var dumpDelay: Double = 2.5

    static func fromLaunchArguments(_ defaults: UserDefaults = .standard) -> Scenario {
        var s = Scenario()
        if let v = defaults.string(forKey: "ZTEngine"), let e = Engine(rawValue: v) { s.engine = e }
        if defaults.object(forKey: "ZTTabs") != nil { s.tabs = max(1, min(defaults.integer(forKey: "ZTTabs"), DemoTab.catalog.count)) }
        if let v = defaults.string(forKey: "ZTStyle"), let e = Style(rawValue: v) { s.style = e }
        switch defaults.string(forKey: "ZTScheme") {
        case "dark": s.scheme = .dark
        case "light": s.scheme = .light
        default: break
        }
        switch defaults.string(forKey: "ZTTint") {
        case "red": s.tint = .red
        case "green": s.tint = .green
        case "orange": s.tint = .orange
        case "purple": s.tint = .purple
        case "pink": s.tint = .pink
        default: break
        }
        s.badge = defaults.bool(forKey: "ZTBadge")
        s.badgeAll = defaults.bool(forKey: "ZTBadgeAll")
        if let v = defaults.string(forKey: "ZTBackground"), let e = Background(rawValue: v) { s.background = e }
        s.sections = defaults.bool(forKey: "ZTSections")
        s.search = defaults.bool(forKey: "ZTSearch")
        if defaults.object(forKey: "ZTSelect") != nil { s.select = defaults.integer(forKey: "ZTSelect") }
        s.sidebarOpen = defaults.bool(forKey: "ZTSidebarOpen")
        if defaults.object(forKey: "ZTWidth") != nil { s.width = CGFloat(defaults.double(forKey: "ZTWidth")) }
        if defaults.object(forKey: "ZTHeight") != nil { s.height = CGFloat(defaults.double(forKey: "ZTHeight")) }
        s.dump = defaults.bool(forKey: "ZTDump")
        s.compact = defaults.bool(forKey: "ZTCompact")
        if defaults.object(forKey: "ZTDumpDelay") != nil { s.dumpDelay = defaults.double(forKey: "ZTDumpDelay") }
        return s
    }

    var visibleTabs: [DemoTab] { Array(DemoTab.catalog.prefix(tabs)) }
    /// With `-ZTSections 1`, the first three tabs stay top-level and the rest form one "Media" section.
    var topLevel: [DemoTab] { sections ? Array(visibleTabs.prefix(3)) : visibleTabs }
    var sectioned: [DemoTab] { sections ? Array(visibleTabs.dropFirst(3)) : [] }
}

struct DemoTab: Identifiable, Hashable {
    let id: Int
    let title: String
    let symbol: String

    static let catalog: [DemoTab] = [
        DemoTab(id: 0, title: "Home", symbol: "house"),
        DemoTab(id: 1, title: "Library", symbol: "books.vertical"),
        DemoTab(id: 2, title: "Settings", symbol: "gear"),
        DemoTab(id: 3, title: "Profile", symbol: "person.crop.circle"),
        DemoTab(id: 4, title: "Maps", symbol: "map"),
        DemoTab(id: 5, title: "Music", symbol: "music.note"),
        DemoTab(id: 6, title: "Photos", symbol: "photo"),
        DemoTab(id: 7, title: "Store", symbol: "bag"),
        DemoTab(id: 8, title: "Messages", symbol: "message"),
        DemoTab(id: 9, title: "Calendar", symbol: "calendar"),
        DemoTab(id: 10, title: "Weather", symbol: "cloud.sun"),
        DemoTab(id: 11, title: "Notes", symbol: "note.text"),
    ]
    static let searchID = 100

    /// Badge used by `-ZTBadge 1`: a count on Library, a text badge on Profile.
    var badgeCount: Int? { id == 1 ? 3 : nil }
    var badgeText: String? { id == 3 ? "New" : nil }
}

extension Scenario {
    /// The count badge a tab gets in this scenario (0 = none).
    func badgeCount(for tab: DemoTab) -> Int {
        if badgeAll { return tab.id + 1 }
        return badge ? tab.badgeCount ?? 0 : 0
    }

    /// The text badge a tab gets in this scenario.
    func badgeText(for tab: DemoTab) -> String? {
        badge && !badgeAll ? tab.badgeText : nil
    }
}
