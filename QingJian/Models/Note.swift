import Foundation

// MARK: - Models

struct TodoItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var text: String
    var isDone: Bool = false
}

struct NoteBlock: Identifiable, Codable, Equatable {
    enum Kind: String, Codable {
        case paragraph
        case quote
        case todos
    }

    var id: UUID = UUID()
    var kind: Kind
    var text: String = ""
    var items: [TodoItem] = []
}

struct Note: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var category: String
    var isPinned: Bool = false
    var createdAt: Date
    var blocks: [NoteBlock] = []

    var dateText: String { NoteDate.short(createdAt) }
    var timeText: String { NoteDate.time(createdAt) }

    /// Plain-text preview shown on the list card (first paragraph / quote / todo).
    var excerpt: String {
        for block in blocks {
            switch block.kind {
            case .paragraph, .quote:
                let plain = block.text.replacingOccurrences(of: "*", with: "")
                if !plain.isEmpty { return plain }
            case .todos:
                if let first = block.items.first { return first.text }
            }
        }
        return ""
    }

    /// Everything that participates in search.
    var searchableText: String {
        var parts: [String] = [title, category, dateText, timeText]
        for block in blocks {
            if !block.text.isEmpty { parts.append(block.text) }
            parts.append(contentsOf: block.items.map(\.text))
        }
        return parts.joined(separator: " ")
    }
}

// MARK: - Dates

enum NoteDate {
    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日"
        return f
    }()

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "HH:mm"
        return f
    }()

    private static let todayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日 · EEE"
        return f
    }()

    static func short(_ date: Date) -> String { dayFormatter.string(from: date) }
    static func time(_ date: Date) -> String { timeFormatter.string(from: date) }
    static func todayLine(_ date: Date = Date()) -> String { todayFormatter.string(from: date) }

    static func greeting(_ date: Date = Date()) -> String {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 5..<11: return "早上好，小林"
        case 11..<13: return "上午好，小林"
        case 13..<18: return "下午好，小林"
        default: return "晚上好，小林"
        }
    }

    /// Builds a date in the current year, used for the seeded sample notes.
    static func make(month: Int, day: Int, hour: Int, minute: Int) -> Date {
        let year = Calendar.current.component(.year, from: Date())
        var comps = DateComponents()
        comps.year = year
        comps.month = month
        comps.day = day
        comps.hour = hour
        comps.minute = minute
        return Calendar.current.date(from: comps) ?? Date()
    }
}
