#if os(iOS)
public import SwiftUI

/// Which device family's metrics the bar uses. UIKit lays the compact bar out differently on an iPad in Split
/// View or Slide Over (tighter edge insets, a narrower item stride) than on an iPhone.
public enum ZTronTabBarIdiom: Hashable, Sendable {
    /// Guess from the container: a compact-width container on a 2× display taller than 700 pt is an iPad.
    case automatic
    case phone
    case pad

    /// The idiom the automatic rule picks for a container of `size` on a display of `displayScale`.
    public static func resolve(_ idiom: ZTronTabBarIdiom, containerSize: CGSize, displayScale: CGFloat) -> ZTronTabBarIdiom {
        switch idiom {
        case .phone, .pad: return idiom
        case .automatic:
            let tall = max(containerSize.width, containerSize.height) > 700
            return displayScale <= 2 && tall ? .pad : .phone
        }
    }
}

private struct ZTronTabBarIdiomKey: EnvironmentKey {
    static let defaultValue = ZTronTabBarIdiom.automatic
}

extension EnvironmentValues {
    public var ztronTabBarIdiom: ZTronTabBarIdiom {
        get { self[ZTronTabBarIdiomKey.self] }
        set { self[ZTronTabBarIdiomKey.self] = newValue }
    }
}

extension View {
    /// Tells a `ZTronTabView` below this view whether it runs on an iPhone or an iPad, when the automatic rule
    /// (2× display and a container taller than 700 pt → iPad) is not right for the host's layout.
    public func ztronTabBarIdiom(_ idiom: ZTronTabBarIdiom) -> some View {
        environment(\.ztronTabBarIdiom, idiom)
    }
}
#endif
