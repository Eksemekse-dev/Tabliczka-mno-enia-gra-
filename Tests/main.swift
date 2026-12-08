import Foundation

func check(_ ok: Bool, _ what: String) {
    if !ok { print("BŁĄD: \(what)"); exit(1) }
}

for level in Level.allCases {
    var trainer = Trainer()
    var last = ""
    for _ in 0..<2000 {
        let f = trainer.next(level: level, mastery: [:])
        check(level.facts.contains(f), "przykład spoza poziomu")
        check(f.key != last, "ten sam przykład dwa razy z rzędu")
        last = f.key
    }

    for f in level.facts {
        check(Bot.answer(f, errorChance: 0) == f.answer, "bot bez błędów")
        let wrong = Bot.answer(f, errorChance: 1)
        check(wrong != f.answer && wrong > 0, "zły wynik bota")
    }
}

var trainer = Trainer()
let first = trainer.next(level: .hard, mastery: [:])
trainer.retryLater(first)
let second = trainer.next(level: .hard, mastery: [:])
let third = trainer.next(level: .hard, mastery: [:])
check(second.key != first.key && third == first, "pomylony przykład ma wrócić po chwili")

for a in 1...10 {
    for b in 1...10 {
        check(Hint.text(for: Fact(a: a, b: b)).contains("\(a * b)"), "podpowiedź \(a)x\(b) bez wyniku")
    }
}

// Testy potek, cen i blokady po zobaczeniu odpowiedzi
check(PotionKind.x2.price == 200, "potka 2x ma kosztowac 200 pkt")
check(PotionKind.x3.chestOnly && PotionKind.fury.chestOnly && PotionKind.dragon.chestOnly && PotionKind.clover.chestOnly,
      "rzadkie potki maja byc dostepne tylko ze skrzynek")
check(PotionEngine.canActivate(isAnswerRevealed: false, inRecallPhase: false), "mozna wlaczyc potke przed odpowiedzia")
check(!PotionEngine.canActivate(isAnswerRevealed: true, inRecallPhase: false), "nie wolno wlaczyc potki po pokazaniu odpowiedzi")
check(!PotionEngine.canActivate(isAnswerRevealed: false, inRecallPhase: true), "nie wolno wlaczyc potki w powtorce z pamieci")

let reward2x = PotionEngine.calculateReward(base: 22, active: [PotionKind.x2.rawValue: 3], streak: 1)
check(reward2x.points == 44 && reward2x.multiplier == 2, "potka 2x ma podwajac punkty")

let reward5x = PotionEngine.calculateReward(base: 22, active: [PotionKind.dragon.rawValue: 2], streak: 1)
check(reward5x.points == 110 && reward5x.multiplier == 5, "smocza krew 5x ma dawac 5x punktow")

let shielded = PotionEngine.calculatePenalty(base: 7, active: [PotionKind.shield.rawValue: 1])
check(shielded.penalty == 0 && shielded.shielded, "tarcza ma chronic przed utrata punktow")

check(ChestTier.allCases.count >= 4, "maja byc przynajmniej 4 rodzaje skrzynek")

print("Testy logiki OK")
