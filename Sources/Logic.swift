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
