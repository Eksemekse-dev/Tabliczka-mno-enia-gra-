import SwiftUI

struct GameView: View {
    enum Phase: Equatable {
        case answering, correct, study, recall, botThinking, botResult(Int), finished
    }

    static let rounds = 10

    let level: Level

    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var trainer = Trainer()
    @State private var fact = Fact(a: 2, b: 2)
    @State private var input = ""
    @State private var phase = Phase.answering
    @State private var round = 1
    @State private var myScore = 0
    @State private var botScore = 0
    @State private var streak = 0
    @State private var recallMissed = false
    @State private var started = false
    @State private var pending: Task<Void, Never>?

    @State private var lastGain = 0
    @State private var lastMultiplier = 1
    @State private var lastShielded = false
    @State private var finalWinBonus = 0
    @State private var cloverUsed = false

    private var isAnswerRevealed: Bool {
        phase == .study || phase == .correct
    }

    private var canUsePotionsNow: Bool {
        phase == .answering && PotionEngine.canActivate(isAnswerRevealed: isAnswerRevealed, inRecallPhase: phase == .recall)
    }

    var body: some View {
        ZStack {
            GameBackground(id: store.data.background)
            if phase == .finished { summary } else { board }
        }
        .navigationTitle(level.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { PointsBadge(points: store.data.points) }
        .onAppear {
            guard !started else { return }
            started = true
            fact = trainer.next(level: level, mastery: store.data.mastery)
        }
        .onDisappear { pending?.cancel() }
    }

    private var board: some View {
        VStack(spacing: 12) {
            HStack {
                score("Ty", myScore)
                Spacer()
                VStack(spacing: 2) {
                    Text("Runda \(round)/\(GameView.rounds)").font(.subheadline.bold())
                    if streak >= 2 {
                        Text("Seria \(streak)🔥").font(.caption.bold()).foregroundStyle(.orange)
                    }
                }
                Spacer()
                score("Bot", botScore)
            }

            activePotionsBar

            Spacer(minLength: 0)
            card
            Spacer(minLength: 0)

            potionBelt

            if phase == .study {
                BigButton(title: "Zapamiętane, schowaj wynik", symbol: "eye.slash.fill", tint: .red) {
                    input = ""
                    phase = .recall
                }
            } else {
                keypad
                    .disabled(!(phase == .answering || phase == .recall))
                    .opacity(phase == .answering || phase == .recall ? 1 : 0.4)
            }
        }
        .padding(16)
    }

    @ViewBuilder
    private var activePotionsBar: some View {
        let active = PotionKind.allCases.filter { store.activeRounds($0) > 0 }
        if !active.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(active) { kind in
                        HStack(spacing: 4) {
                            Image(systemName: kind.symbol)
                            Text("\(kind.name) (\(store.activeRounds(kind)))")
                        }
                        .font(.caption2.bold())
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(kind.rarity.color.opacity(0.28), in: Capsule())
                        .overlay(Capsule().stroke(kind.rarity.color.opacity(0.75), lineWidth: 1))
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var potionBelt: some View {
        let owned = PotionKind.allCases.filter { store.potionCount($0) > 0 }
        if !owned.isEmpty && (phase == .answering || phase == .study || phase == .recall) {
            VStack(alignment: .leading, spacing: 4) {
                if !canUsePotionsNow {
                    Text("Potki zablokowane po odkryciu wyniku")
                        .font(.caption2.bold())
                        .foregroundStyle(.orange)
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(owned) { kind in
                            Button {
                                store.activatePotion(kind, isAnswerRevealed: isAnswerRevealed, inRecallPhase: phase == .recall)
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: kind.symbol)
                                    Text("\(kind.name) ×\(store.potionCount(kind))")
                                }
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .glass(14, tint: kind.rarity.color)
                            }
                            .buttonStyle(.plain)
                            .disabled(!canUsePotionsNow)
                            .opacity(canUsePotionsNow ? 1 : 0.4)
                        }
                    }
                }
            }
        }
    }

    private func score(_ name: String, _ value: Int) -> some View {
        VStack {
            Text(name).font(.caption)
            Text("\(value)").font(.title.bold().monospacedDigit())
        }
        .frame(width: 80)
        .padding(.vertical, 6)
        .glass(16)
    }

    private var card: some View {
        VStack(spacing: 10) {
            Text(caption).font(.headline).multilineTextAlignment(.center)
            Text("\(fact.a) × \(fact.b)")
                .font(.system(size: 62, weight: .black, design: .rounded))
            Text(shownAnswer)
                .font(.system(size: 46, weight: .bold, design: .rounded).monospacedDigit())
                .frame(height: 56)
            if phase == .study {
                Text(Hint.text(for: fact)).font(.title3).multilineTextAlignment(.center)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .glass(30, tint: cardTint)
    }

    private var caption: String {
        switch phase {
        case .answering:
            let mult = PotionEngine.activeMultiplier(active: store.data.activePotions)
            return mult > 1 ? "Twoja kolej (aktywne \(mult)× pkt!)" : "Twoja kolej"
        case .correct:
            return lastMultiplier > 1 ? "Dobrze! +\(lastGain) (\(lastMultiplier)×!)" : "Dobrze! +\(lastGain)"
        case .study:
            return lastShielded ? "Tarcza uratowała punkty! Popatrz:" : "Nie tym razem (−\(level.penalty)). Popatrz:"
        case .recall:
            return recallMissed ? "Spróbuj jeszcze raz" : "Teraz wpisz z pamięci"
        case .botThinking:
            return "Bot myśli…"
        case .botResult(let answer):
            return answer == fact.answer ? "Bot odpowiedział dobrze" : "Bot się pomylił!"
        case .finished:
            return ""
        }
    }

    private var shownAnswer: String {
        switch phase {
        case .study, .correct: return "= \(fact.answer)"
        case .botThinking: return "= …"
        case .botResult(let answer): return "= \(answer)"
        default: return input.isEmpty ? "= ?" : "= \(input)"
        }
    }

    private var cardTint: Color? {
        switch phase {
        case .correct: return .green
        case .study: return .red
        default: return nil
        }
    }

    private var keypad: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
            ForEach(["1", "2", "3", "4", "5", "6", "7", "8", "9", "⌫", "0", "OK"], id: \.self) { key in
                Button { press(key) } label: {
                    Text(key)
                        .font(.title.bold())
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .glass(18, tint: key == "OK" ? .red : nil)
            }
        }
    }

    private var summary: some View {
        VStack(spacing: 16) {
            Text(myScore > botScore ? "Wygrana! 🏆" : (myScore == botScore ? "Remis 🤝" : "Bot wygrał 🤖"))
                .font(.largeTitle.bold())
            Text("Ty \(myScore) : \(botScore) Bot").font(.title2.monospacedDigit())
            if myScore > botScore {
                if cloverUsed {
                    Text("Premia za wygraną (2× Koniczyna!): +\(finalWinBonus)")
                        .foregroundStyle(.green)
                        .bold()
                } else {
                    Text("Premia za wygraną: +\(finalWinBonus)")
                }
            }
            BigButton(title: "Jeszcze raz", symbol: "arrow.clockwise", tint: .red) { restart() }
            BigButton(title: "Menu", symbol: "house.fill") { dismiss() }
        }
        .padding(24)
    }

    // MARK: - Przebieg gry

    private func press(_ key: String) {
        switch key {
        case "⌫": if !input.isEmpty { input.removeLast() }
        case "OK": submit()
        default: if input.count < 3 { input += key }
        }
    }

    private func submit() {
        guard let value = Int(input) else { return }
        let ok = value == fact.answer

        if phase == .recall {
            if ok {
                startBotTurn()
            } else {
                recallMissed = true
                input = ""
                phase = .study
            }
            return
        }

        guard phase == .answering else { return }
        store.learned(fact, correct: ok)

        if ok {
            streak += 1
            let res = PotionEngine.calculateReward(
                base: level.reward,
                active: store.data.activePotions,
                streak: streak
            )
            lastGain = res.points
            lastMultiplier = res.multiplier
            lastShielded = false
            myScore += res.points
            store.add(res.points)
            store.consumeRoundPotions()
            phase = .correct
            after(0.9) { startBotTurn() }
        } else {
            streak = 0
            let res = PotionEngine.calculatePenalty(base: level.penalty, active: store.data.activePotions)
            lastShielded = res.shielded
            myScore = max(0, myScore - res.penalty)
            store.add(-res.penalty)
            store.consumeRoundPotions()
            trainer.retryLater(fact)
            recallMissed = false
            phase = .study
        }
    }

    private func startBotTurn() {
        // Bot dostaje własny przykład, żeby nie dało się podejrzeć odpowiedzi na powtórkę.
        let botError = PotionEngine.botErrorChance(base: level.botErrorChance, active: store.data.activePotions)
        fact = level.facts.filter { $0.key != fact.key }.randomElement() ?? fact
        input = ""
        phase = .botThinking

        after(0.9) {
            let answer = Bot.answer(fact, errorChance: botError)
            if answer == fact.answer {
                botScore += level.reward
            } else {
                botScore = max(0, botScore - level.penalty)
            }
            phase = .botResult(answer)
            after(1.4) { nextRound() }
        }
    }

    private func nextRound() {
        if round == GameView.rounds {
            if myScore > botScore {
                let doubled = store.consumeWinPotion()
                cloverUsed = doubled
                finalWinBonus = doubled ? level.winBonus * 2 : level.winBonus
                store.add(finalWinBonus)
            } else {
                cloverUsed = false
                finalWinBonus = 0
            }
            phase = .finished
            return
        }
        round += 1
        fact = trainer.next(level: level, mastery: store.data.mastery)
        input = ""
        phase = .answering
    }

    private func restart() {
        round = 1
        myScore = 0
        botScore = 0
        streak = 0
        lastGain = 0
        lastMultiplier = 1
        lastShielded = false
        finalWinBonus = 0
        cloverUsed = false
        input = ""
        fact = trainer.next(level: level, mastery: store.data.mastery)
        phase = .answering
    }

    private func after(_ seconds: Double, _ action: @escaping () -> Void) {
        pending = Task { @MainActor in
            try? await Task.sleep(for: .seconds(seconds))
            if !Task.isCancelled { action() }
        }
    }
}
