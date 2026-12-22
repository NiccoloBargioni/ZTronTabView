import SwiftUI

/// The page shown inside every tab, identical for both engines so only the chrome differs.
struct PageContent: View {
    let title: String
    let background: Scenario.Background

    var body: some View {
        switch background {
        case .plain:
            label
        case .photo:
            ZStack {
                LinearGradient(colors: [.purple, .orange, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing)
                VStack(spacing: 0) {
                    ForEach(0..<14, id: \.self) { row in
                        HStack(spacing: 0) {
                            ForEach(0..<6, id: \.self) { col in
                                Circle().fill((row + col).isMultiple(of: 2) ? Color.white.opacity(0.85) : Color.black.opacity(0.75))
                                    .frame(width: 40, height: 40).padding(6)
                            }
                        }
                    }
                }
                label
            }
            .ignoresSafeArea()
        case .list:
            List(0..<60, id: \.self) { row in
                HStack {
                    Image(systemName: "\(row % 50).circle")
                    Text("\(title) row \(row)")
                    Spacer()
                    Text("Detail").foregroundStyle(.secondary)
                }
            }
            .listStyle(.plain)
        }
    }

    private var label: some View {
        VStack(spacing: 8) {
            Text(title).font(.largeTitle.bold())
            Text("page").font(.footnote).foregroundStyle(.secondary)
        }
        // A container element, so XCUITest finds the page as `otherElements["page-<title>"]` on every OS.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("page-\(title)")
    }
}
