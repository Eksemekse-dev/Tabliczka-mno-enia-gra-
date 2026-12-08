import SwiftUI

struct ShopItem: Identifiable {
    enum Kind { case background, icon }
    let id: String
    let name: String
    let kind: Kind
    let price: Int
    var fromChest: Bool = true

    static let all: [ShopItem] = [
        ShopItem(id: "bg.red", name: "Czerwień", kind: .background, price: 0),
        ShopItem(id: "bg.lava", name: "Lawa", kind: .background, price: 300),
        ShopItem(id: "bg.night", name: "Nocne niebo", kind: .background, price: 500),
        ShopItem(id: "bg.ruby", name: "Rubinowa jaskinia", kind: .background, price: 1200),
        ShopItem(id: "icon.default", name: "Zwykła", kind: .icon, price: 0),
        ShopItem(id: "icon.IconOgien", name: "Ogień", kind: .icon, price: 400),
        ShopItem(id: "icon.IconNoc", name: "Noc", kind: .icon, price: 700),
        ShopItem(id: "icon.IconRubin", name: "Rubin Liquid Glass", kind: .icon, price: 3000, fromChest: false),
    ]

    var iconName: String? {
        id == "icon.default" ? nil : String(id.dropFirst("icon.".count))
    }
    var previewImage: String { "Preview" + (iconName ?? "AppIcon") }
}

struct SaveData: Codable {
    var points = 0
    var owned: Set<String> = ["bg.red", "icon.default"]
    var background = "bg.red"
    var icon = "icon.default"
    var mastery: [String: Int] = [:]
}

@Observable
final class Store {
    static let chestPrice = 150

    private(set) var data: SaveData {
        didSet {
            if let raw = try? JSONEncoder().encode(data) {
                UserDefaults.standard.set(raw, forKey: "save")
            }
        }
    }

    init() {
        if let raw = UserDefaults.standard.data(forKey: "save"),
           let saved = try? JSONDecoder().decode(SaveData.self, from: raw) {
            data = saved
        } else {
            data = SaveData()
        }
    }

    func add(_ points: Int) { data.points = max(0, data.points + points) }

    func learned(_ fact: Fact, correct: Bool) {
        let now = data.mastery[fact.key] ?? 0
        data.mastery[fact.key] = correct ? min(Trainer.maxMastery, now + 1) : max(0, now - 2)
    }

    func owns(_ item: ShopItem) -> Bool { data.owned.contains(item.id) }

    func isActive(_ item: ShopItem) -> Bool {
        item.id == data.background || item.id == data.icon
    }

    func buy(_ item: ShopItem) {
        guard !owns(item), data.points >= item.price else { return }
        data.points -= item.price
        data.owned.insert(item.id)
        use(item)
    }

    func use(_ item: ShopItem) {
        guard owns(item) else { return }
        switch item.kind {
        case .background:
            data.background = item.id
        case .icon:
            UIApplication.shared.setAlternateIconName(item.iconName) { error in
                if error == nil {
                    DispatchQueue.main.async { self.data.icon = item.id }
                }
            }
        }
    }

    /// Szanse: 40% → 50 pkt, 30% → 100 pkt, 15% → 200 pkt, 15% → przedmiot.
    func openChest() -> String? {
        guard data.points >= Store.chestPrice else { return nil }
        data.points -= Store.chestPrice
        let roll = Int.random(in: 0..<100)
        if roll >= 85, let item = ShopItem.all.filter({ $0.fromChest && !owns($0) }).randomElement() {
            data.owned.insert(item.id)
            return item.kind == .icon ? "Nowa ikona „\(item.name)”!" : "Nowe tło „\(item.name)”!"
        }
        let prize = roll < 40 ? 50 : (roll < 70 ? 100 : 200)
        data.points += prize
        return "+\(prize) punktów"
    }
}
