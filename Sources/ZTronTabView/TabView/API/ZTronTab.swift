#if os(iOS)
public import SwiftUI

/// One tab: its label parts for the bar and its page. The counterpart of SwiftUI's `Tab`.
///
/// The page is built eagerly, exactly as `Tab` does, and rendered only once the tab has been selected for the
/// first time; from then on it stays alive (its `@State` survives) and is hidden while another tab is shown.
public struct ZTronTab<Selection: Hashable, Content: View>: ZTronTabContent {
    var descriptor: ZTronTabDescriptor<Selection>
    let content: Content

    init(descriptor: ZTronTabDescriptor<Selection>, content: Content) {
        self.descriptor = descriptor
        self.content = content
    }

    // MARK: Titles given as a localized key

    public init(_ titleKey: LocalizedStringKey, systemImage: String, value: Selection, role: ZTronTabRole? = nil,
                @ViewBuilder content: () -> Content) {
        self.init(descriptor: ZTronTabDescriptor(value: value, title: Text(titleKey), titleString: nil,
                                                 image: Image(systemName: systemImage), role: role, badge: nil, section: nil),
                  content: content())
    }

    public init(_ titleKey: LocalizedStringKey, image: String, value: Selection, role: ZTronTabRole? = nil,
                @ViewBuilder content: () -> Content) {
        self.init(descriptor: ZTronTabDescriptor(value: value, title: Text(titleKey), titleString: nil,
                                                 image: Image(image), role: role, badge: nil, section: nil),
                  content: content())
    }

    public init(_ titleKey: LocalizedStringKey, image: Image, value: Selection, role: ZTronTabRole? = nil,
                @ViewBuilder content: () -> Content) {
        self.init(descriptor: ZTronTabDescriptor(value: value, title: Text(titleKey), titleString: nil,
                                                 image: image, role: role, badge: nil, section: nil),
                  content: content())
    }

    // MARK: Titles given as a string

    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, systemImage: String, value: Selection, role: ZTronTabRole? = nil,
                                   @ViewBuilder content: () -> Content) {
        self.init(descriptor: ZTronTabDescriptor(value: value, title: Text(title), titleString: String(title),
                                                 image: Image(systemName: systemImage), role: role, badge: nil, section: nil),
                  content: content())
    }

    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, image: String, value: Selection, role: ZTronTabRole? = nil,
                                   @ViewBuilder content: () -> Content) {
        self.init(descriptor: ZTronTabDescriptor(value: value, title: Text(title), titleString: String(title),
                                                 image: Image(image), role: role, badge: nil, section: nil),
                  content: content())
    }

    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, image: Image, value: Selection, role: ZTronTabRole? = nil,
                                   @ViewBuilder content: () -> Content) {
        self.init(descriptor: ZTronTabDescriptor(value: value, title: Text(title), titleString: String(title),
                                                 image: image, role: role, badge: nil, section: nil),
                  content: content())
    }

    // MARK: Role-only tabs

    /// A tab defined by its role, as `Tab(value:role:content:)`. A `.search` tab gets the title "Search" and the
    /// `magnifyingglass` symbol.
    public init(value: Selection, role: ZTronTabRole, @ViewBuilder content: () -> Content) {
        let title: Text
        let titleString: String?
        switch role {
        case .search:
            title = Text("Search", bundle: .module)
            titleString = "Search"
        case .prominent:
            title = Text(verbatim: "")
            titleString = ""
        }
        self.init(descriptor: ZTronTabDescriptor(value: value, title: title, titleString: titleString,
                                                 image: nil, role: role, badge: nil, section: nil),
                  content: content())
    }

    // MARK: Badges

    /// A numeric badge; zero removes it, like `Tab.badge(_:)`.
    public func badge(_ count: Int) -> ZTronTab {
        var copy = self
        copy.descriptor.badge = count == 0 ? nil : .count(count)
        return copy
    }

    /// A text badge. Like SwiftUI's `Tab.badge(_:)`, `nil` leaves any badge set by an earlier modifier in place;
    /// use `badge(0)` to remove one.
    public func badge(_ text: Text?) -> ZTronTab {
        guard let text else { return self }
        var copy = self
        copy.descriptor.badge = .text(text)
        return copy
    }

    /// A text badge from a localized key.
    public func badge(_ key: LocalizedStringKey) -> ZTronTab {
        badge(Text(key))
    }

    /// A text badge from a string; an empty string leaves the badge unchanged, like `nil`.
    @_disfavoredOverload
    public func badge<S: StringProtocol>(_ text: S) -> ZTronTab {
        text.isEmpty ? badge(Text?.none) : badge(Text(text))
    }

    // MARK: ZTronTabContent

    public var ztronTabDescriptors: [ZTronTabDescriptor<Selection>] { [descriptor] }

    @ViewBuilder
    public func ztronTabBody(_ context: ZTronTabPageContext<Selection>) -> some View {
        if context.shows(descriptor.value) {
            content.modifier(ZTronTabPageModifier(isSelected: context.selection == descriptor.value))
        }
    }
}

/// Keeps a visited page alive while hiding it when it is not the selected one.
struct ZTronTabPageModifier: ViewModifier {
    let isSelected: Bool

    func body(content: Content) -> some View {
        content
            .environment(\.ztronTabIsSelected, isSelected)
            .zIndex(isSelected ? 1 : 0)
            .opacity(isSelected ? 1 : 0)
            .allowsHitTesting(isSelected)
            .accessibilityHidden(!isSelected)
    }
}
#endif
