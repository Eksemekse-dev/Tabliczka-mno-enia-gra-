import SwiftUI

struct GameBackground: View {
    let id: String

    private var colors: [Color] {
        switch id {
        case "bg.lava": return [Color(red: 0.10, green: 0, blue: 0), Color(red: 0.75, green: 0.12, blue: 0), .orange]
        case "bg.night": return [.black, Color(red: 0.05, green: 0.05, blue: 0.25), Color(red: 0.35, green: 0.05, blue: 0.25)]
        case "bg.ruby": return [Color(red: 0.25, green: 0, blue: 0.08), Color(red: 0.70, green: 0, blue: 0.22), Color(red: 0.15, green: 0, blue: 0.05)]
        default: return [Color(red: 0.55, green: 0.02, blue: 0.06), Color(red: 0.16, green: 0, blue: 0.02)]
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            if id == "bg.night" { decoration("sparkle", size: 14, count: 40) }
            if id == "bg.ruby" { decoration("diamond.fill", size: 46, count: 14) }
        }
        .ignoresSafeArea()
    }

    private func decoration(_ symbol: String, size: CGFloat, count: Int) -> some View {
        GeometryReader { geo in
            ForEach(0..<count, id: \.self) { i in
                Image(systemName: symbol)
                    .font(.system(size: size * (0.5 + CGFloat(i % 4) * 0.25)))
                    .foregroundStyle(.white.opacity(0.14))
                    .position(x: CGFloat((i * 97 + 31) % 100) / 100 * geo.size.width,
                              y: CGFloat((i * 61 + 17) % 100) / 100 * geo.size.height)
            }
        }
    }
}

extension View {
    /// Prawdziwe Liquid Glass na iOS 26, na starszych matowe szkło.
    @ViewBuilder
    func glass(_ radius: CGFloat = 22, tint: Color? = nil) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.tint(tint?.opacity(0.55)).interactive(),
                             in: .rect(cornerRadius: radius))
        } else {
            self.background((tint ?? .clear).opacity(0.55), in: RoundedRectangle(cornerRadius: radius))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: radius))
        }
    }
}

struct PointsBadge: View {
    let points: Int
    var body: some View {
        Label("\(points)", systemImage: "diamond.fill")
            .font(.headline.monospacedDigit())
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .glass(18, tint: .red)
    }
}

struct BigButton: View {
    let title: String
    var subtitle: String? = nil
    let symbol: String
    var tint: Color? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: symbol).font(.title2).frame(width: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.title3.bold())
                    if let subtitle { Text(subtitle).font(.caption).opacity(0.8) }
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .glass(tint: tint)
    }
}
