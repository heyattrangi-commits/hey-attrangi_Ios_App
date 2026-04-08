import Foundation

struct ChatMessage: Codable, Identifiable, Equatable {
    let id: String
    let text: String
    let isUser: Bool
    let timestamp: Date
}
