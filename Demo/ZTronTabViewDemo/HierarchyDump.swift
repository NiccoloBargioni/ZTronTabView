import SwiftUI
import UIKit

/// Demo-only instrument (UIKit is allowed in the demo, not in the package): writes the window's view hierarchy
/// with frames, fonts, colours, symbol configurations and effects to Documents/dump.txt, so the native bar's exact
/// geometry can be read instead of estimated from screenshots. Triggered by `-ZTDump 1`.
@MainActor
enum HierarchyDump {
    static func schedule(after seconds: Double) {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(max(seconds, 0) * 1_000_000_000))
            run()
        }
    }

    static func run() {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap { $0.windows }
        guard let window = windows.first(where: { $0.isKeyWindow }) ?? windows.first else { return }
        let traits = window.traitCollection
        var lines = ["window \(fmt(window.bounds)) scale=\(window.screen.scale) h=\(sizeClass(traits.horizontalSizeClass)) v=\(sizeClass(traits.verticalSizeClass)) safe=\(fmt(window.safeAreaInsets)) style=\(traits.userInterfaceStyle == .dark ? "dark" : "light")"]
        walk(window, depth: 0, window: window, into: &lines)
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("dump.txt")
        try? (lines.joined(separator: "\n") + "\n").write(to: url, atomically: true, encoding: .utf8)
    }

    private static func walk(_ view: UIView, depth: Int, window: UIWindow, into lines: inout [String]) {
        let frame = view.convert(view.bounds, to: window)
        var parts = ["\(String(repeating: "  ", count: depth))\(type(of: view))", "frame=\(fmt(frame))"]
        if view.alpha != 1 { parts.append("alpha=\(num(view.alpha))") }
        if view.isHidden { parts.append("hidden") }
        if let bg = view.backgroundColor, bg != .clear { parts.append("bg=\(describe(bg, window))") }
        if view.layer.cornerRadius != 0 { parts.append("corner=\(num(view.layer.cornerRadius))/\(view.layer.cornerCurve.rawValue)") }
        if view.layer.shadowOpacity > 0 {
            parts.append("shadow=op\(num(CGFloat(view.layer.shadowOpacity))),r\(num(view.layer.shadowRadius)),off\(num(view.layer.shadowOffset.width)),\(num(view.layer.shadowOffset.height))")
        }
        if view.layer.borderWidth > 0 { parts.append("border=\(num(view.layer.borderWidth))") }
        if view.clipsToBounds { parts.append("clips") }
        if view.layer.compositingFilter != nil { parts.append("filter=\(String(describing: view.layer.compositingFilter!))") }
        if let label = view as? UILabel {
            parts.append("text=\"\(label.text ?? "")\" font=\(label.font.fontName)@\(num(label.font.pointSize)) color=\(describe(label.textColor, window)) lines=\(label.numberOfLines)")
        }
        if let imageView = view as? UIImageView, let image = imageView.image {
            parts.append("image=\(fmt(image.size)) tint=\(describe(imageView.tintColor, window)) mode=\(imageView.contentMode.rawValue)")
            if let config = image.symbolConfiguration {
                parts.append("symbol=\(String(describing: config).replacingOccurrences(of: "\n", with: " "))")
            }
            if image.isSymbolImage { parts.append("isSymbol") }
        }
        if let effectView = view as? UIVisualEffectView {
            parts.append("effect=\(effectView.effect.map { String(describing: $0) } ?? "nil")")
        }
        if let scroll = view as? UIScrollView {
            parts.append("offset=\(fmt(scroll.contentOffset)) contentSize=\(fmt(scroll.contentSize)) adjInset=\(fmt(scroll.adjustedContentInset))")
        }
        for layer in view.layer.sublayers ?? [] where layer.delegate == nil {
            var l = "layer:\(type(of: layer))\(fmt(layer.frame))"
            if let shape = layer as? CAShapeLayer { l += "fill=\(shape.fillColor.map { describe(UIColor(cgColor: $0), window) } ?? "nil")" }
            if let bg = layer.backgroundColor { l += "bg=\(describe(UIColor(cgColor: bg), window))" }
            if layer.cornerRadius != 0 { l += "corner=\(num(layer.cornerRadius))" }
            parts.append(l)
        }
        lines.append(parts.joined(separator: " "))
        for sub in view.subviews { walk(sub, depth: depth + 1, window: window, into: &lines) }
    }

    private static func sizeClass(_ c: UIUserInterfaceSizeClass) -> String {
        switch c {
        case .compact: return "compact"
        case .regular: return "regular"
        default: return "unspecified"
        }
    }

    private static func num(_ v: CGFloat) -> String {
        guard v.isFinite, abs(v) < 1e9 else { return v.isNaN ? "nan" : (v < 0 ? "-inf" : "inf") }
        let r = (v * 100).rounded() / 100
        return r == r.rounded() ? String(Int(r)) : String(format: "%.2f", r)
    }

    private static func fmt(_ r: CGRect) -> String { "(\(num(r.minX)),\(num(r.minY)) \(num(r.width))x\(num(r.height)))" }
    private static func fmt(_ s: CGSize) -> String { "\(num(s.width))x\(num(s.height))" }
    private static func fmt(_ p: CGPoint) -> String { "(\(num(p.x)),\(num(p.y)))" }
    private static func fmt(_ i: UIEdgeInsets) -> String { "t\(num(i.top)) l\(num(i.left)) b\(num(i.bottom)) r\(num(i.right))" }

    private static func describe(_ color: UIColor?, _ window: UIWindow) -> String {
        guard let color else { return "nil" }
        let resolved = color.resolvedColor(with: window.traitCollection)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        if resolved.getRed(&r, green: &g, blue: &b, alpha: &a) {
            return "rgba(\(Int((r * 255).rounded())),\(Int((g * 255).rounded())),\(Int((b * 255).rounded())),\(num(a)))"
        }
        return String(describing: resolved)
    }
}
