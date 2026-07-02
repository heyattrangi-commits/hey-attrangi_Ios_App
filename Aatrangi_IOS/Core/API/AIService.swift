import Foundation

class AIService {
    static let shared = AIService()
    
    private init() {}
    
    func generateResponse(userMessage: String, completion: @escaping (String) -> Void) {
        // If user isn't logged in yet, fall back to local mock responses.
        guard let token = KeychainManager.shared.getToken(),
              let url = URL(string: "http://10.0.10.57:8080/ai/chat")
        else {
            DispatchQueue.global().asyncAfter(deadline: .now() + 1.0) {
                let responses = [
                    "I hear you. Do you want to tell me more about what you're feeling?",
                    "That sounds challenging. How have you been coping with it?",
                    "It's completely valid to feel that way. Let's talk about it.",
                    "I'm here for you. What do you think would help right now?",
                    "Take a deep breath. You're doing the best you can."
                ]
                let mockReply = responses.randomElement() ?? "I understand."
                DispatchQueue.main.async { completion(mockReply) }
            }
            return
        }

        struct Payload: Encodable { let session_id: String; let message: String }
        struct Response: Decodable { let reply: String }
        let userId = UserDefaults.standard.string(forKey: "currentUserId") ?? "guest"
        let sessionId = "patient_\(userId)"

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let encoder = JSONEncoder()
        do {
            req.httpBody = try encoder.encode(Payload(session_id: sessionId, message: userMessage))
        } catch {
            DispatchQueue.main.async { completion("I’m having trouble understanding that right now. Try again?") }
            return
        }

        let decoder = JSONDecoder()
        URLSession.shared.dataTask(with: req) { data, response, error in
            if error != nil {
                DispatchQueue.main.async { completion("I’m here with you. Want to share a bit more?") }
                return
            }
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            guard (200...299).contains(status), let data = data else {
                DispatchQueue.main.async { completion("I’m here with you. What’s been on your mind?") }
                return
            }
            if let decoded = try? decoder.decode(Response.self, from: data) {
                DispatchQueue.main.async { completion(decoded.reply) }
            } else {
                DispatchQueue.main.async { completion("I’m here with you. Want to tell me more?") }
            }
        }.resume()
    }

    /// POST /ai/summary — same session id convention as chat (`patient_<userId>`).
    func fetchSummary(completion: @escaping (Result<String, Error>) -> Void) {
        guard let token = KeychainManager.shared.getToken(),
              let url = URL(string: "http://10.0.10.57:8080/ai/summary")
        else {
            DispatchQueue.main.async {
                completion(.failure(NSError(
                    domain: "AIService",
                    code: 401,
                    userInfo: [NSLocalizedDescriptionKey: "Sign in to generate a session summary."]
                )))
            }
            return
        }

        struct Payload: Encodable { let session_id: String }
        let userId = UserDefaults.standard.string(forKey: "currentUserId") ?? "guest"
        let sessionId = "patient_\(userId)"

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        do {
            req.httpBody = try JSONEncoder().encode(Payload(session_id: sessionId))
        } catch {
            DispatchQueue.main.async { completion(.failure(error)) }
            return
        }

        URLSession.shared.dataTask(with: req) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            let body = data ?? Data()
            if !(200...299).contains(status) {
                let message: String
                if let obj = try? JSONSerialization.jsonObject(with: body) as? [String: Any],
                   let err = obj["error"] as? String, !err.isEmpty {
                    message = err
                } else {
                    message = String(data: body, encoding: .utf8) ?? "Could not load summary."
                }
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "AIService", code: status, userInfo: [NSLocalizedDescriptionKey: message])))
                }
                return
            }
            struct OK: Decodable { let report: String? }
            if let decoded = try? JSONDecoder().decode(OK.self, from: body) {
                let trimmed = decoded.report?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                let report = trimmed.isEmpty ? "No summary returned." : trimmed
                DispatchQueue.main.async { completion(.success(report)) }
            } else {
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "AIService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid summary response."])))
                }
            }
        }.resume()
    }
}
