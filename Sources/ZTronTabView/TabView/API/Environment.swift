#if os(iOS)
public import SwiftUI

private struct ZTronTabIsSelectedKey: EnvironmentKey {
    static let defaultValue = true
}

private struct ZTronTabViewStyleKey: EnvironmentKey {
    static let defaultValue = ZTronTabViewStyle.automatic
}

private struct ZTronTabBarPlacementKey: EnvironmentKey {
    static let defaultValue = ZTronTabBarPlacement.automatic
}

private struct ZTronTabBarVisibilityKey: EnvironmentKey {
    static let defaultValue = Visibility.automatic
}

private struct ZTronTabBarBackgroundKey: EnvironmentKey {
    static let defaultValue = Visibility.automatic
}

private struct ZTronDefaultAdaptableTabBarPlacementKey: EnvironmentKey {
    static let defaultValue = ZTronAdaptableTabBarPlacement.automatic
}

/// Where a `sidebarAdaptable` tab view starts out on iPad, the counterpart of `AdaptableTabBarPlacement`.
public enum ZTronAdaptableTabBarPlacement: Hashable, Sendable {
    /// The sidebar beside the content in containers wider than 1024 pt, the bar otherwise (what UIKit does).
    case automatic
    case sidebar
    case tabBar
}

extension EnvironmentValues {
    /// `true` inside the page of the selected tab, `false` inside a page that is kept alive but hidden.
    /// Pages that need "appear / disappear" semantics per selection can observe this value.
    public var ztronTabIsSelected: Bool {
        get { self[ZTronTabIsSelectedKey.self] }
        set { self[ZTronTabIsSelectedKey.self] = newValue }
    }

    public var ztronTabViewStyle: ZTronTabViewStyle {
        get { self[ZTronTabViewStyleKey.self] }
        set { self[ZTronTabViewStyleKey.self] = newValue }
    }

    public var ztronTabBarPlacement: ZTronTabBarPlacement {
        get { self[ZTronTabBarPlacementKey.self] }
        set { self[ZTronTabBarPlacementKey.self] = newValue }
    }

    /// `.hidden` removes the bar (the counterpart of `.toolbar(.hidden, for: .tabBar)`).
    public var ztronTabBarVisibility: Visibility {
        get { self[ZTronTabBarVisibilityKey.self] }
        set { self[ZTronTabBarVisibilityKey.self] = newValue }
    }

    /// Background of the classic (iOS 15–18) bar: UIKit shows its material and hairline only while scrollable
    /// content extends under the bar, and nothing at the scroll edge. Without UIKit's scroll observation the bar
    /// cannot tell, so `.automatic` draws nothing (the scroll-edge look); pass `.visible` for pages whose content
    /// scrolls under the bar, as you would `toolbarBackground(.visible, for: .tabBar)`. The Liquid Glass bars
    /// (iOS 26+) ignore this.
    public var ztronTabBarBackground: Visibility {
        get { self[ZTronTabBarBackgroundKey.self] }
        set { self[ZTronTabBarBackgroundKey.self] = newValue }
    }

    /// Whether a `sidebarAdaptable` tab view starts with its sidebar or its bar (iPad).
    public var ztronDefaultAdaptableTabBarPlacement: ZTronAdaptableTabBarPlacement {
        get { self[ZTronDefaultAdaptableTabBarPlacementKey.self] }
        set { self[ZTronDefaultAdaptableTabBarPlacementKey.self] = newValue }
    }
}

extension View {
    /// The counterpart of `tabViewStyle(_:)` for a `ZTronTabView` below this view.
    public func ztronTabViewStyle(_ style: ZTronTabViewStyle) -> some View {
        environment(\.ztronTabViewStyle, style)
    }

    /// Overrides where the bar is placed; `.automatic` follows the size classes like SwiftUI.
    public func ztronTabBarPlacement(_ placement: ZTronTabBarPlacement) -> some View {
        environment(\.ztronTabBarPlacement, placement)
    }

    /// Shows or hides the bar of a `ZTronTabView` below this view, the counterpart of `toolbar(_:for: .tabBar)`.
    public func ztronTabBarVisibility(_ visibility: Visibility) -> some View {
        environment(\.ztronTabBarVisibility, visibility)
    }

    /// Like `toolbarBackground(_:for: .tabBar)`: whether the classic bar draws its material. See
    /// `EnvironmentValues.ztronTabBarBackground`.
    public func ztronTabBarBackground(_ visibility: Visibility) -> some View {
        environment(\.ztronTabBarBackground, visibility)
    }

    /// The counterpart of `defaultAdaptableTabBarPlacement(_:)`: where a `sidebarAdaptable` tab view starts.
    public func ztronDefaultAdaptableTabBarPlacement(_ placement: ZTronAdaptableTabBarPlacement) -> some View {
        environment(\.ztronDefaultAdaptableTabBarPlacement, placement)
    }
}
#endif
