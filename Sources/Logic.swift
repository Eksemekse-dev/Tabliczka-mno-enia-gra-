import Foundation

// Czysta logika gry (bez interfejsu), testowana w Tests/main.swift.

struct Fact: Hashable, Codable {
    let a: Int
    let b: Int

    var answer: Int { a * b }
    /// 7×8 i 8×7 to ten sam przykład do nauczenia.
    var key: String { "\(min(a, b))x\(max(a, b))" }
}

enum Level: String, CaseIterable, Identifiable {
    case easy, medium, hard
    var id: String { rawValue }

    var name: String {
        switch self {
        case .easy: return "Łatwy"
        case .medium: return "Średni"
        case .hard: return "Trudny"
        }
    }

    var about: String {
        switch self {
        case .easy: return "×1, ×2, ×3, ×4, ×5, ×10 • bot często się myli"
        case .medium: return "cała tabliczka • bot czasem się myli"
        case .hard: return "same ×6, ×7, ×8, ×9 • bot rzadko się myli"
        }
    }

    var botErrorChance: Double {
        switch self {
        case .easy: return 0.45
        case .medium: return 0.25
        case .hard: return 0.10
        }
    }

    var reward: Int {
        switch self {
        case .easy: return 10
        case .medium: return 15
        case .hard: return 22
        }
    }

    var penalty: Int {
        switch self {
        case .easy: return 3
        case .medium: return 5
        case .hard: return 7
        }
    }

    var winBonus: Int {
        switch self {
        case .easy: return 30
        case .medium: return 60
        case .hard: return 100
        }
    }

    var facts: [Fact] {
        let first: [Int]
        let second: [Int]
        switch self {
        case .easy: first = [1, 2, 3, 4, 5, 10]; second = Array(1...10)
        case .medium: first = Array(2...10); second = Array(2...10)
        case .hard: first = [6, 7, 8, 9]; second = [6, 7, 8, 9]
        }
        return first.flatMap { a in second.map { b in Fact(a: a, b: b) } }
    }
}

enum Rarity: String, Codable, CaseIterable {
    case common, rare, epic, legendary

    var label: String {
        switch self {
        case .common: return "Zwykły"
        case .rare: return "Rzadki"
        case .epic: return "Epicki"
        case .legendary: return "Legendarny"
        }
    }
}

enum PotionKind: String, Codable, CaseIterable, Identifiable {
    // Kupowane w sklepie (tanie -> drogie)
    case shield
    case freeze
    case x2
    case combo
    case titan
    // Rzadkie potki TYLKO ze skrzynek
    case x3
    case clover
    case fury
    case dragon

    var id: String { rawValue }

    var name: String {
        switch self {
        case .shield: return "Tarcza Ochronna"
        case .freeze: return "Mróz na Bota"
        case .x2: return "Potka 2× Punktów"
        case .combo: return "Potka Kombo"
        case .titan: return "Eliksir Tytana"
        case .x3: return "Złoty Płyn 3×"
        case .clover: return "Koniczyna Zwycięzcy"
        case .fury: return "Furia Geniusza 4×"
        case .dragon: return "Smocza Krew 5×"
        }
    }

    var subtitle: String {
        switch self {
        case .shield: return "Chroni przed karą przy błędzie (3 rundy)"
        case .freeze: return "Bot ma +35% szansy na błąd (3 rundy)"
        case .x2: return "2× punktów za dobre odpowiedzi (5 rund)"
        case .combo: return "Bonus +5, +10, +15… za serię trafień (6 rund)"
        case .titan: return "2× pkt + Tarcza + Mróz na Bota (10 rund)"
        case .x3: return "3× punktów za dobre odpowiedzi (5 rund)"
        case .clover: return "2× premia za wygraną z botem (1 mecz)"
        case .fury: return "4× punktów + Tarcza przed karą (4 rundy)"
        case .dragon: return "5× punktów za dobre odpowiedzi (3 rundy)"
        }
    }

    var symbol: String {
        switch self {
        case .shield: return "shield.fill"
        case .freeze: return "snowflake"
        case .x2: return "bolt.fill"
        case .combo: return "flame.fill"
        case .titan: return "crown.fill"
        case .x3: return "sparkles"
        case .clover: return "leaf.fill"
        case .fury: return "tornado"
        case .dragon: return "drop.fill"
        }
    }

    var price: Int? {
        switch self {
        case .shield: return 120
        case .freeze: return 150
        case .x2: return 200
        case .combo: return 380
        case .titan: return 1400
        case .x3, .clover, .fury, .dragon: return nil
        }
    }

    var chestOnly: Bool { price == nil }

    var rarity: Rarity {
        switch self {
        case .shield, .freeze, .x2: return .common
        case .combo, .x3, .clover: return .rare
        case .titan, .fury: return .epic
        case .dragon: return .legendary
        }
    }

    var rounds: Int {
        switch self {
        case .shield: return 3
        case .freeze: return 3
        case .x2: return 5
        case .combo: return 6
        case .titan: return 10
        case .x3: return 5
        case .clover: return 1
        case .fury: return 4
        case .dragon: return 3
        }
    }

    var multiplier: Int {
        switch self {
        case .x2, .titan: return 2
        case .x3: return 3
        case .fury: return 4
        case .dragon: return 5
        default: return 1
        }
    }

    var hasShield: Bool { self == .shield || self == .titan || self == .fury }
    var freezesBot: Bool { self == .freeze || self == .titan }
    var hasCombo: Bool { self == .combo }
    var doublesWinBonus: Bool { self == .clover }
}

enum ChestTier: String, CaseIterable, Identifiable {
    case standard, rare, epic, legendary
    var id: String { rawValue }

    var name: String {
        switch self {
        case .standard: return "Zwykła Skrzynia"
        case .rare: return "Rzadka Skrzynia"
        case .epic: return "Epicka Skrzynia"
        case .legendary: return "Legendarna Skrzynia"
        }
    }

    var price: Int {
        switch self {
        case .standard: return 150
        case .rare: return 450
        case .epic: return 1000
        case .legendary: return 2500
        }
    }

    var symbol: String {
        switch self {
        case .standard: return "shippingbox.fill"
        case .rare: return "cube.box.fill"
        case .epic: return "gift.fill"
        case .legendary: return "crown.fill"
        }
    }

    var description: String {
        switch self {
        case .standard:
            return "50–200 pkt, zwykłe tła/ikony i podstawowe potki (5% na rzadką potkę)."
        case .rare:
            return "150–450 pkt, gwarantowana potka lub tło! Szansa na Złoty Płyn 3× i rzadkie tła."
        case .epic:
            return "350–900 pkt, duża szansa na Furię 4×, Koniczynę i epickie tła tylko ze skrzynki."
        case .legendary:
            return "1000–2500 pkt + gwarantowany epicki/legendarny drop: Smocza Krew 5× lub legendarne tło!"
        }
    }

    var rarity: Rarity {
        switch self {
        case .standard: return .common
        case .rare: return .rare
        case .epic: return .epic
        case .legendary: return .legendary
        }
    }
}

enum PotionEngine {
    /// Potki można aktywować WYŁĄCZNIE zanim pojawi się odpowiedź (nie w trakcie podglądu ani powtórki!).
    static func canActivate(isAnswerRevealed: Bool, inRecallPhase: Bool) -> Bool {
        !isAnswerRevealed && !inRecallPhase
    }

    static func activeMultiplier(active: [String: Int]) -> Int {
        var best = 1
        for (raw, left) in active where left > 0 {
            if let kind = PotionKind(rawValue: raw) {
                best = max(best, kind.multiplier)
            }
        }
        return best
    }

    static func calculateReward(base: Int, active: [String: Int], streak: Int) -> (points: Int, multiplier: Int, comboBonus: Int) {
        let mult = activeMultiplier(active: active)
        let hasCombo = (active[PotionKind.combo.rawValue] ?? 0) > 0
        let comboBonus = hasCombo ? max(1, streak) * 5 : 0
        return (base * mult + comboBonus, mult, comboBonus)
    }

    static func calculatePenalty(base: Int, active: [String: Int]) -> (penalty: Int, shielded: Bool) {
        for (raw, left) in active where left > 0 {
            if let kind = PotionKind(rawValue: raw), kind.hasShield {
                return (0, true)
            }
        }
        return (base, false)
    }

    static func botErrorChance(base: Double, active: [String: Int]) -> Double {
        for (raw, left) in active where left > 0 {
            if let kind = PotionKind(rawValue: raw), kind.freezesBot {
                return min(0.90, base + 0.35)
            }
        }
        return base
    }
}

/// Wybiera przykłady: słabo umiane częściej, a pomylone wracają po chwili.
struct Trainer {
    static let maxMastery = 5
    private(set) var asked = 0
    private var retries: [(fact: Fact, due: Int)] = []
    private var lastKey = ""

    mutating func next(level: Level, mastery: [String: Int]) -> Fact {
        asked += 1
        if let i = retries.firstIndex(where: { $0.due <= asked && $0.fact.key != lastKey }) {
            let fact = retries.remove(at: i).fact
            lastKey = fact.key
            return fact
        }

        let pool = level.facts.filter { $0.key != lastKey }
        let weights = pool.map { Double(Trainer.maxMastery + 1 - (mastery[$0.key] ?? 0)) }
        var roll = Double.random(in: 0..<weights.reduce(0, +))
        var chosen = pool[pool.count - 1]
        for (fact, weight) in zip(pool, weights) {
            roll -= weight
            if roll < 0 { chosen = fact; break }
        }
        lastKey = chosen.key
        return chosen
    }

    mutating func retryLater(_ fact: Fact) {
        retries.removeAll { $0.fact.key == fact.key }
        retries.append((fact, asked + 2))
    }
}

enum Bot {
    static func answer(_ fact: Fact, errorChance: Double) -> Int {
        guard Double.random(in: 0..<1) < errorChance else { return fact.answer }
        // Błędy podobne do ludzkich: o jeden "skok" za dużo albo za mało.
        let wrong = [fact.answer + fact.a, fact.answer - fact.a,
                     fact.answer + fact.b, fact.answer - fact.b,
                     fact.answer + 1, fact.answer + 10]
            .filter { $0 > 0 && $0 != fact.answer }
        return wrong.randomElement() ?? fact.answer + 1
    }
}

enum Hint {
    static func text(for f: Fact) -> String {
        let a = f.a, b = f.b, r = f.answer
        if f.key == "7x8" { return "Zapamiętaj rządek 5, 6, 7, 8 → 56 = 7 × 8" }
        func other(_ n: Int) -> Int? { a == n ? b : (b == n ? a : nil) }
        if let n = other(1) { return "Razy 1 nic się nie zmienia: \(n)" }
        if let n = other(10) { return "Razy 10: dopisz zero do \(n) → \(r)" }
        if let n = other(2) { return "Razy 2 to podwojenie: \(n) + \(n) = \(r)" }
        if let n = other(9) { return "\(n) × 10 = \(n * 10), odejmij \(n) → \(r)" }
        if let n = other(5) { return "\(n) × 10 = \(n * 10), weź połowę → \(r)" }
        if let n = other(4) { return "Podwój dwa razy: \(n) → \(n * 2) → \(r)" }
        if let n = other(3) { return "\(n) × 2 = \(n * 2), dodaj \(n) → \(r)" }
        if let n = other(6) { return "\(n) × 5 = \(n * 5), dodaj \(n) → \(r)" }
        if let n = other(8) { return "Podwój trzy razy: \(n) → \(n * 2) → \(n * 4) → \(r)" }
        return "\(a) × 5 = \(a * 5) i \(a) × \(b - 5) = \(a * (b - 5)), razem \(r)"
    }
}
