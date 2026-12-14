import Foundation
import Compression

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
        var all = loadJSON("Questions")
        let compressedBanks = [
            "Questions-chemia",
            "Questions-geografia",
            "Questions-historia",
            "Questions-j-angielski"
        ]
        for name in compressedBanks {
            all.append(contentsOf: loadCompressed(name))
        }

        var seen = Set<String>()
        return all.filter { seen.insert($0.id).inserted }
    }()

    private static func loadJSON(_ name: String) -> [ExamQuestion] {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let questions = try? JSONDecoder().decode([ExamQuestion].self, from: data) else {
            return []
        }
        return questions
    }

    private static func loadCompressed(_ name: String) -> [ExamQuestion] {
        guard let url = Bundle.main.url(forResource: name, withExtension: "zlib.b64"),
              let text = try? String(contentsOf: url, encoding: .utf8),
              let compressed = Data(base64Encoded: text.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            return []
        }

        let capacity = 1_000_000
        var output = Data(count: capacity)
        let decodedSize = output.withUnsafeMutableBytes { destination in
            compressed.withUnsafeBytes { source in
                compression_decode_buffer(
                    destination.bindMemory(to: UInt8.self).baseAddress!,
                    capacity,
                    source.bindMemory(to: UInt8.self).baseAddress!,
                    compressed.count,
                    nil,
                    COMPRESSION_ZLIB
                )
            }
        }
        guard decodedSize > 0 else { return [] }
        output.count = decodedSize
        return (try? JSONDecoder().decode([ExamQuestion].self, from: output)) ?? []
    }
}
