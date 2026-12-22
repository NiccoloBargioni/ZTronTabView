#if os(iOS)
import SwiftUI

/// Where the sidebar of a `sidebarAdaptable` tab view goes: beside the content in wide containers (shown by
/// default), over it with a scrim otherwise (hidden by default). Measured on an iPad (10th generation) in
/// landscape: hosted in 1024 pt (at any height tried) the bar shows, in 1026 pt the sidebar.
enum ZTronTabSidebarPlacement {
    /// Beside the content when the container is wider than 1024 pt.
    static func isInline(containerSize: CGSize) -> Bool {
        containerSize.width > 1024
    }
}

/// The sidebar of `sidebarAdaptable` tab views, as measured on an iPad (10th generation) in portrait.
///
/// iPadOS 26+: a 280 pt glass panel on the leading edge over a 20 % black scrim, hiding the top bar while open; a
/// 54 pt bar below the status bar with a 36 pt glass toggle 4 pt down and 24 pt from the trailing edge; then
/// 44 pt rows inset 16 pt, starting 9 pt below the bar: the tab's symbol (17 pt, outline variant, tinted) centred
/// 30 pt in, the title in 17 pt at 54 pt (medium when selected, else regular), the selected row on a capsule of
/// quaternary fill. A section is a 44 pt header row after a 10 pt gap: its title in 17 pt medium secondary at
/// 16 pt with a 13 pt disclosure chevron centred 22 pt from the trailing edge.
///
/// iPadOS 18: a 320 pt panel of system material over a 20 % (light) or 48 % (dark) black scrim; a 64 pt
/// navigation bar whose toggle glyph is centred 37 pt in and 25 pt down; then the rows, inset 16 pt, right below
/// it: the symbol centred 22 pt in, the title at 46 pt (medium and tinted, white in dark mode, when selected), the
/// selected row on a white (light) or 32 % grey (dark) rounded rectangle of radius 10 with an 8 % shadow. The
/// section header's title sits 8 pt in and its tinted chevron is centred 15 pt from the trailing edge.
struct ZTronTabSidebar<Selection: Hashable>: View {
    let descriptors: [ZTronTabDescriptor<Selection>]
    let current: Selection
    let safeAreaTop: CGFloat
    let generation: ZTronTabBarGeneration
    /// Beside the content (glass toggle 14 pt from the trailing edge) rather than over it (24 pt).
    let inline: Bool
    let onSelect: (ZTronTabDescriptor<Selection>) -> Void
    let onDismiss: () -> Void

    static func width(for generation: ZTronTabBarGeneration) -> CGFloat { generation.isGlass ? 280 : 320 }

    @State private var collapsedSections: Set<String> = []
    @Environment(\.colorScheme) private var colorScheme

    private enum Row: Identifiable {
        case tab(ZTronTabDescriptor<Selection>)
        case header(ZTronTabSectionInfo)
        var id: String {
            switch self {
            case .tab(let d): return "tab-\(d.id)"
            case .header(let s): return "section-\(s.key)"
            }
        }
    }

    private var rows: [Row] {
        var rows: [Row] = []
        var seen: Set<String> = []
        for descriptor in descriptors where descriptor.role != .search {
            if let section = descriptor.section {
                if !seen.contains(section.key) {
                    seen.insert(section.key)
                    rows.append(.header(section))
                }
                if !collapsedSections.contains(section.key) { rows.append(.tab(descriptor)) }
            } else {
                rows.append(.tab(descriptor))
            }
        }
        return rows
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.top, safeAreaTop)
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                        switch row {
                        case .tab(let descriptor):
                            tabRow(descriptor)
                        case .header(let section):
                            headerRow(section)
                                .padding(.top, index == 0 ? 0 : 10)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, generation.isGlass ? 9 : 0)
                .padding(.bottom, 29)
            }
        }
        .frame(width: Self.width(for: generation))
        .frame(maxHeight: .infinity)
        .modifier(ZTronSidebarPanel(generation: generation))
        .ignoresSafeArea()
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text("Sidebar", bundle: .module))
    }

    @ViewBuilder private var header: some View {
        if generation.isGlass {
            HStack {
                Spacer()
                glassToggle
                    .modifier(ZTronSidebarToggleBackground())
                    .padding(.trailing, inline ? 14 : 24)
                    .padding(.top, 4)
            }
            .frame(height: 54, alignment: .top)
        } else {
            HStack {
                toggle(weight: .regular, size: CGSize(width: 49.5, height: 44))
                    .padding(.leading, 12)
                    .padding(.top, 3)
                Spacer()
            }
            .frame(height: 64, alignment: .top)
        }
    }

    /// iPadOS 26+ shows the bar's glyph (a 24 x 18.5 pt rounded rectangle with a short bar inside its top edge) in
    /// the primary colour: the toggle names what it switches to.
    private var glassToggle: some View {
        Button(action: onDismiss) {
            ZTronTabBarGlyph()
                .foregroundStyle(.primary)
                .frame(width: 36, height: 36)
                .contentShape(Rectangle())
        }
        .buttonStyle(ZTronTabBarButtonStyle())
        .accessibilityLabel(Text("Toggle Sidebar", bundle: .module))
    }

    private func toggle(weight: Font.Weight, size: CGSize) -> some View {
        Button(action: onDismiss) {
            Image(systemName: "sidebar.leading")
                .font(.system(size: 17, weight: weight))
                .foregroundStyle(.tint)
                .frame(width: size.width, height: size.height)
                .contentShape(Rectangle())
        }
        .buttonStyle(ZTronTabBarButtonStyle())
        .accessibilityLabel(Text("Toggle Sidebar", bundle: .module))
    }

    private func tabRow(_ descriptor: ZTronTabDescriptor<Selection>) -> some View {
        let selected = descriptor.value == current
        let glass = generation.isGlass
        return Button {
            onSelect(descriptor)
        } label: {
            HStack(spacing: 0) {
                descriptor.resolvedImage
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(.tint)
                    .frame(width: glass ? 60 : 44)
                descriptor.title
                    .font(.system(size: 17, weight: selected ? .medium : .regular))
                    .modifier(ZTronSidebarTitleForeground(generation: generation, selected: selected))
                    .lineLimit(1)
                    .padding(.leading, glass ? -6 : 2)
                Spacer(minLength: 0)
            }
            .frame(height: 44)
            .background {
                if selected {
                    if glass {
                        // Rendered on the panel as (116,116,128) at 18.5 % in light mode, 22 % in dark mode.
                        Capsule().fill(Color(red: 116 / 255, green: 116 / 255, blue: 128 / 255).opacity(colorScheme == .dark ? 0.22 : 0.185))
                    } else {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(colorScheme == .dark ? Color(red: 120 / 255, green: 120 / 255, blue: 128 / 255).opacity(0.32) : Color.white)
                            .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
                    }
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(ZTronTabBarButtonStyle())
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    private func headerRow(_ section: ZTronTabSectionInfo) -> some View {
        let collapsed = collapsedSections.contains(section.key)
        let glass = generation.isGlass
        return Button {
            withAnimation(.easeInOut(duration: 0.25)) {
                if collapsed { collapsedSections.remove(section.key) } else { collapsedSections.insert(section.key) }
            }
        } label: {
            HStack(spacing: 0) {
                section.title
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .padding(.leading, glass ? 16 : 8)
                Spacer(minLength: 0)
                Image(systemName: "chevron.down")
                    .font(.system(size: 13, weight: .semibold))
                    .modifier(ZTronSidebarChevronForeground(generation: generation))
                    .rotationEffect(.degrees(collapsed ? -90 : 0))
                    .frame(width: 44, height: 44)
                    .padding(.trailing, glass ? 0 : -7)
            }
            .frame(height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(ZTronTabBarButtonStyle())
        .accessibilityAddTraits(.isHeader)
    }
}

/// The scrim under an overlaid sidebar: 20 % black, 48 % in dark mode (iPadOS 18 and 26 alike).
struct ZTronTabSidebarScrim: View {
    let generation: ZTronTabBarGeneration
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Color.black.opacity(colorScheme == .dark ? 0.48 : 0.2)
    }
}

/// The glyph of the floating tab bar, drawn: a rounded rectangle 24 x 18.5 pt with a 10.5 x 1.4 pt bar centred
/// 3 pt below its top edge.
struct ZTronTabBarGlyph: View {
    var body: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .strokeBorder(lineWidth: 1.7)
            Capsule()
                .frame(width: 10.5, height: 1.4)
                .padding(.top, 3)
        }
        .frame(width: 24, height: 18.5)
    }
}

/// The sidebar's panel: glass on iPadOS 26+, system material before. UIKit's sidebar glass is far less clear
/// than a bar's: over a white page it renders (230,234,238), over the scrimmed page (224,227,231) and over a
/// black page (24,29,32), which a 60 % blue-grey over regular glass reproduces.
private struct ZTronSidebarPanel: ViewModifier {
    let generation: ZTronTabBarGeneration
    @Environment(\.colorScheme) private var colorScheme

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *), generation.isGlass {
            content
                .background {
                    (colorScheme == .dark ? Color(red: 19 / 255, green: 26 / 255, blue: 31 / 255)
                                          : Color(red: 217 / 255, green: 220 / 255, blue: 226 / 255))
                        .opacity(0.6)
                }
                .glassEffect(.regular, in: .rect)
        } else {
            content.background(.regularMaterial)
        }
    }
}

/// The round glass behind the iPadOS 26+ toggle.
private struct ZTronSidebarToggleBackground: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: .circle)
        } else {
            content
        }
    }
}

/// Row titles: primary on glass; on iPadOS 18 the selected title is tinted (white in dark mode).
private struct ZTronSidebarTitleForeground: ViewModifier {
    let generation: ZTronTabBarGeneration
    let selected: Bool
    @Environment(\.colorScheme) private var colorScheme

    @ViewBuilder
    func body(content: Content) -> some View {
        if generation.isGlass || !selected {
            content.foregroundStyle(.primary)
        } else if colorScheme == .dark {
            content.foregroundStyle(.white)
        } else {
            content.foregroundStyle(.tint)
        }
    }
}

/// The section chevron: secondary on glass, tinted on iPadOS 18.
private struct ZTronSidebarChevronForeground: ViewModifier {
    let generation: ZTronTabBarGeneration

    @ViewBuilder
    func body(content: Content) -> some View {
        if generation.isGlass {
            content.foregroundStyle(.secondary)
        } else {
            content.foregroundStyle(.tint)
        }
    }
}
#endif
