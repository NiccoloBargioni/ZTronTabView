#if os(iOS)
public import SwiftUI

/// A group of tabs, the counterpart of SwiftUI's `TabSection`.
///
/// On iPhone the member tabs appear in the bar like any other tab. On iPad (18+) the section is one item in the
/// top bar, titled with the section title, and a header with its members in the sidebar.
public struct ZTronTabSection<Selection: Hashable, Content: ZTronTabContent>: ZTronTabContent where Content.Selection == Selection {
    let info: ZTronTabSectionInfo
    let content: Content

    public init(_ titleKey: LocalizedStringKey, key: String? = nil, @ZTronTabContentBuilder<Selection> content: () -> Content) {
        self.info = ZTronTabSectionInfo(key: key ?? "\(titleKey)", title: Text(titleKey))
        self.content = content()
    }

    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, @ZTronTabContentBuilder<Selection> content: () -> Content) {
        self.info = ZTronTabSectionInfo(key: String(title), title: Text(title))
        self.content = content()
    }

    public var ztronTabDescriptors: [ZTronTabDescriptor<Selection>] {
        content.ztronTabDescriptors.map { descriptor in
            var copy = descriptor
            if copy.section == nil { copy.section = info }
            return copy
        }
    }

    public func ztronTabBody(_ context: ZTronTabPageContext<Selection>) -> Content.Body {
        content.ztronTabBody(context)
    }
}
#endif
