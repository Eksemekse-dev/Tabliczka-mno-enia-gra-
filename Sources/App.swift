import SwiftUI

@main
struct TabliczkaApp: App {
    @State private var store = Store()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(store)
                .preferredColorScheme(.dark)
                .tint(.white)
        }
    }
}

struct HomeView: View {
    enum Screen: Hashable { case game(Level), exam, shop, progress }

    @Environment(Store.self) private var store
    @State private var path: [Screen] = []

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                GameBackground(id: store.data.background)
                ScrollView {
                    VStack(spacing: 14) {
                        Text("Tabliczka")
                            .font(.system(size: 44, weight: .black, design: .rounded))
                        PointsBadge(points: store.data.points)
                            .padding(.bottom, 10)
                        ForEach(Level.allCases) { level in
                            BigButton(title: level.name, subtitle: level.about,
                                      symbol: "gamecontroller.fill") { path.append(.game(level)) }
                        }
                        BigButton(title: "Nauka do egzaminu", subtitle: "Testy z chemii, geografii, historii i angielskiego", symbol: "graduationcap.fill", tint: .blue) { path.append(.exam) }
                        BigButton(title: "Sklep i skrzynki", symbol: "bag.fill", tint: .red) { path.append(.shop) }
                        BigButton(title: "Moje postępy", symbol: "square.grid.3x3.fill") { path.append(.progress) }
                    }
                    .padding(20)
                }
            }
            .navigationDestination(for: Screen.self) { screen in
                switch screen {
                case .game(let level): GameView(level: level)
                case .exam: ExamView()
                case .shop: ShopView()
                case .progress: ProgressMapView()
                }
            }
        }
    }
}
