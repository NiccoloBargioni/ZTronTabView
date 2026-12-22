/// Which native design the bar reproduces. Each iOS generation changed the tab bar's look; the chrome picks the
/// generation of the running OS and lets the host override it (useful for side-by-side checks).
public enum ZTronTabBarGeneration: Hashable, Sendable, CaseIterable {
    /// iOS 15 – 18: UIKit's translucent full-width bar.
    case classic
    /// iOS 26.x: the first Liquid Glass bar (separate search bubble, wider item stride).
    case glass26
    /// iOS 27+: Liquid Glass with the search tab inside the capsule and the prominent tab role.
    case glass27

    /// Whether this generation uses Liquid Glass.
    public var isGlass: Bool { self != .classic }
}
