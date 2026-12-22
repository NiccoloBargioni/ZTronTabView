#if os(iOS)
public import SwiftUI

/// What the chrome knows about one tab: identity, label parts, badge, role and the section it belongs to.
/// Built by `ZTronTab` and collected through `ZTronTabContent.ztronTabDescriptors`.
public struct ZTronTabDescriptor<Selection: Hashable>: Identifiable {
    public var id: Selection { value }
    public let value: Selection
    /// The label title. For a `.search` tab without an explicit title this is "Search".
    public let title: Text
    /// The plain title when it was given as a `String`, used for accessibility and for width measurement.
    public let titleString: String?
    /// The label image. `nil` only for a `.search` tab without an explicit image (the chrome draws `magnifyingglass`).
    public let image: Image?
    public let role: ZTronTabRole?
    public var badge: ZTronTabBadge?
    /// The enclosing `ZTronTabSection`, if any.
    public var section: ZTronTabSectionInfo?

    /// The image to draw: the declared one, or the role's default.
    var resolvedImage: Image {
        if let image { return image }
        switch role {
        case .search: return Image(systemName: "magnifyingglass")
        default: return Image(systemName: "questionmark")
        }
    }
}

/// A `ZTronTabSection` as seen by the chrome: a stable key plus the title shown as a sidebar header
/// (iPadOS 18+) or as the single tab-bar item that stands for the whole section.
public struct ZTronTabSectionInfo: Hashable {
    public let key: String
    public let title: Text

    public init(key: String, title: Text) {
        self.key = key
        self.title = title
    }

    public static func == (lhs: ZTronTabSectionInfo, rhs: ZTronTabSectionInfo) -> Bool { lhs.key == rhs.key }
    public func hash(into hasher: inout Hasher) { hasher.combine(key) }
}
#endif
