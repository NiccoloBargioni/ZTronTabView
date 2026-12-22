/// The role a tab plays in the bar, mirroring SwiftUI's `TabRole`.
public enum ZTronTabRole: Hashable, Sendable {
    /// The search tab: default title "Search", symbol `magnifyingglass`, pinned at the trailing end of the bar.
    /// On iOS 26 the bar shows it in its own circular glass button; iOS 27 keeps it inside the main capsule.
    case search
    /// iOS 27's prominent tab, drawn in a separate trailing glass bubble. Treated as a regular tab on earlier releases.
    case prominent
}
