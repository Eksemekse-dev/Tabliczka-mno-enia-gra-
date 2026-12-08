import SwiftUI

struct ShopView: View {
    enum Tab: String, CaseIterable {
        case chests = "Skrzynki"
        case potions = "Potki"
        case cosmetics = "Wygląd"
    }

    @Environment(Store.self) private var store
    @State private var tab: Tab = .chests
    @State private var prize: String?

    var body: some View {
        ZStack {
            GameBackground(id: store.data.background)
            VStack(spacing: 0) {
                Picker("Kategoria", selection: $tab) {
                    ForEach(Tab.allCases, id: \.self) { t in
                        Text(t.rawValue).tag(t)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 6)

                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        switch tab {
                        case .chests:
                            chestsSection
                        case .potions:
                            potionsSection
                        case .cosmetics:
                            cosmeticsSection
                        }
                    }
                    .padding(16)
                }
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

    // MARK: - Skrzynki

    private var chestsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Wybierz skrzynkę")
                .font(.title2.bold())
            Text("Droższe skrzynki dają rzadkie tła i potki 3× / 4× / 5×, których nie da się kupić w sklepie!")
                .font(.caption)
                .opacity(0.8)

            ForEach(ChestTier.allCases) { tier in
                chestCard(tier)
            }
        }
    }

    private func chestCard(_ tier: ChestTier) -> some View {
        let canBuy = store.data.points >= tier.price
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Image(systemName: tier.symbol)
                    .font(.title)
                    .foregroundStyle(tier.rarity.color)
                    .frame(width: 44, height: 44)
                    .background(tier.rarity.color.opacity(0.18), in: RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(tier.name).font(.headline)
                        RarityBadge(rarity: tier.rarity)
                    }
                    Label("\(tier.price) pkt", systemImage: "diamond.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white.opacity(0.9))
                }

                Spacer()

                Button("Otwórz") {
                    prize = store.openChest(tier)
                }
                .buttonStyle(.borderedProminent)
                .tint(tier.rarity.color)
                .disabled(!canBuy)
            }

            Text(tier.description)
                .font(.caption)
                .opacity(0.8)
        }
        .padding(14)
        .glass(20, tint: tier.rarity.color)
        .opacity(canBuy ? 1 : 0.65)
    }

    // MARK: - Potki i Boosty

    private var potionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Zasada fair-play: potkę możesz włączyć tylko PRZED pokazaniem odpowiedzi.")
                .font(.caption)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glass(14, tint: .blue)

            Text("Potki w sklepie").font(.title2.bold()).padding(.top, 4)
            ForEach(PotionKind.allCases.filter { !$0.chestOnly }) { potionRow($0) }

            Text("Zestawy potek").font(.title2.bold()).padding(.top, 8)
            ForEach(PotionBundle.all) { bundleRow($0) }

            Text("Rzadkie potki (tylko ze skrzynek)").font(.title2.bold()).padding(.top, 8)
            ForEach(PotionKind.allCases.filter { $0.chestOnly }) { potionRow($0) }
        }
    }

    private func potionRow(_ kind: PotionKind) -> some View {
        let count = store.potionCount(kind)
        let activeLeft = store.activeRounds(kind)

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Image(systemName: kind.symbol)
                    .font(.title2)
                    .foregroundStyle(kind.rarity.color)
                    .frame(width: 46, height: 46)
                    .background(kind.rarity.color.opacity(0.2), in: RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(kind.name).font(.headline)
                        RarityBadge(rarity: kind.rarity)
                    }
                    Text(kind.subtitle).font(.caption).opacity(0.8)
                }

                Spacer()
            }

            HStack {
                if count > 0 {
                    Text("W plecaku: \(count)×")
                        .font(.caption.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.white.opacity(0.14), in: Capsule())
                }
                if activeLeft > 0 {
                    Text("Aktywna (\(activeLeft) r.)")
                        .font(.caption.bold())
                        .foregroundStyle(.green)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.green.opacity(0.18), in: Capsule())
                }

                Spacer()

                if count > 0 {
                    Button("Użyj") {
                        store.activatePotion(kind, isAnswerRevealed: false, inRecallPhase: false)
                    }
                    .buttonStyle(.bordered)
                }

                if let price = kind.price {
                    Button {
                        store.buyPotion(kind)
                    } label: {
                        Label("\(price)", systemImage: "diamond.fill")
                            .font(.subheadline.bold())
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(kind.rarity.color)
                    .disabled(store.data.points < price)
                } else {
                    Label("Tylko skrzynka", systemImage: "lock.fill")
                        .font(.caption.bold())
                        .foregroundStyle(kind.rarity.color)
                }
            }
        }
        .padding(12)
        .glass(20, tint: kind.chestOnly ? kind.rarity.color : nil)
    }

    private func bundleRow(_ bundle: PotionBundle) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "bag.fill")
                .font(.title2)
                .foregroundStyle(bundle.rarity.color)
                .frame(width: 46, height: 46)
                .background(bundle.rarity.color.opacity(0.2), in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(bundle.name).font(.headline)
                    RarityBadge(rarity: bundle.rarity)
                }
                Text(bundle.subtitle).font(.caption).opacity(0.8)
            }

            Spacer()

            Button {
                store.buyBundle(bundle)
            } label: {
                Label("\(bundle.price)", systemImage: "diamond.fill")
                    .font(.subheadline.bold())
            }
            .buttonStyle(.borderedProminent)
            .tint(bundle.rarity.color)
            .disabled(store.data.points < bundle.price)
        }
        .padding(12)
        .glass(20, tint: bundle.rarity.color)
    }

    // MARK: - Wygląd (Tła i Ikony)

    private var cosmeticsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ikony aplikacji").font(.title2.bold())
            ForEach(ShopItem.all.filter { $0.kind == .icon }) { row($0) }

            Text("Tła (tanie i drogie)").font(.title2.bold()).padding(.top, 8)
            ForEach(ShopItem.all.filter { $0.kind == .background && !$0.chestOnly }) { row($0) }

            Text("Ekskluzywne tła (tylko ze skrzynek)").font(.title2.bold()).padding(.top, 8)
            ForEach(ShopItem.all.filter { $0.kind == .background && $0.chestOnly }) { row($0) }
        }
    }

    private func row(_ item: ShopItem) -> some View {
        HStack(spacing: 14) {
            preview(item)
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(item.name).font(.headline)
                    RarityBadge(rarity: item.rarity)
                }
                if !store.owns(item) {
                    if let price = item.price {
                        Label("\(price)", systemImage: "diamond.fill").font(.subheadline)
                    } else {
                        Label("Tylko ze skrzynki", systemImage: "shippingbox.fill")
                            .font(.caption.bold())
                            .foregroundStyle(item.rarity.color)
                    }
                }
            }

            Spacer()

            if store.isActive(item) {
                Image(systemName: "checkmark.circle.fill").font(.title2)
            } else if store.owns(item) {
                Button("Ustaw") { store.use(item) }.buttonStyle(.bordered)
            } else if let price = item.price {
                Button("Kup") { store.buy(item) }
                    .buttonStyle(.bordered)
                    .disabled(store.data.points < price)
            } else {
                Image(systemName: "lock.fill")
                    .font(.title3)
                    .opacity(0.6)
            }
        }
        .padding(12)
        .glass(20, tint: item.id == "icon.IconRubin" ? .red : (item.chestOnly ? item.rarity.color : nil))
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
