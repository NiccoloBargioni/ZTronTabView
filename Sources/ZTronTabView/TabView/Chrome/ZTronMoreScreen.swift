#if os(iOS)
import SwiftUI

/// The screen behind the compact bar's "More" item: a navigation stack whose root lists the overflow tabs and
/// which pushes the chosen tab's page, as UIKit's More navigation controller does. The overflow pages are
/// rendered here (and only here) through `ZTronTabPageContext.rendersOverflow`.
///
/// Measured on an iPhone 15: inline title "More"; plain rows (52 pt on iOS 26+, 44 pt before) on the system
/// background, the tab's symbol (17 pt, tint at 80 %) centred in a 23.67 pt box at x 15, the title in 17 pt
/// regular at x 53.67, a 13 pt tertiary chevron 20 pt from the trailing edge, and separators from x 53.67
/// including one above the first row: 1 pt of (60,60,67) at 12 % ending 20 pt before the trailing edge on
/// iOS 26+, a hairline at 29 % to the edge before.
struct ZTronMoreScreen<Selection: Hashable, Content: ZTronTabContent>: View where Content.Selection == Selection {
    let descriptors: [ZTronTabDescriptor<Selection>]
    let overflow: [Int]
    let content: Content
    let current: Selection
    let visited: Set<Selection>
    let generation: ZTronTabBarGeneration
    /// True while the list is shown (the "More" item was tapped); false while an overflow page is pushed.
    @Binding var listShown: Bool
    let select: (ZTronTabDescriptor<Selection>) -> Void

    private var overflowValues: Set<Selection> { Set(overflow.map { descriptors[$0].value }) }

    private var pushed: Binding<Bool> {
        Binding(get: { !listShown && overflowValues.contains(current) },
                set: { if !$0 { listShown = true } })
    }

    var body: some View {
        if #available(iOS 16.0, *) {
            NavigationStack {
                list
                    .navigationDestination(isPresented: pushed) { page }
            }
        } else {
            NavigationView {
                list
                    .background(NavigationLink(isActive: pushed, destination: { page }, label: { EmptyView() }).hidden())
            }
            .navigationViewStyle(.stack)
        }
    }

    @ViewBuilder private var page: some View {
        let body = ZStack {
            content.ztronTabBody(ZTronTabPageContext(selection: current, visited: visited.union([current]),
                                                     overflow: overflowValues, rendersOverflow: true))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationBarTitleDisplayMode(.inline)
        if #available(iOS 26.0, *) {
            // UIKit's More controller shows a bare chevron on iOS 26 (and "< More" before).
            body.toolbarRole(.editor)
        } else {
            body
        }
    }

    private var list: some View {
        ScrollView {
            // UIKit's rows are 52 pt (44 before iOS 26) with the separator inside their bottom edge, and the
            // first row carries one more along its top edge.
            LazyVStack(spacing: 0) {
                ForEach(overflow, id: \.self) { index in
                    let descriptor = descriptors[index]
                    ZTronMoreRow(descriptor: descriptor, generation: generation) {
                        select(descriptor)
                        listShown = false
                    }
                    .overlay(alignment: .top) { if index == overflow.first { ZTronMoreSeparator(generation: generation) } }
                    .overlay(alignment: .bottom) { ZTronMoreSeparator(generation: generation) }
                }
            }
        }
        .background(Color(.systemBackground).ignoresSafeArea())
        .navigationTitle(Text("More", bundle: .module))
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ZTronMoreRow<Selection: Hashable>: View {
    let descriptor: ZTronTabDescriptor<Selection>
    let generation: ZTronTabBarGeneration
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 0) {
                descriptor.resolvedImage
                    .symbolVariant(.fill)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(.tint)
                    .opacity(0.8)
                    .frame(width: 23.67)
                    .padding(.leading, 15)
                    .padding(.trailing, 15)
                descriptor.title
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.tertiary)
                    .padding(.trailing, 20)
            }
            .frame(height: generation.isGlass ? 52 : 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(ZTronMoreRowButtonStyle())
        .accessibilityLabel(descriptor.title)
    }
}

/// Plain rows highlight with the system's selected-cell grey while pressed.
private struct ZTronMoreRowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Color(.systemGray4) : Color.clear)
    }
}

private struct ZTronMoreSeparator: View {
    let generation: ZTronTabBarGeneration
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        Color(red: 60 / 255, green: 60 / 255, blue: 67 / 255)
            .opacity(generation.isGlass ? 0.12 : 0.29)
            .frame(height: generation.isGlass ? 1 : 1 / displayScale)
            .padding(.leading, 53.67)
            .padding(.trailing, generation.isGlass ? 20 : 0)
    }
}
#endif
