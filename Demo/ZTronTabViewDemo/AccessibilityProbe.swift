import SwiftUI

/// `-ZTEngine probe`: constructs whose accessibility the iOS Simulator MCP's `inspect` is checked against, to find
/// which of them keep `.accessibilityHidden(true)` from taking effect. Demo-only; not part of the library.
struct AccessibilityProbe: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // P1: plain
                HStack { Text("P1 base"); Text("P1 hidden").accessibilityHidden(true) }
                // P2: hidden inside an overlay
                Text("P2 base").overlay { Text("P2 hidden").accessibilityHidden(true) }
                // P3: hidden inside an overlay, inside a .contain group
                HStack { Text("P3 base").overlay { Text("P3 hidden").accessibilityHidden(true) } }
                    .accessibilityElement(children: .contain).accessibilityLabel("P3 group")
                // P6: hidden under brightness + clipShape, in an overlay
                Text("P6 base").overlay { Text("P6 hidden").brightness(-0.03).clipShape(Capsule()).accessibilityHidden(true) }
                // P7: hidden inside overlayPreferenceValue + GeometryReader
                Text("P7 base")
                    .anchorPreference(key: ProbeKey.self, value: .bounds) { $0 }
                    .overlayPreferenceValue(ProbeKey.self) { _ in GeometryReader { _ in Text("P7 hidden").accessibilityHidden(true) } }
                if #available(iOS 26, *) {
                    // P4: hidden inside glassEffect
                    HStack { Text("P4 base"); Text("P4 hidden").accessibilityHidden(true) }.padding().glassEffect(.regular, in: .capsule)
                    // P5: hidden inside an overlay inside glassEffect
                    Text("P5 base").overlay { Text("P5 hidden").accessibilityHidden(true) }.padding().glassEffect(.regular, in: .capsule)
                    // P8: the bar's shape: combined button + hidden copy in an overlay, glass, .contain group
                    HStack {
                        VStack { Image(systemName: "house.fill"); Text("P8 item") }
                            .accessibilityElement(children: .combine).accessibilityLabel("P8 button").accessibilityAddTraits(.isButton)
                    }
                    .overlay { VStack { Image(systemName: "house.fill"); Text("P8 item") }.accessibilityHidden(true) }
                    .padding().glassEffect(.regular, in: .capsule)
                    .accessibilityElement(children: .contain).accessibilityLabel("P8 group")
                    // P9: accessibilityRepresentation { EmptyView() } inside glass
                    Text("P9 base").overlay { Text("P9 repr").accessibilityRepresentation { EmptyView() } }.padding().glassEffect(.regular, in: .capsule)
                    // P10: hidden inside glass, glass inside a .contain group
                    HStack { Text("P10 base"); Text("P10 hidden").accessibilityHidden(true) }.padding().glassEffect(.regular, in: .capsule)
                        .accessibilityElement(children: .contain).accessibilityLabel("P10 group")
                    // P11: glass on a background shape instead of on the content
                    HStack { Text("P11 base"); Text("P11 hidden").accessibilityHidden(true) }.padding()
                        .background { Color.clear.glassEffect(.regular, in: .capsule) }
                    // P12: .ignore + hidden inside glass
                    HStack { Text("P12 base"); Text("P12 ignored").accessibilityElement(children: .ignore).accessibilityHidden(true) }.padding().glassEffect(.regular, in: .capsule)
                    // P13: hidden applied outside the glass to a glass view
                    Text("P13 hidden-glass").padding().glassEffect(.regular, in: .capsule).accessibilityHidden(true)
                    // P14: hidden inside a GlassEffectContainer
                    GlassEffectContainer { HStack { Text("P14 base"); Text("P14 hidden").accessibilityHidden(true) }.padding().glassEffect(.regular, in: .capsule) }
                }
            }
            .padding(.top, 60)
            // A second page: the cases a hidden tab page meets. `-ZTProbePage 2` shows it first.
            VStack(spacing: 18) {
                // P15: hidden on a non-element parent
                VStack { Text("P15 inner") }.accessibilityHidden(true)
                // P16: a .contain container, hidden directly
                VStack { Text("P16 inner") }.accessibilityElement(children: .contain).accessibilityIdentifier("p16").accessibilityHidden(true)
                // P17: a .contain container inside a hidden parent (a tab page whose root is a container)
                VStack { VStack { Text("P17 inner") }.accessibilityElement(children: .contain).accessibilityIdentifier("p17") }.accessibilityHidden(true)
                // P18: transparent only
                Text("P18 transparent").opacity(0)
                // P19: a List inside a hidden parent
                VStack { List { Text("P19 row") }.frame(height: 60) }.accessibilityHidden(true)
                // P20: a ScrollView inside a hidden parent
                VStack { ScrollView { Text("P20 scrolled") }.frame(height: 40) }.accessibilityHidden(true)
                // P21: .ignore + hidden on a parent holding a container and a List
                VStack { VStack { Text("P21 inner") }.accessibilityElement(children: .contain); List { Text("P21 row") }.frame(height: 60) }
                    .accessibilityElement(children: .ignore).accessibilityHidden(true)
                // P22: a .contain container inside a parent that is .ignore (not hidden)
                VStack { VStack { Text("P22 inner") }.accessibilityElement(children: .contain) }.accessibilityElement(children: .ignore)
                Text("P-page2 end")
            }
            .padding(.top, 40)
        }
    }
}

struct ProbeKey: PreferenceKey {
    static var defaultValue: Anchor<CGRect>? { nil }
    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) { value = nextValue() ?? value }
}
