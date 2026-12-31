import SwiftUI

/// Builds highlighted `AttributedString`s for search hits and for the `*强调*` syntax used in note bodies.
enum RichText {

    /// Highlights every case-insensitive occurrence of `query` inside `text`.
    static func searchHighlighted(
        _ text: String,
        query: String,
        base: Color,
        accent: Color,
        background: Color
    ) -> AttributedString {
        let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !keyword.isEmpty,
              let regex = try? NSRegularExpression(
                pattern: NSRegularExpression.escapedPattern(for: keyword),
                options: [.caseInsensitive]
              )
        else {
            var plain = AttributedString(text)
            plain.foregroundColor = base
            return plain
        }
        return apply(regex: regex, to: text, group: 0, base: base, accent: accent, background: background)
    }

    /// Converts `*强调*` markers into mint-highlighted runs.
    static func markdownHighlighted(
        _ text: String,
        base: Color,
        accent: Color,
        background: Color
    ) -> AttributedString {
        guard let regex = try? NSRegularExpression(pattern: "\\*([^*]+)\\*") else {
            var plain = AttributedString(text)
            plain.foregroundColor = base
            return plain
        }
        return apply(regex: regex, to: text, group: 1, base: base, accent: accent, background: background)
    }

    private static func apply(
        regex: NSRegularExpression,
        to text: String,
        group: Int,
        base: Color,
        accent: Color,
        background: Color
    ) -> AttributedString {
        let ns = text as NSString
        let fullRange = NSRange(location: 0, length: ns.length)
        var result = AttributedString()
        var cursor = 0

        for match in regex.matches(in: text, range: fullRange) {
            let wholeRange = match.range
            let hitRange = match.range(at: group)
            guard hitRange.location != NSNotFound, wholeRange.location != NSNotFound else { continue }

            // Skip everything before the full match (for `*强调*`, this drops the opening marker too).
            if wholeRange.location > cursor {
                let plainRange = NSRange(location: cursor, length: wholeRange.location - cursor)
                var segment = AttributedString(ns.substring(with: plainRange))
                segment.foregroundColor = base
                result += segment
            }

            var hit = AttributedString(ns.substring(with: hitRange))
            hit.foregroundColor = accent
            hit.backgroundColor = background
            result += hit

            // Continue right after the whole match so closing markers are skipped as well.
            cursor = wholeRange.location + wholeRange.length
        }

        if cursor < ns.length {
            var tail = AttributedString(ns.substring(from: cursor))
            tail.foregroundColor = base
            result += tail
        }
        return result
    }
}
