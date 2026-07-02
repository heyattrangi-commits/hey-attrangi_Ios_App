import Foundation
import Combine

class HomeViewModel: ObservableObject {
    @Published var greeting: String = ""
    @Published var upcomingSession: Session?
    @Published var recentMoodEntries: [MoodEntry] = []
    @Published var errorMessage: String?
    
    init() {
        generateGreeting(for: "there")
    }
    
    func generateGreeting(for name: String = "Charan") {
        let hour = Calendar.current.component(.hour, from: Date())
        
        var timeOfDay = ""
        switch hour {
        case 6..<12:
            timeOfDay = "Morning"
        case 12..<18:
            timeOfDay = "Afternoon"
        case 18..<22:
            timeOfDay = "Evening"
        default:
            timeOfDay = "Night"
        }
        
        greeting = "Good \(timeOfDay), \(name)"
    }
    
    func fetchUpcomingSession() {
        APIService.shared.fetchSessions { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let sessions):
                    let now = Date()
                    self?.upcomingSession = sessions
                        .filter { $0.status.lowercased() == "upcoming" || $0.date >= now }
                        .sorted(by: { $0.date < $1.date })
                        .first
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                    self?.upcomingSession = nil
                }
            }
        }
    }
    
    func fetchRecentMood() {
        APIService.shared.fetchMoodEntries { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let entries):
                    if entries.isEmpty {
                        // Create nice mock data if empty
                        self?.recentMoodEntries = self?.generateMockMoodData() ?? []
                    } else {
                        // Keep latest 7 points and sort by date ascending for chart.
                        let latest = Array(entries.prefix(7)).sorted(by: { $0.date < $1.date })
                        self?.recentMoodEntries = latest
                    }
                case .failure:
                    // Fallback to mock data on error as well for visual consistency
                    self?.recentMoodEntries = self?.generateMockMoodData() ?? []
                }
            }
        }
    }
    
    private func generateMockMoodData() -> [MoodEntry] {
        let calendar = Calendar.current
        let now = Date()
        let scores: [Int] = [6, 7, 5, 8, 7, 9, 8]
        
        return (0..<7).map { (i: Int) -> MoodEntry in
            let date = calendar.date(byAdding: .day, value: -i, to: now) ?? now
            let score = scores[i]
            return MoodEntry(
                id: UUID().uuidString,
                moodScore: score,
                moodKey: nil,
                emotionTags: [],
                note: "",
                date: date,
                energyLevel: nil,
                stressLevel: nil,
                sleepQuality: nil
            )
        }.sorted(by: { $0.date < $1.date })
    }
    
    func refresh(name: String) {
        generateGreeting(for: name)
        fetchUpcomingSession()
        fetchRecentMood()
    }
}
