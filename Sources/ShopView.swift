import SwiftUI

struct ShopView: View {
    @Environment(Store.self) private var store
    @State private var prize: String?

    var body: some View {
        ZStack {
            GameBackground(id: store.data.background)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    chest
                    Text("Ikony aplikacji").font(.title2.bold()).padding(.top, 8)
                    ForEach(ShopItem.all.filter { $0.kind == .icon }) { row($0) }
                    Text("Tła").font(.title2.bold()).padding(.top, 8)
                    ForEach(ShopItem.all.filter { $0.kind == .background }) { row($0) }
                }
                .padding(16)
            }
        }
        .navigationTitle("Sklep")
        .toolbar { PointsBadge(points: store.data.points) }
        .alert("Ze skrzynki wypadło:", isPresented: Binding(get: { prize != nil }, set: { if !$0 { prize = nil } })) {
            Button("Super") {}
        } message: {
            Text(prize ?? "")
        }
    }

    private var chest: some View {
        VStack(alignment: .leading, spacing: 4) {
            BigButton(title: "Otwórz skrzynkę", subtitle: "\(Store.chestPrice) punktów",
                      symbol: "shippingbox.fill", tint: .red) {
                prize = store.openChest()
            }
            .disabled(store.data.points < Store.chestPrice)
            .opacity(store.data.points < Store.chestPrice ? 0.5 : 1)
            Text("Szanse: 50 pkt 40% • 100 pkt 30% • 200 pkt 15% • tło lub ikona 15%. Rubinu w skrzynce nie ma. Gdy masz już wszystko ze skrzynki, zamiast przedmiotu wypada 200 pkt.")
                .font(.caption).opacity(0.75)
        }
    }

    private func row(_ item: ShopItem) -> some View {
        HStack(spacing: 14) {
            preview(item)
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading) {
                Text(item.name).font(.headline)
                if !store.owns(item) {
                    Label("\(item.price)", systemImage: "diamond.fill").font(.subheadline)
                }
            }
            Spacer()
            if store.isActive(item) {
                Image(systemName: "checkmark.circle.fill").font(.title2)
            } else if store.owns(item) {
                Button("Ustaw") { store.use(item) }.buttonStyle(.bordered)
            } else {
                Button("Kup") { store.buy(item) }
                    .buttonStyle(.bordered)
                    .disabled(store.data.points < item.price)
            }
        }
        .padding(12)
        .glass(20, tint: item.id == "icon.IconRubin" ? .red : nil)
    }

    @ViewBuilder
    private func preview(_ item: ShopItem) -> some View {
        if item.kind == .icon {
            Image(item.previewImage).resizable()
        } else {
            GameBackground(id: item.id)
        }
    }
}
