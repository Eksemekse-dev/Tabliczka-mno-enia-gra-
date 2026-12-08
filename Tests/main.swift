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
print("Testy logiki OK")
