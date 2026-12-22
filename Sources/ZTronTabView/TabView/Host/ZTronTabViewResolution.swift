#if os(iOS)
import SwiftUI

/// Which chrome a `ZTronTabView` draws, resolved from OS generation, size classes and the host's overrides.
enum ZTronTabChromeKind: Hashable {
    /// Liquid Glass capsule at the bottom, icon above label (iOS 26+, compact width, regular height).
    case glassStacked
    /// Liquid Glass capsule at the bottom, icon beside label (iOS 26+, compact height).
    case glassInline
    /// UIKit's 49 pt bar, icon above label (iOS 15–18, compact width).
    case classicStacked
    /// UIKit's 32 pt bar, icon beside label (iOS 15–18, compact height).
    case classicCompactInline
    /// UIKit's 50 pt bar with inline items (iPadOS 15–17).
    case classicPadBottom
    /// The floating top bar of iPadOS 18 (translucent) …
    case topClassic
    /// … and of iPadOS 26+ (Liquid Glass).
    case topGlass
    /// No bar.
    case none

    var isBottom: Bool {
        switch self {
        case .glassStacked, .glassInline, .classicStacked, .classicCompactInline, .classicPadBottom: return true
        default: return false
        }
    }

    var isTop: Bool { self == .topClassic || self == .topGlass }

    /// Bars with a limited number of slots and a "More" item: five on iPhone, eight in the iPad bottom bar of
    /// iPadOS 15–17; the iPad top bars page instead.
    var isCompactBar: Bool {
        switch self {
        case .glassStacked, .glassInline, .classicStacked, .classicCompactInline, .classicPadBottom: return true
        default: return false
        }
    }

    static func resolve(generation: ZTronTabBarGeneration,
                        horizontal: UserInterfaceSizeClass?, vertical: UserInterfaceSizeClass?,
                        placement: ZTronTabBarPlacement, visibility: Visibility) -> ZTronTabChromeKind {
        if visibility == .hidden { return .none }
        let padLayout: Bool
        switch placement {
        case .bottom: padLayout = false
        case .top: padLayout = true
        case .automatic: padLayout = horizontal == .regular && vertical == .regular
        }
        if padLayout {
            if generation.isGlass { return .topGlass }
            if #available(iOS 18.0, *) { return .topClassic }
            return .classicPadBottom
        }
        let compactHeight = vertical == .compact
        if generation.isGlass { return compactHeight ? .glassInline : .glassStacked }
        return compactHeight ? .classicCompactInline : .classicStacked
    }
}
#endif
