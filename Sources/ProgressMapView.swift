import SwiftUI

struct ProgressMapView: View {
    @Environment(Store.self) private var store

    var body: some View {
        ZStack {
            GameBackground(id: store.data.background)
            VStack(spacing: 16) {
                Text("Umiesz już \(learned) ze 100")
                    .font(.title2.bold())
                Grid(horizontalSpacing: 3, verticalSpacing: 3) {
                    GridRow {
                        header("×")
                        ForEach(1...10, id: \.self) { header("\($0)") }
                    }
                    ForEach(1...10, id: \.self) { a in
                        GridRow {
                            header("\(a)")
                            ForEach(1...10, id: \.self) { b in
                                RoundedRectangle(cornerRadius: 5)
                                    .fill(color(Fact(a: a, b: b)))
                                    .aspectRatio(1, contentMode: .fit)
                            }
                        }
                    }
                }
                .padding(10)
                .glass(18)
                Text("Szare: jeszcze nie ćwiczone lub do powtórki. Żółte: coraz lepiej. Zielone: umiesz (3 razy dobrze).")
                    .font(.footnote).multilineTextAlignment(.center)
                Spacer()
            }
            .padding(16)
        }
        .navigationTitle("Postępy")
    }

    private var learned: Int {
        (1...10).flatMap { a in (1...10).map { b in Fact(a: a, b: b) } }
            .filter { (store.data.mastery[$0.key] ?? 0) >= 3 }
            .count
    }

    private func header(_ text: String) -> some View {
        Text(text).font(.caption.bold()).frame(maxWidth: .infinity)
    }

    private func color(_ fact: Fact) -> Color {
        let m = store.data.mastery[fact.key] ?? 0
        if m >= 3 { return .green }
        if m >= 1 { return .yellow }
        return .white.opacity(0.18)
    }
}
