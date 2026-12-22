import SwiftUI

/// `-ZTEngine calib -ZTCalib <page>`: a fixed grid of candidate fonts / symbols, measured by Scripts/parity/calibrate.py.
/// Cells are 96 x 40 pt in screen coordinates (top-left origin, 4 columns), filled row-major in the order built below.
struct CalibrationScreen: View {
    static let cellWidth: CGFloat = 96
    static let cellHeight: CGFloat = 40
    static let columns = 4

    struct Cell: Identifiable {
        let id: Int
        let make: () -> AnyView
    }

    let page: String

    var cells: [Cell] {
        var out: [AnyView] = []
        let weights: [(String, Font.Weight)] = [("regular", .regular), ("medium", .medium), ("semibold", .semibold), ("bold", .bold)]
        switch page {
        case "text":
            for size in [9.5, 10, 10.5, 11, 12] as [CGFloat] {
                for (_, w) in weights { out.append(AnyView(Text("Settings").font(.system(size: size, weight: w)))) }
            }
            for size in [9.5, 10, 10.5, 11, 12] as [CGFloat] {
                for (_, w) in weights { out.append(AnyView(Text("Home").font(.system(size: size, weight: w)))) }
            }
        case "ipadtext":
            for size in [17, 18, 19, 20, 21, 22] as [CGFloat] {
                for (_, w) in weights { out.append(AnyView(Text("Settings").font(.system(size: size, weight: w)))) }
            }
            for size in [17, 18, 19, 20, 21, 22] as [CGFloat] {
                for (_, w) in weights { out.append(AnyView(Text("Library").font(.system(size: size, weight: w)))) }
            }
        case "symbols":
            for name in ["house.fill", "books.vertical.fill", "gear", "person.crop.circle.fill", "map.fill"] {
                for size in [18, 19, 20, 21, 22, 23, 24, 25] as [CGFloat] {
                    out.append(AnyView(Image(systemName: name).font(.system(size: size, weight: .regular))))
                }
            }
        case "symbols2":
            for name in ["house.fill", "books.vertical.fill", "gear", "person.crop.circle.fill", "map.fill"] {
                for size in [18, 19, 20, 21, 22, 23, 24, 25] as [CGFloat] {
                    out.append(AnyView(Image(systemName: name).font(.system(size: size, weight: .medium))))
                }
            }
        case "symbols3":
            for name in ["ellipsis", "magnifyingglass", "sidebar.leading", "chevron.right"] {
                for size in [16, 17, 18, 19, 20, 21, 22, 24, 26] as [CGFloat] {
                    out.append(AnyView(Image(systemName: name).font(.system(size: size, weight: .regular))))
                }
                for size in [16, 17, 18, 19, 20, 22] as [CGFloat] {
                    out.append(AnyView(Image(systemName: name).font(.system(size: size, weight: .semibold))))
                }
            }
        default:
            break
        }
        return out.enumerated().map { pair in Cell(id: pair.offset, make: { pair.element }) }
    }

    var body: some View {
        GeometryReader { _ in
            ZStack(alignment: .topLeading) {
                Color.white
                ForEach(cells) { cell in
                    let col = cell.id % Self.columns, row = cell.id / Self.columns
                    cell.make()
                        .foregroundStyle(.black)
                        .frame(width: Self.cellWidth, height: Self.cellHeight)
                        .offset(x: CGFloat(col) * Self.cellWidth, y: CGFloat(row) * Self.cellHeight)
                }
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.light)
    }
}
