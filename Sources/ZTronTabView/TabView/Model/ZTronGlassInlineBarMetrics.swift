public import Foundation

/// The Liquid Glass bottom bar in compact height (iPhone landscape): icon beside label, items sized by their
/// content, measured on iOS 27.0 (view-hierarchy dump, 852 × 393 pt).
///
/// Capsule 44 pt tall, 20 pt above the container's bottom edge, centred; items 36 pt tall, 4 pt inside the
/// capsule, 4 pt apart; item = 6 pt + icon (17 pt symbol) + 8 pt + label (12 pt) + 12 pt. The content inset is
/// capsule + bottom gap (64 pt).
public enum ZTronGlassInlineBarMetrics {
    public static let capsuleHeight: CGFloat = 44
    public static let bottomInset: CGFloat = 20
    public static let innerInset: CGFloat = 4
    public static let itemHeight: CGFloat = 36
    public static let itemSpacing: CGFloat = 4
    public static let leadingPadding: CGFloat = 6
    public static let iconLabelGap: CGFloat = 8
    public static let trailingPadding: CGFloat = 12
    public static let labelSize: CGFloat = 12
    public static let iconSize: CGFloat = 17
    public static let contentInset: CGFloat = capsuleHeight + bottomInset
}
