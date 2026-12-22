#if os(iOS)
import SwiftUI

/// One slot of a bar: a tab, the synthesized "More" item, or a section shown as one item (iPad top bar).
enum ZTronTabBarItem<Selection: Hashable>: Identifiable {
    case tab(ZTronTabDescriptor<Selection>)
    case more
    /// A `ZTronTabSection`: `representative` is the member tab the cell selects.
    case section(ZTronTabSectionInfo, representative: ZTronTabDescriptor<Selection>)

    enum ID: Hashable {
        case tab(Selection)
        case more
        case section(String)
    }

    var id: ID {
        switch self {
        case .tab(let d): return .tab(d.value)
        case .more: return .more
        case .section(let info, _): return .section(info.key)
        }
    }

    var title: Text {
        switch self {
        case .tab(let d): return d.title
        case .more: return Text("More", bundle: .module)
        case .section(let info, _): return info.title
        }
    }

    var image: Image {
        switch self {
        case .tab(let d): return d.resolvedImage
        case .more: return Image(systemName: "ellipsis")
        case .section(_, let representative): return representative.resolvedImage
        }
    }

    var badge: ZTronTabBadge? {
        if case .tab(let d) = self { return d.badge }
        return nil
    }

    var role: ZTronTabRole? {
        if case .tab(let d) = self { return d.role }
        return nil
    }

    /// The tab value this item selects when tapped, if it is a tab.
    var selectionValue: Selection? {
        switch self {
        case .tab(let d): return d.value
        case .section(_, let representative): return representative.value
        case .more: return nil
        }
    }
}
#endif
