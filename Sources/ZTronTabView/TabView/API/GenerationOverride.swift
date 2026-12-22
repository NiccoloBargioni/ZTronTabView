#if os(iOS)
public import SwiftUI

private struct ZTronTabBarGenerationKey: EnvironmentKey {
    static let defaultValue: ZTronTabBarGeneration? = nil
}

extension EnvironmentValues {
    /// Forces the bar to draw as a given OS generation (nil = the running OS). Meant for side-by-side checks.
    public var ztronTabBarGeneration: ZTronTabBarGeneration? {
        get { self[ZTronTabBarGenerationKey.self] }
        set { self[ZTronTabBarGenerationKey.self] = newValue }
    }
}

extension View {
    /// Forces the bar to draw as a given OS generation (nil = the running OS). Meant for side-by-side checks.
    public func ztronTabBarGeneration(_ generation: ZTronTabBarGeneration?) -> some View {
        environment(\.ztronTabBarGeneration, generation)
    }
}

extension ZTronTabBarGeneration {
    /// The generation of the running OS.
    public static var current: ZTronTabBarGeneration {
        if #available(iOS 27.0, *) { return .glass27 }
        if #available(iOS 26.0, *) { return .glass26 }
        return .classic
    }
}
#endif
