import Foundation

struct ExamQuestion: Codable, Identifiable {
    let id: String
    let subject: String
    let prompt: String
    let type: String
    let choices: [String]
    let correct: [Int]
    let answer: String
}

enum ExamBank {
    static let questions: [ExamQuestion] = {
        guard let url = Bundle.main.url(forResource: "Questions", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let questions = try? JSONDecoder().decode([ExamQuestion].self, from: data) else {
            return []
        }
        return questions
    }()
}
