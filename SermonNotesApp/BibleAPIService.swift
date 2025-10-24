import Foundation

// MARK: - Bible API Service
class BibleAPIService {
    static let shared = BibleAPIService()

    // IMPORTANT: Replace with your actual API key from https://scripture.api.bible
    private let apiKey = "YOUR_API_KEY_HERE"
    private let baseURL = "https://api.scripture.api.bible/v1"

    // Default to KJV (King James Version)
    private let defaultBibleId = "de4e12af7f28f599-02" // KJV

    struct ScriptureResponse: Codable {
        let data: ScriptureData
    }

    struct ScriptureData: Codable {
        let id: String
        let reference: String
        let content: String
        let verseCount: Int?
    }

    struct BibleError: Error {
        let message: String
    }

    // Parse scripture reference like "John 3:16" or "Philippians 4:13"
    func parseScriptureReference(_ reference: String) -> String? {
        // Remove extra spaces and normalize
        let cleaned = reference.trimmingCharacters(in: .whitespaces)

        // Basic parsing - convert "John 3:16" to "JHN.3.16"
        // This is a simplified version - production would need more robust parsing
        let components = cleaned.components(separatedBy: " ")
        guard components.count >= 2 else { return nil }

        let book = components[0]
        let chapterVerse = components[1...].joined(separator: "")

        // Map book names to API codes (simplified - would need full mapping)
        let bookCode = getBookCode(book)
        guard let code = bookCode else { return nil }

        // Replace ":" with "."
        let formattedVerse = chapterVerse.replacingOccurrences(of: ":", with: ".")

        return "\(code).\(formattedVerse)"
    }

    private func getBookCode(_ bookName: String) -> String? {
        let mapping: [String: String] = [
            "Genesis": "GEN",
            "Exodus": "EXO",
            "Matthew": "MAT",
            "Mark": "MRK",
            "Luke": "LUK",
            "John": "JHN",
            "Acts": "ACT",
            "Romans": "ROM",
            "1 Corinthians": "1CO",
            "2 Corinthians": "2CO",
            "Galatians": "GAL",
            "Ephesians": "EPH",
            "Philippians": "PHP",
            "Colossians": "COL",
            "1 Thessalonians": "1TH",
            "2 Thessalonians": "2TH",
            "Hebrews": "HEB",
            "James": "JAS",
            "1 Peter": "1PE",
            "2 Peter": "2PE",
            "1 John": "1JN",
            "2 John": "2JN",
            "3 John": "3JN",
            "Revelation": "REV"
        ]

        return mapping[bookName]
    }

    func fetchScripture(_ reference: String) async throws -> ScriptureData {
        guard let verseId = parseScriptureReference(reference) else {
            throw BibleError(message: "Could not parse scripture reference: \(reference)")
        }

        let urlString = "\(baseURL)/bibles/\(defaultBibleId)/verses/\(verseId)"

        guard let url = URL(string: urlString) else {
            throw BibleError(message: "Invalid URL")
        }

        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "api-key")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw BibleError(message: "Invalid response")
        }

        guard httpResponse.statusCode == 200 else {
            throw BibleError(message: "Scripture not found: \(reference)")
        }

        let decoder = JSONDecoder()
        let scriptureResponse = try decoder.decode(ScriptureResponse.self, from: data)

        return scriptureResponse.data
    }
}
