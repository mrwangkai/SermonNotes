import Foundation
import SwiftUI

// MARK: - Scripture Validator
struct ScriptureValidator {
    static let bibleBooks = [
        // Old Testament
        "Genesis", "Exodus", "Leviticus", "Numbers", "Deuteronomy",
        "Joshua", "Judges", "Ruth", "1 Samuel", "2 Samuel",
        "1 Kings", "2 Kings", "1 Chronicles", "2 Chronicles",
        "Ezra", "Nehemiah", "Esther", "Job", "Psalm", "Psalms",
        "Proverbs", "Ecclesiastes", "Song of Solomon", "Song of Songs",
        "Isaiah", "Jeremiah", "Lamentations", "Ezekiel", "Daniel",
        "Hosea", "Joel", "Amos", "Obadiah", "Jonah", "Micah",
        "Nahum", "Habakkuk", "Zephaniah", "Haggai", "Zechariah", "Malachi",
        // New Testament
        "Matthew", "Mark", "Luke", "John", "Acts",
        "Romans", "1 Corinthians", "2 Corinthians", "Galatians",
        "Ephesians", "Philippians", "Colossians",
        "1 Thessalonians", "2 Thessalonians",
        "1 Timothy", "2 Timothy", "Titus", "Philemon",
        "Hebrews", "James", "1 Peter", "2 Peter",
        "1 John", "2 John", "3 John", "Jude", "Revelation"
    ]

    static func isValidFormat(_ scripture: String) -> Bool {
        // Check if scripture matches common patterns like "John 3:16" or "Genesis 1:1-5"
        let pattern = "^[1-3]?\\s*[A-Za-z]+\\s+\\d+(:\\d+)?(-\\d+(:\\d+)?)?$"
        return scripture.range(of: pattern, options: .regularExpression) != nil
    }

    static func getSuggestions(for input: String) -> [String] {
        guard !input.isEmpty else { return [] }

        let lowercasedInput = input.lowercased()
        return bibleBooks.filter { book in
            book.lowercased().hasPrefix(lowercasedInput)
        }.prefix(5).map { $0 }
    }

    static func validateBook(in scripture: String) -> Bool {
        // Extract book name from scripture reference
        let components = scripture.components(separatedBy: CharacterSet.decimalDigits)
        guard let bookPart = components.first?.trimmingCharacters(in: .whitespaces) else {
            return false
        }

        return bibleBooks.contains { book in
            book.lowercased() == bookPart.lowercased()
        }
    }
}

// MARK: - Inspiring Scripture
struct InspiringScripture {
    let reference: String
    let text: String

    static let verses = [
        InspiringScripture(reference: "Philippians 4:13", text: "I can do all things through Christ who strengthens me."),
        InspiringScripture(reference: "Jeremiah 29:11", text: "For I know the plans I have for you, declares the Lord, plans to prosper you and not to harm you, plans to give you hope and a future."),
        InspiringScripture(reference: "Proverbs 3:5-6", text: "Trust in the Lord with all your heart and lean not on your own understanding; in all your ways submit to him, and he will make your paths straight."),
        InspiringScripture(reference: "Romans 8:28", text: "And we know that in all things God works for the good of those who love him, who have been called according to his purpose."),
        InspiringScripture(reference: "Isaiah 41:10", text: "So do not fear, for I am with you; do not be dismayed, for I am your God. I will strengthen you and help you; I will uphold you with my righteous right hand."),
        InspiringScripture(reference: "Psalm 46:1", text: "God is our refuge and strength, an ever-present help in trouble."),
        InspiringScripture(reference: "Matthew 11:28", text: "Come to me, all you who are weary and burdened, and I will give you rest."),
        InspiringScripture(reference: "John 3:16", text: "For God so loved the world that he gave his one and only Son, that whoever believes in him shall not perish but have eternal life."),
        InspiringScripture(reference: "Joshua 1:9", text: "Have I not commanded you? Be strong and courageous. Do not be afraid; do not be discouraged, for the Lord your God will be with you wherever you go."),
        InspiringScripture(reference: "Psalm 23:1", text: "The Lord is my shepherd, I lack nothing."),
        InspiringScripture(reference: "2 Corinthians 12:9", text: "But he said to me, 'My grace is sufficient for you, for my power is made perfect in weakness.'"),
        InspiringScripture(reference: "Romans 8:38-39", text: "For I am convinced that neither death nor life, neither angels nor demons, neither the present nor the future, nor any powers, neither height nor depth, nor anything else in all creation, will be able to separate us from the love of God that is in Christ Jesus our Lord."),
        InspiringScripture(reference: "Psalm 119:105", text: "Your word is a lamp for my feet, a light on my path."),
        InspiringScripture(reference: "Galatians 5:22-23", text: "But the fruit of the Spirit is love, joy, peace, forbearance, kindness, goodness, faithfulness, gentleness and self-control."),
        InspiringScripture(reference: "1 Corinthians 13:4-7", text: "Love is patient, love is kind. It does not envy, it does not boast, it is not proud. It does not dishonor others, it is not self-seeking, it is not easily angered, it keeps no record of wrongs."),
        InspiringScripture(reference: "Matthew 5:16", text: "In the same way, let your light shine before others, that they may see your good deeds and glorify your Father in heaven."),
        InspiringScripture(reference: "Hebrews 11:1", text: "Now faith is confidence in what we hope for and assurance about what we do not see."),
        InspiringScripture(reference: "Psalm 37:4", text: "Take delight in the Lord, and he will give you the desires of your heart."),
        InspiringScripture(reference: "James 1:2-3", text: "Consider it pure joy, my brothers and sisters, whenever you face trials of many kinds, because you know that the testing of your faith produces perseverance."),
        InspiringScripture(reference: "Colossians 3:23", text: "Whatever you do, work at it with all your heart, as working for the Lord, not for human beings.")
    ]

    static func random() -> InspiringScripture {
        verses.randomElement() ?? verses[0]
    }
}

// MARK: - Comment Model
struct SermonComment: Identifiable, Codable {
    let id: UUID
    var text: String
    var date: Date

    init(id: UUID = UUID(), text: String, date: Date = Date()) {
        self.id = id
        self.text = text
        self.date = date
    }
}

// MARK: - Sermon Model
struct Sermon: Identifiable, Codable {
    let id: UUID
    var title: String
    var scripture: String
    var location: String
    var speaker: String
    var outline: String
    var notes: String
    var date: Date
    var serviceDate: Date
    var reaction: String // Emoji reaction
    var sermonLink: String // Link to sermon recording/video
    var comments: [SermonComment] // Personal comments

    init(
        id: UUID = UUID(),
        title: String,
        scripture: String,
        location: String = "",
        speaker: String = "",
        outline: String = "",
        notes: String = "",
        date: Date = Date(),
        serviceDate: Date = Date(),
        reaction: String = "",
        sermonLink: String = "",
        comments: [SermonComment] = []
    ) {
        self.id = id
        self.title = title
        self.scripture = scripture
        self.location = location
        self.speaker = speaker
        self.outline = outline
        self.notes = notes
        self.date = date
        self.serviceDate = serviceDate
        self.reaction = reaction
        self.sermonLink = sermonLink
        self.comments = comments
    }

    /// Generate an Unsplash URL based on sermon content
    var thumbnailURL: URL? {
        // Extract book name from scripture for more specific imagery
        let bookName = scripture.components(separatedBy: CharacterSet.decimalDigits)
            .first?.trimmingCharacters(in: .whitespaces) ?? ""

        // Create search query from title keywords and book name
        let keywords = [bookName, "faith", "church", "prayer"]
            .filter { !$0.isEmpty }
            .joined(separator: ",")

        // Use Unsplash's random photo API with relevant keywords
        let encodedKeywords = keywords.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "faith"

        // Generate a consistent seed based on sermon ID for stable images
        let seed = abs(id.hashValue)

        return URL(string: "https://source.unsplash.com/120x120/?\(encodedKeywords)&seed=\(seed)")
    }
}

// MARK: - Sermon Store
@Observable
class SermonStore {
    var sermons: [Sermon] = []

    init() {
        // Load sample data for demonstration
        loadSampleData()
    }

    func addSermon(_ sermon: Sermon) {
        sermons.insert(sermon, at: 0)
    }

    func deleteSermons(at offsets: IndexSet) {
        sermons.remove(atOffsets: offsets)
    }

    // MARK: - Organization Helpers

    /// Get all unique scriptures with their sermon counts
    var scriptureGroups: [(scripture: String, count: Int)] {
        let grouped = Dictionary(grouping: sermons) { $0.scripture }
        return grouped.map { (scripture: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
    }

    /// Get sermons for a specific scripture
    func sermonsForScripture(_ scripture: String) -> [Sermon] {
        sermons.filter { $0.scripture == scripture }
            .sorted { $0.date > $1.date }
    }

    /// Get all unique locations with their sermon counts
    var locationGroups: [(location: String, count: Int)] {
        let grouped = Dictionary(grouping: sermons.filter { !$0.location.isEmpty }) { $0.location }
        return grouped.map { (location: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
    }

    /// Get sermons for a specific location
    func sermonsForLocation(_ location: String) -> [Sermon] {
        sermons.filter { $0.location == location }
            .sorted { $0.date > $1.date }
    }

    /// Get all unique speakers with their sermon counts
    var speakerGroups: [(speaker: String, location: String?, count: Int)] {
        let grouped = Dictionary(grouping: sermons.filter { !$0.speaker.isEmpty }) { $0.speaker }
        return grouped.map { speaker, sermonsForSpeaker in
            // Get the most common location for this speaker
            let locationCounts = Dictionary(grouping: sermonsForSpeaker.filter { !$0.location.isEmpty }) { $0.location }
            let mostCommonLocation = locationCounts.max { $0.value.count < $1.value.count }?.key

            return (speaker: speaker, location: mostCommonLocation, count: sermonsForSpeaker.count)
        }
        .sorted { $0.count > $1.count }
    }

    /// Get sermons for a specific speaker
    func sermonsForSpeaker(_ speaker: String) -> [Sermon] {
        sermons.filter { $0.speaker == speaker }
            .sorted { $0.date > $1.date }
    }

    /// Get all unique Bible books with their sermon counts
    var bookGroups: [(book: String, count: Int)] {
        let grouped = Dictionary(grouping: sermons) { sermon -> String in
            // Extract book name from scripture reference (e.g., "John 3:16" -> "John")
            let components = sermon.scripture.components(separatedBy: CharacterSet.decimalDigits)
            return components.first?.trimmingCharacters(in: .whitespaces) ?? sermon.scripture
        }
        return grouped.map { (book: $0.key, count: $0.value.count) }
            .sorted { $0.book < $1.book }
    }

    /// Get sermons for a specific Bible book, sorted chronologically
    func sermonsForBook(_ book: String) -> [Sermon] {
        sermons.filter { sermon in
            let components = sermon.scripture.components(separatedBy: CharacterSet.decimalDigits)
            let sermonBook = components.first?.trimmingCharacters(in: .whitespaces) ?? sermon.scripture
            return sermonBook == book
        }
        .sorted { $0.serviceDate > $1.serviceDate }
    }

    // MARK: - Autocomplete Data Sources

    /// Get list of previously used locations for autocomplete
    var knownLocations: [String] {
        Array(Set(sermons.map { $0.location }.filter { !$0.isEmpty }))
            .sorted()
    }

    /// Get list of previously used speakers for autocomplete
    var knownSpeakers: [String] {
        Array(Set(sermons.map { $0.speaker }.filter { !$0.isEmpty }))
            .sorted()
    }

    /// Get recently used locations (last 5)
    var recentLocations: [String] {
        var seen = Set<String>()
        var recent: [String] = []

        for sermon in sermons {
            if !sermon.location.isEmpty && !seen.contains(sermon.location) {
                seen.insert(sermon.location)
                recent.append(sermon.location)
                if recent.count >= 5 { break }
            }
        }
        return recent
    }

    /// Get recently used speakers (last 5)
    var recentSpeakers: [String] {
        var seen = Set<String>()
        var recent: [String] = []

        for sermon in sermons {
            if !sermon.speaker.isEmpty && !seen.contains(sermon.speaker) {
                seen.insert(sermon.speaker)
                recent.append(sermon.speaker)
                if recent.count >= 5 { break }
            }
        }
        return recent
    }

    // MARK: - Search

    /// Search sermons by query across title, scripture, outline, notes, and reaction
    func searchSermons(query: String) -> [Sermon] {
        guard !query.isEmpty else { return [] }

        let lowercasedQuery = query.lowercased()
        return sermons.filter { sermon in
            sermon.title.lowercased().contains(lowercasedQuery) ||
            sermon.scripture.lowercased().contains(lowercasedQuery) ||
            sermon.outline.lowercased().contains(lowercasedQuery) ||
            sermon.notes.lowercased().contains(lowercasedQuery) ||
            sermon.reaction.lowercased().contains(lowercasedQuery) ||
            sermon.location.lowercased().contains(lowercasedQuery) ||
            sermon.speaker.lowercased().contains(lowercasedQuery)
        }
        .sorted { $0.serviceDate > $1.serviceDate }
    }

    private func loadSampleData() {
        sermons = [
            Sermon(
                title: "Walking in Faith",
                scripture: "Hebrews 11:1-6",
                location: "First Church",
                speaker: "Pastor John",
                outline: "1. Faith defined\n2. Examples of faith\n3. Living by faith",
                notes: "Faith is being sure of what we hope for and certain of what we do not see.",
                date: Date().addingTimeInterval(-86400 * 7),
                serviceDate: Date().addingTimeInterval(-86400 * 7),
                reaction: "🙏"
            ),
            Sermon(
                title: "Love One Another",
                scripture: "1 John 4:7-21",
                location: "Community Chapel",
                speaker: "Pastor Sarah",
                outline: "1. God is love\n2. Love from God\n3. Love in action",
                notes: "We love because He first loved us. Love must be demonstrated through action.",
                date: Date().addingTimeInterval(-86400 * 14),
                serviceDate: Date().addingTimeInterval(-86400 * 14),
                reaction: "❤️"
            ),
            Sermon(
                title: "The Power of Prayer",
                scripture: "James 5:16",
                location: "First Church",
                speaker: "Pastor John",
                outline: "1. Effective prayer\n2. Righteous living\n3. Confession and healing",
                notes: "The prayer of a righteous person is powerful and effective.",
                date: Date().addingTimeInterval(-86400 * 21),
                serviceDate: Date().addingTimeInterval(-86400 * 21),
                reaction: "✨"
            ),
            Sermon(
                title: "Grace and Mercy",
                scripture: "Ephesians 2:8-9",
                location: "Grace Community",
                speaker: "Pastor Michael",
                outline: "1. Saved by grace\n2. Not by works\n3. Gift of God",
                notes: "For it is by grace you have been saved, through faith - not by works.",
                date: Date().addingTimeInterval(-86400 * 28),
                serviceDate: Date().addingTimeInterval(-86400 * 28),
                reaction: "🙌"
            )
        ]
    }
}
