import SwiftUI

struct ShopItem: Identifiable {
    enum Kind { case background, icon }
    let id: String
    let name: String
    let kind: Kind
    let price: Int?
    var fromChest: Bool = true
    var rarity: Rarity = .common

    var chestOnly: Bool { price == nil }

    static let all: [ShopItem] = [
        // Tła darmowe i tanie
        ShopItem(id: "bg.red", name: "Czerwień", kind: .background, price: 0, rarity: .common),
        ShopItem(id: "bg.mint", name: "Miętowy Chłód", kind: .background, price: 80, rarity: .common),
        ShopItem(id: "bg.ocean", name: "Błękit Oceanu", kind: .background, price: 150, rarity: .common),
        ShopItem(id: "bg.forest", name: "Leśny Szmaragd", kind: .background, price: 220, rarity: .common),

        // Tła średnie
        ShopItem(id: "bg.lava", name: "Lawa", kind: .background, price: 300, rarity: .common),
        ShopItem(id: "bg.sunset", name: "Złoty Zachód", kind: .background, price: 420, rarity: .rare),
        ShopItem(id: "bg.night", name: "Nocne niebo", kind: .background, price: 500, rarity: .rare),
        ShopItem(id: "bg.cyber", name: "Neonowy Cyber", kind: .background, price: 850, rarity: .rare),
        ShopItem(id: "bg.ruby", name: "Rubinowa jaskinia", kind: .background, price: 1200, rarity: .epic),

        // Tła drogie
        ShopItem(id: "bg.gold", name: "Złoty Skarbiec", kind: .background, price: 2200, rarity: .epic),
        ShopItem(id: "bg.void", name: "Czarna Dziura", kind: .background, price: 3500, rarity: .epic),
        ShopItem(id: "bg.diamond", name: "Diamentowy Pałac", kind: .background, price: 5000, rarity: .legendary),

        // Tła TYLKO ZE SKRZYNEK
        ShopItem(id: "bg.prism", name: "Pryzmat Kryształu", kind: .background, price: nil, fromChest: true, rarity: .rare),
        ShopItem(id: "bg.aurora", name: "Zorza Polarna", kind: .background, price: nil, fromChest: true, rarity: .epic),
        ShopItem(id: "bg.galaxy", name: "Głęboki Kosmos", kind: .background, price: nil, fromChest: true, rarity: .legendary),
        ShopItem(id: "bg.dragon", name: "Smocza Kuźnia", kind: .background, price: nil, fromChest: true, rarity: .legendary),

        // Ikony aplikacji
        ShopItem(id: "icon.default", name: "Zwykła", kind: .icon, price: 0, rarity: .common),
        ShopItem(id: "icon.IconOgien", name: "Ogień", kind: .icon, price: 400, rarity: .rare),
        ShopItem(id: "icon.IconNoc", name: "Noc", kind: .icon, price: 700, rarity: .epic),
        ShopItem(id: "icon.IconRubin", name: "Rubin Liquid Glass", kind: .icon, price: 3000, fromChest: false, rarity: .legendary),
    ]

    var iconName: String? {
        id == "icon.default" ? nil : String(id.dropFirst("icon.".count))
    }

    var previewImage: String { "Preview" + (iconName ?? "AppIcon") }
}

struct PotionBundle: Identifiable {
    let id: String
    let name: String
    let subtitle: String
    let price: Int
    let rarity: Rarity
    let contents: [PotionKind: Int]

    static let all: [PotionBundle] = [
        PotionBundle(
            id: "bundle.starter",
            name: "Pakiet Startowy",
            subtitle: "1× Potka 2× Punktów + 1× Tarcza",
            price: 280,
            rarity: .common,
            contents: [.x2: 1, .shield: 1]
        ),
        PotionBundle(
            id: "bundle.mega",
            name: "Mega Zestaw Mistrza",
            subtitle: "2× Potka 2× + 2× Tarcza + 2× Mróz na Bota",
            price: 790,
            rarity: .epic,
            contents: [.x2: 2, .shield: 2, .freeze: 2]
        ),
    ]
}

struct SaveData: Codable {
    var points = 0
    var owned: Set<String> = ["bg.red", "icon.default"]
    var background = "bg.red"
    var icon = "icon.default"
    var mastery: [String: Int] = [:]
    var examMastery: [String: Int] = [:]
    var examDue: [String: Date] = [:]
    var potions: [String: Int] = [:]
    var activePotions: [String: Int] = [:]

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        points = try c.decodeIfPresent(Int.self, forKey: .points) ?? 0
        owned = try c.decodeIfPresent(Set<String>.self, forKey: .owned) ?? ["bg.red", "icon.default"]
        background = try c.decodeIfPresent(String.self, forKey: .background) ?? "bg.red"
        icon = try c.decodeIfPresent(String.self, forKey: .icon) ?? "icon.default"
        mastery = try c.decodeIfPresent([String: Int].self, forKey: .mastery) ?? [:]
        examMastery = try c.decodeIfPresent([String: Int].self, forKey: .examMastery) ?? [:]
        examDue = try c.decodeIfPresent([String: Date].self, forKey: .examDue) ?? [:]
        potions = try c.decodeIfPresent([String: Int].self, forKey: .potions) ?? [:]
        activePotions = try c.decodeIfPresent([String: Int].self, forKey: .activePotions) ?? [:]
    }
}

@Observable
final class Store {
    static let chestPrice = ChestTier.standard.price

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

    /// Powtórki rozłożone w czasie: 1, 3, 7, 14 i 30 dni.
    func recordExamAnswer(_ questionID: String, correct: Bool) {
        let current = data.examMastery[questionID] ?? 0
        let level = correct ? min(5, current + 1) : max(0, current - 2)
        data.examMastery[questionID] = level

        if correct {
            add(10)
            let intervals: [TimeInterval] = [86_400, 259_200, 604_800, 1_209_600, 2_592_000]
            data.examDue[questionID] = Date().addingTimeInterval(intervals[max(0, level - 1)])
        } else {
            data.examDue[questionID] = Date().addingTimeInterval(60)
        }
    }

    func owns(_ item: ShopItem) -> Bool { data.owned.contains(item.id) }

    func isActive(_ item: ShopItem) -> Bool {
        item.id == data.background || item.id == data.icon
    }

    func buy(_ item: ShopItem) {
        guard let price = item.price, !owns(item), data.points >= price else { return }
        data.points -= price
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

    // MARK: - Potki (Sklep i Ekwipunek)

    func potionCount(_ kind: PotionKind) -> Int {
        data.potions[kind.rawValue] ?? 0
    }

    func activeRounds(_ kind: PotionKind) -> Int {
        data.activePotions[kind.rawValue] ?? 0
    }

    func buyPotion(_ kind: PotionKind) {
        guard let price = kind.price, data.points >= price else { return }
        data.points -= price
        data.potions[kind.rawValue, default: 0] += 1
    }

    func buyBundle(_ bundle: PotionBundle) {
        guard data.points >= bundle.price else { return }
        data.points -= bundle.price
        for (kind, count) in bundle.contents {
            data.potions[kind.rawValue, default: 0] += count
        }
    }

    /// Aktywuje potkę tylko wtedy, gdy odpowiedź nie została jeszcze odkryta!
    @discardableResult
    func activatePotion(_ kind: PotionKind, isAnswerRevealed: Bool, inRecallPhase: Bool) -> Bool {
        guard PotionEngine.canActivate(isAnswerRevealed: isAnswerRevealed, inRecallPhase: inRecallPhase) else {
            return false
        }
        let owned = data.potions[kind.rawValue] ?? 0
        guard owned > 0 else { return false }
        data.potions[kind.rawValue] = owned - 1
        data.activePotions[kind.rawValue, default: 0] += kind.rounds
        return true
    }

    func consumeRoundPotions() {
        for kind in PotionKind.allCases where !kind.doublesWinBonus {
            if let left = data.activePotions[kind.rawValue], left > 0 {
                let next = left - 1
                if next <= 0 {
                    data.activePotions.removeValue(forKey: kind.rawValue)
                } else {
                    data.activePotions[kind.rawValue] = next
                }
            }
        }
    }

    func consumeWinPotion() -> Bool {
        if let left = data.activePotions[PotionKind.clover.rawValue], left > 0 {
            if left <= 1 {
                data.activePotions.removeValue(forKey: PotionKind.clover.rawValue)
            } else {
                data.activePotions[PotionKind.clover.rawValue] = left - 1
            }
            return true
        }
        return false
    }

    // MARK: - Skrzynki

    func openChest(_ tier: ChestTier = .standard) -> String? {
        guard data.points >= tier.price else { return nil }
        data.points -= tier.price
        let roll = Int.random(in: 0..<100)

        switch tier {
        case .standard:
            if roll >= 95 {
                return grantPotion(.x3)
            } else if roll >= 80, let item = pickChestItem(maxRarity: .rare) {
                return grantItem(item)
            } else if roll >= 62 {
                let pot: PotionKind = [.shield, .freeze, .x2].randomElement() ?? .x2
                return grantPotion(pot)
            } else {
                let pts = roll < 28 ? 50 : (roll < 48 ? 100 : 200)
                data.points += pts
                return "+\(pts) punktów"
            }

        case .rare:
            if roll >= 86, let item = pickChestItem(maxRarity: .epic) {
                return grantItem(item)
            } else if roll >= 62 {
                let pot: PotionKind = [.x3, .clover, .combo, .x2].randomElement() ?? .x3
                return grantPotion(pot)
            } else if roll >= 45 {
                let pot: PotionKind = [.shield, .freeze].randomElement() ?? .shield
                return grantPotion(pot)
            } else {
                let pts = roll < 20 ? 150 : (roll < 35 ? 300 : 450)
                data.points += pts
                return "+\(pts) punktów"
            }

        case .epic:
            if roll >= 80, let item = pickChestItem(maxRarity: .legendary) {
                return grantItem(item)
            } else if roll >= 52 {
                let pot: PotionKind = [.fury, .x3, .clover, .combo, .titan].randomElement() ?? .fury
                return grantPotion(pot)
            } else if roll >= 35 {
                let pts = 350
                data.points += pts
                let pot: PotionKind = [.x2, .x3].randomElement() ?? .x2
                data.potions[pot.rawValue, default: 0] += 1
                return "+\(pts) pkt + \(pot.name)!"
            } else {
                let pts = roll < 18 ? 600 : 900
                data.points += pts
                return "+\(pts) punktów"
            }

        case .legendary:
            // Zawsze coś epickiego lub legendarnego!
            if roll >= 62, let item = pickChestItem(minRarity: .epic, maxRarity: .legendary) {
                data.points += 500
                return "\(grantItem(item)) + 500 pkt!"
            } else if roll >= 25 {
                let pot: PotionKind = roll >= 45 ? .dragon : [.fury, .clover, .x3].randomElement()!
                data.points += 400
                return "\(grantPotion(pot)) + 400 pkt!"
            } else {
                let pts = roll < 12 ? 1500 : 2500
                data.points += pts
                data.potions[PotionKind.dragon.rawValue, default: 0] += 1
                return "+\(pts) pkt + Smocza Krew 5×!"
            }
        }
    }

    private func pickChestItem(minRarity: Rarity = .common, maxRarity: Rarity) -> ShopItem? {
        let order: [Rarity] = [.common, .rare, .epic, .legendary]
        guard let minIdx = order.firstIndex(of: minRarity),
              let maxIdx = order.firstIndex(of: maxRarity) else { return nil }
        let pool = ShopItem.all.filter { item in
            guard item.fromChest, !owns(item), let idx = order.firstIndex(of: item.rarity) else { return false }
            return idx >= minIdx && idx <= maxIdx
        }
        return pool.randomElement()
    }

    private func grantItem(_ item: ShopItem) -> String {
        data.owned.insert(item.id)
        return item.kind == .icon
            ? "Nowa ikona „\(item.name)” [\(item.rarity.label)]!"
            : "Nowe tło „\(item.name)” [\(item.rarity.label)]!"
    }

    private func grantPotion(_ kind: PotionKind) -> String {
        data.potions[kind.rawValue, default: 0] += 1
        return "Potka: \(kind.name) [\(kind.rarity.label)]!"
    }
}
