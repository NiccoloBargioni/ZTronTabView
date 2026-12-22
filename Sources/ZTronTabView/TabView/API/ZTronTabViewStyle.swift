/// How `ZTronTabView` lays out its bar, mirroring the `TabViewStyle` values that matter on iOS and iPadOS.
public enum ZTronTabViewStyle: Hashable, Sendable {
    /// SwiftUI's default: a bottom bar on iPhone and in compact widths; on iPad the bottom bar up to iPadOS 17
    /// and the floating top bar from iPadOS 18.
    case automatic
    /// Like `.automatic`, but on iPad (18+) the top bar carries a toggle that turns it into a sidebar.
    case sidebarAdaptable
    /// Always a tab bar, never a sidebar.
    case tabBarOnly
}

/// Where the bar goes when the host wants to override the size-class based decision.
public enum ZTronTabBarPlacement: Hashable, Sendable {
    /// Decide from the size classes: compact width (or compact height) → bottom bar; regular × regular → the
    /// iPad layout of the running OS.
    case automatic
    /// Force the iPhone layout (bottom bar).
    case bottom
    /// Force the iPad layout (bottom inline bar up to iOS 17, top bar from 18).
    case top
}
