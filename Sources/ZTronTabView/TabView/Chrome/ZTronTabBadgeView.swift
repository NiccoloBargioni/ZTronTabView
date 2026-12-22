#if os(iOS)
import SwiftUI

/// The red badge at a tab icon's top-trailing corner, as UIKit draws it: `systemRed`, white text, a circle for
/// one digit and a capsule for longer text.
struct ZTronTabBadgeView: View {
    enum Style {
        /// iOS 26+ compact bars: 18.33 pt, 12 pt medium text, red (255,56,60).
        case compact
        /// iOS 15–18 stacked bar: 18 pt, 13 pt regular text, red (255,59,48).
        case classic
        /// iOS 15–18 inline bar: 14 pt, 10 pt medium text.
        case classicInline
        /// iPadOS 18 top bar: 18.5 pt, 12 pt medium, UIKit's classic red.
        case classicTop

        var height: CGFloat {
            switch self {
            case .classicTop: return 18.5
            case .compact: return 18.33
            case .classic: return 18
            case .classicInline: return 14
            }
        }

        var font: Font {
            switch self {
            case .compact: return .system(size: 12, weight: .medium)
            case .classic: return .system(size: 13, weight: .regular)
            case .classicInline: return .system(size: 10, weight: .medium)
            case .classicTop: return .system(size: 12, weight: .medium)
            }
        }

        var horizontalPadding: CGFloat { 5 }

        var color: Color {
            switch self {
            case .compact: return Color(red: 1, green: 56 / 255, blue: 60 / 255)
            case .classic, .classicInline, .classicTop: return Color(red: 1, green: 59 / 255, blue: 48 / 255)
            }
        }
    }

    let badge: ZTronTabBadge
    let style: Style

    var body: some View {
        badge.label
            .font(style.font)
            .foregroundStyle(.white)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, style.horizontalPadding)
            .frame(minWidth: style.height)
            .frame(height: style.height)
            .background(Capsule().fill(style.color))
            .accessibilityHidden(true)
    }
}

/// Gives a bar item the accessibility value of its badge, when it shows one.
struct ZTronTabBadgeValue: ViewModifier {
    let badge: ZTronTabBadge?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let badge, badge.isVisible {
            content.accessibilityValue(badge.accessibilityValue)
        } else {
            content
        }
    }
}
#endif
