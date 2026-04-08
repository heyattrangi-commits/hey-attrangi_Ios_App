import Foundation
import Combine

struct PragyaChatMode: Identifiable, Equatable {
    let id: String
    let title: String
    let description: String

    static let all: [PragyaChatMode] = [
        PragyaChatMode(id: "listen", title: "Just Listen", description: "I'll hear you out and validate your feelings."),
        PragyaChatMode(id: "reflect", title: "Reflect", description: "I'll help you see patterns and clarify thoughts."),
        PragyaChatMode(id: "think", title: "Help Me Think", description: "We'll brainstorm or untangle a problem."),
        PragyaChatMode(id: "direct", title: "Answer Directly", description: "No fluff, just straight answers.")
    ]
}

class ChatViewModel: ObservableObject {
    @Published var hasStarted = false
    @Published var selectedModeId: String?
    @Published var messages: [ChatMessage] = []
    @Published var currentMessage: String = ""
    @Published var isLoading: Bool = false
    @Published var botExpression: String = "NEUTRAL"

    @Published var isSummarizing = false
    @Published var summarySheetPresented = false
    @Published var summaryReport: String?
    @Published var summaryError: String?
    @Published var summarizeHint: String?

    private let expressionKeywords: [String: [String]] = [
        "SAFETY": ["concerned", "helpline", "reach out", "trusted person", "please", "danger", "safe", "crisis", "emergency"],
        "COMFORTING": ["comfort", "here for you", "not alone", "support", "hug", "care", "by your side", "always here"],
        "EMPATHETIC": ["understand", "hear you", "feel", "must be", "sounds", "that's hard", "that must", "empathize"],
        "REFLECTIVE": ["wonder", "reflect", "think about", "perhaps", "maybe", "could it be", "it seems", "ponder"],
        "WARM": ["glad", "happy", "wonderful", "lovely", "beautiful", "warmth", "smile", "joy", "positive"],
        "STRESSED": ["overwhelm", "stress", "anxious", "anxiety", "pressure", "too much", "exhaust", "burden"],
        "TIRED": ["tired", "exhausted", "drained", "fatigue", "worn out", "sleep", "rest", "heavy"],
        "STEADY": ["okay", "alright", "stable", "steady", "manage", "cope", "going through"],
        "TALKING": ["tell me", "share", "want to talk", "what happened", "go on", "listening", "what's going on"],
        "NEUTRAL": ["noted", "sure", "okay", "right", "yes", "no"]
    ]

    var hasUserMessages: Bool {
        messages.contains { $0.isUser }
    }

    func startChat() {
        guard let modeId = selectedModeId,
              let mode = PragyaChatMode.all.first(where: { $0.id == modeId }) else { return }
        hasStarted = true
        let initial = "Hi! I'm setting my mode to: \(mode.title). How can I help you today?"
        messages = [
            ChatMessage(
                id: UUID().uuidString,
                text: initial,
                isUser: false,
                timestamp: Date()
            )
        ]
        botExpression = "NEUTRAL"
    }

    func resetChat() {
        hasStarted = false
        selectedModeId = nil
        messages = []
        currentMessage = ""
        isLoading = false
        botExpression = "NEUTRAL"
        summarySheetPresented = false
        summaryReport = nil
        summaryError = nil
        summarizeHint = nil
        isSummarizing = false
    }

    func endAndSummarize() {
        summarizeHint = nil
        if !hasUserMessages {
            summarizeHint = "Send at least one message so we can summarize your chat."
            return
        }
        isSummarizing = true
        summaryError = nil
        AIService.shared.fetchSummary { [weak self] result in
            guard let self else { return }
            self.isSummarizing = false
            switch result {
            case .success(let report):
                self.summaryReport = report
                self.summaryError = nil
            case .failure(let error):
                self.summaryReport = nil
                self.summaryError = error.localizedDescription
            }
            self.summarySheetPresented = true
        }
    }

    func closeSummaryOnly() {
        summarySheetPresented = false
    }

    func endSessionAfterSummary() {
        summarySheetPresented = false
        summaryReport = nil
        summaryError = nil
        resetChat()
    }

    func sendMessage() {
        guard hasStarted else { return }
        let trimmed = currentMessage.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let userMessage = ChatMessage(
            id: UUID().uuidString,
            text: trimmed,
            isUser: true,
            timestamp: Date()
        )

        messages.append(userMessage)
        currentMessage = ""
        isLoading = true

        receiveAIResponse(for: trimmed)
    }

    func receiveAIResponse(for text: String) {
        AIService.shared.generateResponse(userMessage: text) { [weak self] responseText in
            guard let self = self else { return }

            let aiMessage = ChatMessage(
                id: UUID().uuidString,
                text: responseText,
                isUser: false,
                timestamp: Date()
            )

            self.isLoading = false
            self.botExpression = self.expression(for: responseText)
            self.messages.append(aiMessage)
        }
    }

    private func expression(for text: String) -> String {
        let lower = text.lowercased()
        for (expression, keywords) in expressionKeywords {
            if keywords.contains(where: { lower.contains($0) }) {
                return expression
            }
        }
        return "DEFAULT"
    }
}
