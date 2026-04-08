import Foundation

struct MoodEntry: Codable, Identifiable {
    let id: String
    let moodScore: Int
    let moodKey: String?
    let emotionTags: [String]
    let note: String
    let date: Date
    let energyLevel: Int?
    let stressLevel: Int?
    let sleepQuality: Int?

    var displayEmoji: String {
        if let key = moodKey {
            return MoodOption.emoji(forRawKey: key)
        }
        return MoodOption.approximateKey(moodScore: moodScore).emoji
    }
}
