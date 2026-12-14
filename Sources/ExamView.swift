import SwiftUI

struct ExamView: View {
    @Environment(Store.self) private var store

    @State private var subject = "all"
    @State private var question: ExamQuestion?
    @State private var selected = Set<Int>()
    @State private var revealed = false
    @State private var feedback: String?

    private var questions: [ExamQuestion] {
        ExamBank.questions.filter { subject == "all" || $0.subject == subject }
    }

    private var masteredCount: Int {
        questions.filter { (store.data.examMastery[$0.id] ?? 0) >= 4 }.count
    }

    private var learnedCount: Int {
        questions.filter { (store.data.examMastery[$0.id] ?? 0) > 0 }.count
    }

    private var dueCount: Int {
        questions.filter { (store.data.examDue[$0.id] ?? .distantPast) <= Date() }.count
    }

    private var canStart: Bool {
        dueCount > 0 || questions.contains { store.data.examDue[$0.id] == nil }
    }

    var body: some View {
        ZStack {
            GameBackground(id: store.data.background)
            ScrollView {
                VStack(spacing: 14) {
                    Picker("Przedmiot", selection: $subject) {
                        Text("Wszystkie").tag("all")
                        Text("Chemia").tag("chemia")
                        Text("Geografia").tag("geografia")
                        Text("Historia").tag("historia")
                        Text("Angielski").tag("j.angielski")
                    }
                    .pickerStyle(.menu)
                    .padding(12)
                    .glass(16)

                    progressCard

                    if let question {
                        questionCard(question)
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "graduationcap.fill")
                                .font(.system(size: 42))
                            Text("Trening egzaminacyjny")
                                .font(.title2.bold())
                            Text("Pytania wracają w odpowiednich odstępach. Błędne odpowiedzi pojawią się ponownie szybciej.")
                                .font(.subheadline)
                                .multilineTextAlignment(.center)
                                .opacity(0.8)
                            if let feedback {
                                Text(feedback).font(.subheadline.bold()).multilineTextAlignment(.center)
                            }
                            BigButton(title: canStart ? "Rozpocznij naukę" : "Wszystko na dziś", subtitle: canStart ? nil : "Wróć, gdy nadejdzie termin powtórki", symbol: "play.fill", tint: .blue) {
                                nextQuestion()
                            }
                            .disabled(!canStart)
                            .opacity(canStart ? 1 : 0.55)
                        }
                        .padding(22)
                        .frame(maxWidth: .infinity)
                        .glass(24)
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle("Nauka do egzaminu")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { PointsBadge(points: store.data.points) }
        .onChange(of: subject) { _, _ in
            question = nil
            selected = []
            revealed = false
            feedback = nil
        }
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Opanowane", systemImage: "checkmark.seal.fill")
                Spacer()
                Text("\(masteredCount)/\(questions.count)")
                    .font(.headline.monospacedDigit())
            }
            ProgressView(value: questions.isEmpty ? 0 : Double(masteredCount) / Double(questions.count))
                .tint(.green)
            HStack {
                stat("Poznane", learnedCount)
                Spacer()
                stat("Do nauki", max(0, questions.count - masteredCount))
                Spacer()
                stat("Do powtórki", dueCount)
            }
        }
        .padding(14)
        .glass(18)
    }

    private func stat(_ title: String, _ value: Int) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("\(value)").font(.title3.bold().monospacedDigit())
            Text(title).font(.caption).opacity(0.75)
        }
    }

    private func questionCard(_ q: ExamQuestion) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(subjectName(q.subject).uppercased())
                    .font(.caption.bold())
                    .opacity(0.75)
                Spacer()
                Text("Poziom \(store.data.examMastery[q.id] ?? 0)/5")
                    .font(.caption.bold())
            }

            Text(q.prompt)
                .font(.title3.bold())
                .frame(maxWidth: .infinity, alignment: .leading)

            if q.type == "choice" || q.type == "multi" {
                if q.type == "multi" {
                    Text("Wybierz wszystkie poprawne odpowiedzi.")
                        .font(.caption)
                        .opacity(0.7)
                }
                ForEach(q.choices.indices, id: \.self) { index in
                    let choice = q.choices[index]
                    Button {
                        guard !revealed else { return }
                        if q.type == "choice" {
                            selected = [index]
                        } else if selected.contains(index) {
                            selected.remove(index)
                        } else {
                            selected.insert(index)
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: revealed && q.correct.contains(index)
                                  ? "checkmark.circle.fill"
                                  : (selected.contains(index) ? "largecircle.fill.circle" : "circle"))
                                .foregroundStyle(revealed && q.correct.contains(index) ? .green : .white)
                            Text(choice)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            revealed && q.correct.contains(index) ? Color.green.opacity(0.22) :
                                (selected.contains(index) ? Color.blue.opacity(0.22) : Color.white.opacity(0.08)),
                            in: RoundedRectangle(cornerRadius: 13)
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(revealed)
                }

                if !revealed {
                    Button {
                        checkChoice(q)
                    } label: {
                        Text("Sprawdź odpowiedź")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(14)
                            .background(Color.blue.opacity(0.8), in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .disabled(selected.isEmpty)
                    .opacity(selected.isEmpty ? 0.5 : 1)
                }
            } else {
                if revealed {
                    Text(q.answer.replacingOccurrences(of: "|", with: " / "))
                        .font(.body)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(13)
                        .background(Color.green.opacity(0.18), in: RoundedRectangle(cornerRadius: 14))
                    Text("Oceń, czy potrafisz samodzielnie odtworzyć odpowiedź.")
                        .font(.caption)
                        .opacity(0.75)
                    HStack(spacing: 10) {
                        Button {
                            rateRecall(q, knew: false)
                        } label: {
                            Text("Powtórz")
                                .frame(maxWidth: .infinity)
                                .padding(13)
                                .background(Color.orange.opacity(0.25), in: RoundedRectangle(cornerRadius: 13))
                        }
                        Button {
                            rateRecall(q, knew: true)
                        } label: {
                            Text("Umiem  +10 pkt")
                                .bold()
                                .frame(maxWidth: .infinity)
                                .padding(13)
                                .background(Color.green.opacity(0.3), in: RoundedRectangle(cornerRadius: 13))
                        }
                    }
                    .buttonStyle(.plain)
                } else {
                    Button {
                        revealed = true
                    } label: {
                        Text("Pokaż odpowiedź")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(14)
                            .background(Color.blue.opacity(0.8), in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }

            if let feedback {
                Text(feedback)
                    .font(.subheadline.bold())
                    .foregroundStyle(feedback.hasPrefix("Dobrze") ? .green : .orange)
            }

            if revealed && (q.type == "choice" || q.type == "multi") {
                Text("Poprawna odpowiedź: " + q.correct.compactMap { q.choices.indices.contains($0) ? q.choices[$0] : nil }.joined(separator: " • "))
                    .font(.caption)
                    .opacity(0.8)
                Button {
                    nextQuestion()
                } label: {
                    Text("Następne pytanie")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .background(Color.white.opacity(0.15), in: RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glass(24)
    }

    private func checkChoice(_ q: ExamQuestion) {
        let isCorrect = selected == Set(q.correct)
        store.recordExamAnswer(q.id, correct: isCorrect)
        feedback = isCorrect ? "Dobrze! +10 punktów" : "Nie tym razem — poprawna odpowiedź jest zaznaczona."
        revealed = true
    }

    private func rateRecall(_ q: ExamQuestion, knew: Bool) {
        store.recordExamAnswer(q.id, correct: knew)
        feedback = knew ? "Dobrze! +10 punktów" : "Dodano do szybszej powtórki."
        nextQuestion()
    }

    private func nextQuestion() {
        let pool = questions
        guard !pool.isEmpty else {
            question = nil
            return
        }

        let now = Date()
        let due = pool.filter { (store.data.examDue[$0.id] ?? .distantPast) <= now }
        let unseen = pool.filter { store.data.examDue[$0.id] == nil }
        let candidates = due.isEmpty ? unseen : due
        guard !candidates.isEmpty else {
            question = nil
            feedback = "Nie ma już pytań zaplanowanych na teraz. Wróć po kolejnej powtórce."
            return
        }
        let lowestLevel = candidates.map { store.data.examMastery[$0.id] ?? 0 }.min() ?? 0
        let weakest = candidates.filter { (store.data.examMastery[$0.id] ?? 0) == lowestLevel }
        question = weakest.randomElement()
        selected = []
        revealed = false
        feedback = nil
    }

    private func subjectName(_ key: String) -> String {
        switch key {
        case "chemia": return "Chemia"
        case "geografia": return "Geografia"
        case "historia": return "Historia"
        case "j.angielski": return "Język angielski"
        default: return key
        }
    }
}
