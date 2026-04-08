import Foundation
import Combine

class MoodViewModel: ObservableObject {
    @Published var selectedMood: MoodOption?
    @Published var moodScore: Int = 5
    @Published var selectedTags: [String] = []
    @Published var customTagInput: String = ""
    @Published var note: String = ""

    @Published var energyLevel: Int = 5
    @Published var stressLevel: Int = 5
    @Published var sleepQuality: Int = 5

    @Published var moodEntries: [MoodEntry] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var validationMessage: String?

    @Published var expandedEntryId: String?
    @Published var saveAlertTitle: String?
    @Published var saveAlertMessage: String?

    private let maxTags = 20
    private let presetSet: Set<String> = Set(MoodPresetTags.all)

    var totalCheckIns: Int { moodEntries.count }

    var streakDays: Int {
        let cal = Calendar.current
        let days = Set(moodEntries.map { cal.startOfDay(for: $0.date) })
        var count = 0
        var d = cal.startOfDay(for: Date())
        if !days.contains(d) {
            d = cal.date(byAdding: .day, value: -1, to: d) ?? d
        }
        while days.contains(d) {
            count += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: d) else { break }
            d = prev
        }
        return count
    }

    /// Primary streak line (web shows this before other chips).
    var streakBannerText: String? {
        streakDays > 0 ? "\(streakDays)-day streak" : nil
    }

    /// Achievement chips excluding streak (streak is in `streakBannerText`).
    var secondaryBadges: [(icon: String, label: String)] {
        var list: [(String, String)] = []
        if totalCheckIns >= 1 { list.append(("✨", "First step")) }
        if streakDays >= 3 { list.append(("🔥", "\(streakDays)-day streak")) }
        if streakDays >= 7 { list.append(("🌿", "Week of care")) }
        if totalCheckIns >= 30 { list.append(("⭐", "30 check-ins")) }
        return list.filter { !$0.1.contains("streak") }
    }

    var lastSevenDayCells: [(key: String, label: String, entry: MoodEntry?)] {
        let cal = Calendar.current
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.dateFormat = "yyyy-MM-dd"
        let dayFmt = DateFormatter()
        dayFmt.locale = Locale(identifier: "en_US_POSIX")
        dayFmt.dateFormat = "EEE"

        var byDay: [String: MoodEntry] = [:]
        for e in moodEntries {
            let k = fmt.string(from: cal.startOfDay(for: e.date))
            if let existing = byDay[k] {
                if e.date > existing.date { byDay[k] = e }
            } else {
                byDay[k] = e
            }
        }

        var out: [(String, String, MoodEntry?)] = []
        for i in (0..<7).reversed() {
            let d = cal.date(byAdding: .day, value: -i, to: cal.startOfDay(for: Date())) ?? Date()
            let key = fmt.string(from: d)
            out.append((key, dayFmt.string(from: d), byDay[key]))
        }
        return out
    }

    var logsInLastSevenDays: Int {
        guard let start = Calendar.current.date(byAdding: .day, value: -6, to: Calendar.current.startOfDay(for: Date())) else {
            return 0
        }
        let end = Date()
        return moodEntries.filter { $0.date >= start && $0.date <= end }.count
    }

    init() {
        fetchMoodEntries()
    }

    func selectMood(_ option: MoodOption) {
        selectedMood = option
        moodScore = option.defaultScore
        validationMessage = nil
    }

    func toggleTag(_ tag: String) {
        if selectedTags.contains(tag) {
            selectedTags.removeAll { $0 == tag }
        } else if selectedTags.count < maxTags {
            selectedTags.append(tag)
        }
    }

    func addCustomTag() {
        let s = String(customTagInput.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        guard !s.isEmpty else { return }
        if !selectedTags.contains(s), selectedTags.count < maxTags {
            selectedTags.append(s)
        }
        customTagInput = ""
    }

    func customTagsSelected() -> [String] {
        selectedTags.filter { !presetSet.contains($0) }
    }

    func saveMoodEntry() {
        errorMessage = nil
        validationMessage = nil
        guard let mood = selectedMood else {
            validationMessage = "Choose how you’re feeling today."
            return
        }

        isLoading = true
        let keyRaw = mood.rawValue
        let tags = selectedTags
        let score = moodScore
        let noteText = note
        let e = energyLevel
        let st = stressLevel
        let sl = sleepQuality

        APIService.shared.createMoodEntry(
            moodScore: score,
            moodKey: keyRaw,
            emotionTags: tags,
            note: noteText,
            energyLevel: e,
            stressLevel: st,
            sleepQuality: sl
        ) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let created):
                    self?.moodEntries.insert(created, at: 0)
                    self?.resetForm()
                    let coping = MoodCopingSuggestions.random(for: mood)
                    let sentiment = MoodNoteHints.hint(for: noteText)
                    self?.saveAlertTitle = "Saved your mood"
                    var parts: [String] = []
                    if let sentiment { parts.append(sentiment) }
                    parts.append("Try this: \(coping)")
                    self?.saveAlertMessage = parts.joined(separator: "\n\n")
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }

    private func resetForm() {
        selectedMood = nil
        moodScore = 5
        selectedTags = []
        customTagInput = ""
        note = ""
        energyLevel = 5
        stressLevel = 5
        sleepQuality = 5
    }

    func fetchMoodEntries() {
        isLoading = true
        errorMessage = nil

        APIService.shared.fetchMoodEntries { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let entries):
                    self?.moodEntries = entries
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                    self?.moodEntries = []
                }
            }
        }
    }

    func toggleExpand(entryId: String) {
        expandedEntryId = expandedEntryId == entryId ? nil : entryId
    }
}
