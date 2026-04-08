import Foundation

/// Mirrors `lib/mood/constants.ts` in the web app.
enum MoodOption: String, CaseIterable, Identifiable, Codable {
    case veryBad = "VERY_BAD"
    case bad = "BAD"
    case neutral = "NEUTRAL"
    case good = "GOOD"
    case great = "GREAT"

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .veryBad: return "😞"
        case .bad: return "😕"
        case .neutral: return "😐"
        case .good: return "🙂"
        case .great: return "😄"
        }
    }

    var label: String {
        switch self {
        case .veryBad: return "Very bad"
        case .bad: return "Bad"
        case .neutral: return "Neutral"
        case .good: return "Good"
        case .great: return "Great"
        }
    }

    var defaultScore: Int {
        switch self {
        case .veryBad: return 2
        case .bad: return 4
        case .neutral: return 5
        case .good: return 7
        case .great: return 9
        }
    }

    static func emoji(forRawKey key: String?) -> String {
        guard let key, let opt = MoodOption(rawValue: key) else { return "😐" }
        return opt.emoji
    }

    /// Fallback when legacy entries have no `moodKey`.
    static func approximateKey(moodScore: Int) -> MoodOption {
        switch moodScore {
        case ...3: return .veryBad
        case 4: return .bad
        case 5...6: return .neutral
        case 7...8: return .good
        default: return .great
        }
    }
}

enum MoodPresetTags {
    static let all: [String] = [
        "Stress",
        "Anxiety",
        "Depression",
        "Overwhelm",
        "Sensory overload",
        "Masking",
        "Social fatigue",
        "Burnout",
        "Sleep",
        "Focus",
        "Loneliness",
        "Routine change"
    ]

    static func isPreset(_ tag: String) -> Bool {
        all.contains(tag)
    }
}

enum MoodCopingSuggestions {
    static func random(for option: MoodOption) -> String {
        let lines: [String]
        switch option {
        case .veryBad:
            lines = [
                "Try a slow breathing exercise: inhale 4 counts, hold 2, exhale 6.",
                "Reach out to someone you trust, even with a short message.",
                "Ground yourself: name 5 things you can see and 3 you can touch."
            ]
        case .bad:
            lines = [
                "Take a 10-minute walk or stretch away from your screen.",
                "Have water or a small snack—sometimes mood follows the body.",
                "Write one sentence about what you need right now."
            ]
        case .neutral:
            lines = [
                "A tiny win counts: pick one small task and finish it.",
                "Step outside for fresh air if you can.",
                "Listen to one song you associate with calmer moments."
            ]
        case .good:
            lines = [
                "Notice what helped today—you can revisit it tomorrow.",
                "Share a kind word with someone; it reinforces your own mood.",
                "Jot down one thing you’re glad about from today."
            ]
        case .great:
            lines = [
                "Savor this moment; you earned it.",
                "Consider what conditions made today easier—repeat when you can.",
                "Your consistency with check-ins is building self-awareness."
            ]
        }
        return lines.randomElement() ?? lines[0]
    }
}

enum MoodNoteHints {
    static func hint(for note: String) -> String? {
        let t = note.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.isEmpty { return nil }
        let lower = t.lowercased()
        if lower.contains("hopeless") || lower.contains("hurt myself") || lower.contains("kill myself")
            || lower.contains("end my life") || lower.contains("can't go on") || lower.contains("cannot go on")
        {
            return "If you might be in danger, contact local emergency services or a crisis helpline right away. You deserve support."
        }
        if lower.contains("overwhelm") || lower.contains("overwhelmed") || lower.contains("anxious") || lower.contains("panic") {
            return "When stress feels sharp, try slowing your breath or stepping away for five minutes."
        }
        if lower.contains("lonely") || lower.contains("alone") || lower.contains("isolated") {
            return "Feeling alone is heavy. One small connection—a message or voice note—can help."
        }
        return nil
    }
}
