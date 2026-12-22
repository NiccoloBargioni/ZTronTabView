// ZTronTabView
//
// Pure-SwiftUI page containers for ZombieTron. First component: `ZTronTabView`, an aesthetic 1:1 reproduction of
// SwiftUI's `TabView` on every iOS/iPadOS release the app can run on (15 through 27), including the Liquid Glass
// bars of iOS 26+, the iPadOS 18+ top bar with sidebar adaptation, and the overflow behaviours of both platforms.
//
// Isolation rules (enforced by Scripts/check-bans.sh): no UIKit, no Combine, no ObservableObject family,
// no AnyObject, no AnyView. State lives in @State / @Binding / @Environment / PreferenceKey only.
