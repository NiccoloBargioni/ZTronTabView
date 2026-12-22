// swift-tools-version: 6.0
import PackageDescription

// Strictness shared by every target (same rules as ZTronEdgePanel): no `unsafeFlags`, so the package stays usable as a dependency.
// Warnings-as-errors is applied by CI / Scripts, not here.
let strict: [SwiftSetting] = [
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("MemberImportVisibility"),
    .enableUpcomingFeature("InternalImportsByDefault"),
]

let package = Package(
    name: "ZTronTabView",
    defaultLocalization: "en",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "ZTronTabView", targets: ["ZTronTabView"]),
    ],
    targets: [
        .target(name: "ZTronTabView", resources: [.process("Resources")], swiftSettings: strict),
        .testTarget(name: "ZTronTabViewTests", dependencies: ["ZTronTabView"], swiftSettings: strict),
    ],
    swiftLanguageModes: [.v6]
)
