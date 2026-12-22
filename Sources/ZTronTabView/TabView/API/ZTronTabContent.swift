#if os(iOS)
public import SwiftUI

/// What `ZTronTabView` renders: a list of tab descriptors for the chrome, and the pages themselves.
///
/// Conformers are produced by `ZTronTabContentBuilder`: `ZTronTab`, `ZTronTabSection`, `ZTronTabForEach`
/// and the builder's own pair / optional / either nodes. The protocol is typed end to end, so no `AnyView`
/// is needed anywhere.
public protocol ZTronTabContent {
    associatedtype Selection: Hashable
    associatedtype Body: View

    /// Every tab in declaration order (section members carry their section).
    var ztronTabDescriptors: [ZTronTabDescriptor<Selection>] { get }

    /// The pages. Each `ZTronTab` renders its page only once it has been visited, then keeps it alive and
    /// hides it while another tab is selected, as UITabBarController keeps its child view controllers.
    func ztronTabBody(_ context: ZTronTabPageContext<Selection>) -> Body
}

/// What a page needs to know when it is rendered.
public struct ZTronTabPageContext<Selection: Hashable> {
    public let selection: Selection
    public let visited: Set<Selection>
    /// Tabs behind the compact bar's "More" item; their pages live in the More screen's navigation stack.
    public let overflow: Set<Selection>
    /// Whether this host renders the overflow pages (the More screen) or the others (the tab view itself).
    public let rendersOverflow: Bool

    public init(selection: Selection, visited: Set<Selection>, overflow: Set<Selection> = [], rendersOverflow: Bool = false) {
        self.selection = selection
        self.visited = visited
        self.overflow = overflow
        self.rendersOverflow = rendersOverflow
    }

    /// Whether the page for `value` is rendered by this host: visited, and on the right side of the More split.
    public func shows(_ value: Selection) -> Bool {
        visited.contains(value) && overflow.contains(value) == rendersOverflow
    }
}

// MARK: - Builder nodes

/// Two contents in sequence.
public struct _ZTronTabPair<First: ZTronTabContent, Second: ZTronTabContent>: ZTronTabContent
where First.Selection == Second.Selection {
    public typealias Selection = First.Selection
    let first: First
    let second: Second

    public var ztronTabDescriptors: [ZTronTabDescriptor<Selection>] {
        first.ztronTabDescriptors + second.ztronTabDescriptors
    }

    public func ztronTabBody(_ context: ZTronTabPageContext<Selection>) -> TupleView<(First.Body, Second.Body)> {
        TupleView((first.ztronTabBody(context), second.ztronTabBody(context)))
    }
}

/// An `if` without `else` inside the builder.
public struct _ZTronTabOptional<Wrapped: ZTronTabContent>: ZTronTabContent {
    public typealias Selection = Wrapped.Selection
    let wrapped: Wrapped?

    public var ztronTabDescriptors: [ZTronTabDescriptor<Selection>] { wrapped?.ztronTabDescriptors ?? [] }

    public func ztronTabBody(_ context: ZTronTabPageContext<Selection>) -> Wrapped.Body? {
        wrapped?.ztronTabBody(context)
    }
}

/// An `if` / `else` (or `switch`) inside the builder.
public struct _ZTronTabEither<First: ZTronTabContent, Second: ZTronTabContent>: ZTronTabContent
where First.Selection == Second.Selection {
    public typealias Selection = First.Selection
    enum Storage {
        case first(First)
        case second(Second)
    }
    let storage: Storage

    public var ztronTabDescriptors: [ZTronTabDescriptor<Selection>] {
        switch storage {
        case .first(let c): return c.ztronTabDescriptors
        case .second(let c): return c.ztronTabDescriptors
        }
    }

    @ViewBuilder
    public func ztronTabBody(_ context: ZTronTabPageContext<Selection>) -> some View {
        switch storage {
        case .first(let c): c.ztronTabBody(context)
        case .second(let c): c.ztronTabBody(context)
        }
    }
}

/// Nothing (an empty builder block).
public struct _ZTronTabEmpty<Selection: Hashable>: ZTronTabContent {
    public var ztronTabDescriptors: [ZTronTabDescriptor<Selection>] { [] }
    public func ztronTabBody(_ context: ZTronTabPageContext<Selection>) -> EmptyView { EmptyView() }
}

/// `ForEach` for tabs: one `ZTronTabContent` per element of a collection.
public struct ZTronTabForEach<Selection: Hashable, Data: RandomAccessCollection, ID: Hashable, Content: ZTronTabContent>: ZTronTabContent
where Content.Selection == Selection {
    let data: Data
    let id: KeyPath<Data.Element, ID>
    let content: (Data.Element) -> Content

    public init(_ data: Data, id: KeyPath<Data.Element, ID>, @ZTronTabContentBuilder<Selection> content: @escaping (Data.Element) -> Content) {
        self.data = data
        self.id = id
        self.content = content
    }

    public init(_ data: Data, @ZTronTabContentBuilder<Selection> content: @escaping (Data.Element) -> Content)
    where Data.Element: Identifiable, ID == Data.Element.ID {
        self.init(data, id: \.id, content: content)
    }

    public var ztronTabDescriptors: [ZTronTabDescriptor<Selection>] {
        data.flatMap { content($0).ztronTabDescriptors }
    }

    public func ztronTabBody(_ context: ZTronTabPageContext<Selection>) -> ForEach<Data, ID, Content.Body> {
        ForEach(data, id: id) { element in
            content(element).ztronTabBody(context)
        }
    }
}
#endif
