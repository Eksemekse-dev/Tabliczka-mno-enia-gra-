import SwiftUI

extension Rarity {
    var color: Color {
        switch self {
        case .common: return .blue
        case .rare: return .cyan
        case .epic: return .purple
        case .legendary: return .orange
        }
    }
}

struct RarityBadge: View {
    let rarity: Rarity
    var body: some View {
        Text(rarity.label.uppercased())
            .font(.system(size: 10, weight: .heavy, design: .rounded))
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(rarity.color.opacity(0.28), in: Capsule())
            .overlay(Capsule().stroke(rarity.color.opacity(0.7), lineWidth: 1))
            .foregroundStyle(.white)
    }
}

struct GameBackground: View {
    let id: String

    private var colors: [Color] {
        switch id {
        case "bg.mint":
            return [Color(red: 0.02, green: 0.25, blue: 0.22), Color(red: 0.05, green: 0.55, blue: 0.45), Color(red: 0.02, green: 0.14, blue: 0.14)]
        case "bg.ocean":
            return [Color(red: 0.02, green: 0.12, blue: 0.35), Color(red: 0.04, green: 0.38, blue: 0.65), Color(red: 0.02, green: 0.08, blue: 0.20)]
        case "bg.forest":
            return [Color(red: 0.03, green: 0.20, blue: 0.08), Color(red: 0.08, green: 0.46, blue: 0.18), Color(red: 0.02, green: 0.10, blue: 0.05)]
        case "bg.lava":
            return [Color(red: 0.10, green: 0, blue: 0), Color(red: 0.75, green: 0.12, blue: 0), .orange]
        case "bg.sunset":
            return [Color(red: 0.32, green: 0.06, blue: 0.24), Color(red: 0.85, green: 0.32, blue: 0.14), Color(red: 0.96, green: 0.65, blue: 0.18)]
        case "bg.night":
            return [.black, Color(red: 0.05, green: 0.05, blue: 0.25), Color(red: 0.35, green: 0.05, blue: 0.25)]
        case "bg.cyber":
            return [Color(red: 0.04, green: 0.02, blue: 0.16), Color(red: 0.48, green: 0.05, blue: 0.52), Color(red: 0.04, green: 0.45, blue: 0.58)]
        case "bg.ruby":
            return [Color(red: 0.25, green: 0, blue: 0.08), Color(red: 0.70, green: 0, blue: 0.22), Color(red: 0.15, green: 0, blue: 0.05)]
        case "bg.gold":
            return [Color(red: 0.22, green: 0.14, blue: 0.01), Color(red: 0.72, green: 0.52, blue: 0.08), Color(red: 0.18, green: 0.10, blue: 0.02)]
        case "bg.void":
            return [.black, Color(red: 0.08, green: 0.02, blue: 0.14), .black]
        case "bg.diamond":
            return [Color(red: 0.06, green: 0.28, blue: 0.38), Color(red: 0.22, green: 0.68, blue: 0.85), Color(red: 0.12, green: 0.20, blue: 0.42)]
        case "bg.prism":
            return [Color(red: 0.18, green: 0.06, blue: 0.38), Color(red: 0.08, green: 0.48, blue: 0.56), Color(red: 0.58, green: 0.12, blue: 0.46)]
        case "bg.aurora":
            return [Color(red: 0.01, green: 0.07, blue: 0.16), Color(red: 0.04, green: 0.58, blue: 0.45), Color(red: 0.28, green: 0.12, blue: 0.52)]
        case "bg.galaxy":
            return [Color(red: 0.02, green: 0.01, blue: 0.08), Color(red: 0.24, green: 0.04, blue: 0.44), Color(red: 0.05, green: 0.16, blue: 0.38)]
        case "bg.dragon":
            return [Color(red: 0.14, green: 0.01, blue: 0.02), Color(red: 0.78, green: 0.18, blue: 0.02), Color(red: 0.38, green: 0.02, blue: 0.12)]
        default:
            return [Color(red: 0.55, green: 0.02, blue: 0.06), Color(red: 0.16, green: 0, blue: 0.02)]
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            if id == "bg.night" || id == "bg.galaxy" {
                decoration("sparkle", size: 14, count: 40)
            }
            if id == "bg.ruby" || id == "bg.diamond" {
                decoration("diamond.fill", size: 42, count: 14)
            }
            if id == "bg.gold" {
                decoration("crown.fill", size: 32, count: 12)
            }
            if id == "bg.cyber" || id == "bg.prism" {
                decoration("hexagon.fill", size: 34, count: 16)
            }
            if id == "bg.aurora" {
                decoration("aqi.medium", size: 36, count: 14)
            }
            if id == "bg.dragon" {
                decoration("flame.fill", size: 36, count: 16)
            }
            if id == "bg.ocean" {
                decoration("drop.fill", size: 26, count: 14)
            }
            if id == "bg.forest" || id == "bg.mint" {
                decoration("leaf.fill", size: 26, count: 14)
            }
            if id == "bg.void" {
                decoration("circle.dotted", size: 44, count: 10)
            }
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
