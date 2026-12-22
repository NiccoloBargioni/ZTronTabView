#if os(iOS)
public import SwiftUI

/// A badge shown on a tab, as `Tab.badge(_:)` does.
public enum ZTronTabBadge {
    /// A count. Zero means no badge, like SwiftUI.
    case count(Int)
    /// A short text.
    case text(Text)

    /// Whether there is anything to draw.
    var isVisible: Bool {
        if case .count(let n) = self { return n != 0 }
        return true
    }

    /// The badge content as text (`"99+"` style truncation is not applied by SwiftUI's TabView either).
    var label: Text {
        switch self {
        case .count(let n): return Text(verbatim: "\(n)")
        case .text(let t): return t
        }
    }

    /// What the badge adds to its tab's accessibility value, as UITabBar's buttons read: a count as "1 item" /
    /// "5 items", a text as itself.
    var accessibilityValue: Text {
        switch self {
        case .count(let n): return n == 1 ? Text("1 item", bundle: .module) : Text("\(n) items", bundle: .module)
        case .text(let t): return t
        }
    }
}
#endif
