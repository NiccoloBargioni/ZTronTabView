#if os(iOS)

/// The result builder behind `ZTronTabView { ... }`, typed like SwiftUI's `TabContentBuilder<Value>`.
/// Up to ten statements per block (nest `ZTronTabSection` / `ZTronTabForEach` for more); `if`, `if/else`
/// and `switch` are supported. `if #available` is not: it would need type erasure, which this package bans.
@resultBuilder
public struct ZTronTabContentBuilder<Selection: Hashable> {
    public static func buildExpression<C: ZTronTabContent>(_ content: C) -> C where C.Selection == Selection { content }

    public static func buildBlock() -> _ZTronTabEmpty<Selection> { _ZTronTabEmpty() }

    public static func buildBlock<C: ZTronTabContent>(_ c: C) -> C where C.Selection == Selection { c }

    public static func buildBlock<C0: ZTronTabContent, C1: ZTronTabContent>(_ c0: C0, _ c1: C1)
    -> _ZTronTabPair<C0, C1> where C0.Selection == Selection, C1.Selection == Selection {
        _ZTronTabPair(first: c0, second: c1)
    }

    public static func buildBlock<C0: ZTronTabContent, C1: ZTronTabContent, C2: ZTronTabContent>(_ c0: C0, _ c1: C1, _ c2: C2)
    -> _ZTronTabPair<C0, _ZTronTabPair<C1, C2>> where C0.Selection == Selection, C1.Selection == Selection, C2.Selection == Selection {
        _ZTronTabPair(first: c0, second: buildBlock(c1, c2))
    }

    public static func buildBlock<C0: ZTronTabContent, C1: ZTronTabContent, C2: ZTronTabContent, C3: ZTronTabContent>(
        _ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3
    ) -> _ZTronTabPair<C0, _ZTronTabPair<C1, _ZTronTabPair<C2, C3>>>
    where C0.Selection == Selection, C1.Selection == Selection, C2.Selection == Selection, C3.Selection == Selection {
        _ZTronTabPair(first: c0, second: buildBlock(c1, c2, c3))
    }

    public static func buildBlock<C0: ZTronTabContent, C1: ZTronTabContent, C2: ZTronTabContent, C3: ZTronTabContent, C4: ZTronTabContent>(
        _ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4
    ) -> _ZTronTabPair<C0, _ZTronTabPair<C1, _ZTronTabPair<C2, _ZTronTabPair<C3, C4>>>>
    where C0.Selection == Selection, C1.Selection == Selection, C2.Selection == Selection, C3.Selection == Selection,
          C4.Selection == Selection {
        _ZTronTabPair(first: c0, second: buildBlock(c1, c2, c3, c4))
    }

    public static func buildBlock<C0: ZTronTabContent, C1: ZTronTabContent, C2: ZTronTabContent, C3: ZTronTabContent,
                                  C4: ZTronTabContent, C5: ZTronTabContent>(
        _ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5
    ) -> _ZTronTabPair<C0, _ZTronTabPair<C1, _ZTronTabPair<C2, _ZTronTabPair<C3, _ZTronTabPair<C4, C5>>>>>
    where C0.Selection == Selection, C1.Selection == Selection, C2.Selection == Selection, C3.Selection == Selection,
          C4.Selection == Selection, C5.Selection == Selection {
        _ZTronTabPair(first: c0, second: buildBlock(c1, c2, c3, c4, c5))
    }

    public static func buildBlock<C0: ZTronTabContent, C1: ZTronTabContent, C2: ZTronTabContent, C3: ZTronTabContent,
                                  C4: ZTronTabContent, C5: ZTronTabContent, C6: ZTronTabContent>(
        _ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6
    ) -> _ZTronTabPair<C0, _ZTronTabPair<C1, _ZTronTabPair<C2, _ZTronTabPair<C3, _ZTronTabPair<C4, _ZTronTabPair<C5, C6>>>>>>
    where C0.Selection == Selection, C1.Selection == Selection, C2.Selection == Selection, C3.Selection == Selection,
          C4.Selection == Selection, C5.Selection == Selection, C6.Selection == Selection {
        _ZTronTabPair(first: c0, second: buildBlock(c1, c2, c3, c4, c5, c6))
    }

    public static func buildBlock<C0: ZTronTabContent, C1: ZTronTabContent, C2: ZTronTabContent, C3: ZTronTabContent,
                                  C4: ZTronTabContent, C5: ZTronTabContent, C6: ZTronTabContent, C7: ZTronTabContent>(
        _ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7
    ) -> _ZTronTabPair<C0, _ZTronTabPair<C1, _ZTronTabPair<C2, _ZTronTabPair<C3, _ZTronTabPair<C4, _ZTronTabPair<C5, _ZTronTabPair<C6, C7>>>>>>>
    where C0.Selection == Selection, C1.Selection == Selection, C2.Selection == Selection, C3.Selection == Selection,
          C4.Selection == Selection, C5.Selection == Selection, C6.Selection == Selection, C7.Selection == Selection {
        _ZTronTabPair(first: c0, second: buildBlock(c1, c2, c3, c4, c5, c6, c7))
    }

    public static func buildBlock<C0: ZTronTabContent, C1: ZTronTabContent, C2: ZTronTabContent, C3: ZTronTabContent,
                                  C4: ZTronTabContent, C5: ZTronTabContent, C6: ZTronTabContent, C7: ZTronTabContent,
                                  C8: ZTronTabContent>(
        _ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8
    ) -> _ZTronTabPair<C0, _ZTronTabPair<C1, _ZTronTabPair<C2, _ZTronTabPair<C3, _ZTronTabPair<C4, _ZTronTabPair<C5, _ZTronTabPair<C6, _ZTronTabPair<C7, C8>>>>>>>>
    where C0.Selection == Selection, C1.Selection == Selection, C2.Selection == Selection, C3.Selection == Selection,
          C4.Selection == Selection, C5.Selection == Selection, C6.Selection == Selection, C7.Selection == Selection,
          C8.Selection == Selection {
        _ZTronTabPair(first: c0, second: buildBlock(c1, c2, c3, c4, c5, c6, c7, c8))
    }

    public static func buildBlock<C0: ZTronTabContent, C1: ZTronTabContent, C2: ZTronTabContent, C3: ZTronTabContent,
                                  C4: ZTronTabContent, C5: ZTronTabContent, C6: ZTronTabContent, C7: ZTronTabContent,
                                  C8: ZTronTabContent, C9: ZTronTabContent>(
        _ c0: C0, _ c1: C1, _ c2: C2, _ c3: C3, _ c4: C4, _ c5: C5, _ c6: C6, _ c7: C7, _ c8: C8, _ c9: C9
    ) -> _ZTronTabPair<C0, _ZTronTabPair<C1, _ZTronTabPair<C2, _ZTronTabPair<C3, _ZTronTabPair<C4, _ZTronTabPair<C5, _ZTronTabPair<C6, _ZTronTabPair<C7, _ZTronTabPair<C8, C9>>>>>>>>>
    where C0.Selection == Selection, C1.Selection == Selection, C2.Selection == Selection, C3.Selection == Selection,
          C4.Selection == Selection, C5.Selection == Selection, C6.Selection == Selection, C7.Selection == Selection,
          C8.Selection == Selection, C9.Selection == Selection {
        _ZTronTabPair(first: c0, second: buildBlock(c1, c2, c3, c4, c5, c6, c7, c8, c9))
    }

    public static func buildOptional<C: ZTronTabContent>(_ c: C?) -> _ZTronTabOptional<C> where C.Selection == Selection {
        _ZTronTabOptional(wrapped: c)
    }

    public static func buildEither<A: ZTronTabContent, B: ZTronTabContent>(first: A) -> _ZTronTabEither<A, B>
    where A.Selection == Selection, B.Selection == Selection {
        _ZTronTabEither(storage: .first(first))
    }

    public static func buildEither<A: ZTronTabContent, B: ZTronTabContent>(second: B) -> _ZTronTabEither<A, B>
    where A.Selection == Selection, B.Selection == Selection {
        _ZTronTabEither(storage: .second(second))
    }
}
#endif
