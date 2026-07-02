import Foundation

class APIService {
    static let shared = APIService()
    
    private init() {}

    // Change this to your deployed backend base URL (Render/Vercel).
    // For local development, simulators can use localhost.
    #if targetEnvironment(simulator)
    private let baseURL = URL(string: "http://localhost:8080")!
    #else
    private let baseURL = URL(string: "http://192.168.0.121:8080")!
    #endif

    private lazy var decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    private lazy var encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    private func makeRequest(path: String, method: String = "GET", body: Encodable? = nil, requiresAuth: Bool = false) throws -> URLRequest {
        let url = baseURL.appendingPathComponent(path)
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.timeoutInterval = 15 // 15 seconds timeout
        req.setValue("application/json", forHTTPHeaderField: "Accept")

        if let body = body {
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try encoder.encode(AnyEncodable(body))
        }

        if requiresAuth, let token = KeychainManager.shared.getToken() {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        return req
    }

    private func run<T: Decodable>(_ req: URLRequest, completion: @escaping (Result<T, Error>) -> Void) {
        print("🚀 [API Request] \(req.httpMethod ?? "GET") \(req.url?.absoluteString ?? "")")
        
        URLSession.shared.dataTask(with: req) { [weak self] data, response, error in
            if let error = error {
                print("❌ [API Network Error] \(error.localizedDescription)")
                completion(.failure(error))
                return
            }

            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            let body = data ?? Data()
            
            print("✅ [API Response] Status: \(status)")

            if !(200...299).contains(status) {
                let message: String
                if let parsed = try? JSONDecoder().decode(APIErrorResponse.self, from: body), !parsed.error.isEmpty {
                    message = parsed.error
                } else {
                    message = String(data: body, encoding: .utf8) ?? "Request failed"
                }
                print("⚠️ [API Server Error] \(message)")
                completion(.failure(NSError(domain: "", code: status, userInfo: [NSLocalizedDescriptionKey: message])))
                return
            }

            do {
                guard let self else { throw NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Decoder not available"]) }
                let decoded = try self.decoder.decode(T.self, from: body)
                completion(.success(decoded))
            } catch {
                print("📦 [API Decoding Error] \(error)")
                completion(.failure(error))
            }
        }.resume()
    }
    
    func fetchTherapists() {
        // Placeholder for URLSession request
        guard let url = URL(string: "https://api.heyattrangi.com/therapists") else { return }
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Error fetching therapists: \(error)")
                return
            }
            print("Fetched therapists data.")
        }
        task.resume()
    }
    
    func loginUser(email: String, password: String, completion: @escaping (Result<(String, User, Bool), Error>) -> Void) {
        struct Payload: Encodable { let email: String; let password: String }
        struct Response: Decodable { let token: String; let user: User; let needsOnboarding: Bool? }

        do {
            let req = try makeRequest(path: "auth/login", method: "POST", body: Payload(email: email, password: password))
            run(req) { (result: Result<Response, Error>) in
                switch result {
                case .success(let r):
                    completion(.success((r.token, r.user, r.needsOnboarding ?? !(r.user.onboardingCompleted ?? false))))
                case .failure(let e):
                    completion(.failure(e))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }

    func googleLogin(idToken: String, completion: @escaping (Result<(String, User, Bool), Error>) -> Void) {
        struct Payload: Encodable { let idToken: String }
        struct Response: Decodable { let token: String; let user: User; let needsOnboarding: Bool? }

        do {
            let req = try makeRequest(path: "auth/google", method: "POST", body: Payload(idToken: idToken))
            run(req) { (result: Result<Response, Error>) in
                switch result {
                case .success(let r):
                    completion(.success((r.token, r.user, r.needsOnboarding ?? !(r.user.onboardingCompleted ?? false))))
                case .failure(let e):
                    completion(.failure(e))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
    
    func signupUser(name: String, email: String, role: String, phone: String, password: String, age: String, gender: String, completion: @escaping (Result<(User, Bool), Error>) -> Void) {
        struct Payload: Encodable {
            let name: String
            let email: String
            let role: String
            let password: String
            let phone: String
            let age: Int?
            let gender: String
        }
        struct Response: Decodable { let token: String; let user: User; let needsOnboarding: Bool? }

        let ageInt = Int(age)

        do {
            let req = try makeRequest(
                path: "auth/signup",
                method: "POST",
                body: Payload(name: name, email: email, role: role, password: password, phone: phone, age: ageInt, gender: gender)
            )
            run(req) { (result: Result<Response, Error>) in
                switch result {
                case .success(let r):
                    // Persist token so the app can immediately call authenticated endpoints
                    _ = KeychainManager.shared.saveToken(r.token)
                    completion(.success((r.user, r.needsOnboarding ?? !(r.user.onboardingCompleted ?? false))))
                case .failure(let e):
                    completion(.failure(e))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }

    func fetchTherapists(completion: @escaping (Result<[Therapist], Error>) -> Void) {
        do {
            let req = try makeRequest(path: "therapists")
            run(req, completion: completion)
        } catch {
            completion(.failure(error))
        }
    }

    func fetchMoodEntries(completion: @escaping (Result<[MoodEntry], Error>) -> Void) {
        do {
            let req = try makeRequest(path: "moods", requiresAuth: true)
            run(req, completion: completion)
        } catch {
            completion(.failure(error))
        }
    }

    func createMoodEntry(
        moodScore: Int,
        moodKey: String?,
        emotionTags: [String],
        note: String,
        date: Date = Date(),
        energyLevel: Int?,
        stressLevel: Int?,
        sleepQuality: Int?,
        completion: @escaping (Result<MoodEntry, Error>) -> Void
    ) {
        struct Payload: Encodable {
            let moodScore: Int
            let moodKey: String?
            let emotionTags: [String]
            let note: String
            let date: Date
            let energyLevel: Int?
            let stressLevel: Int?
            let sleepQuality: Int?
        }
        do {
            let req = try makeRequest(
                path: "moods",
                method: "POST",
                body: Payload(
                    moodScore: moodScore,
                    moodKey: moodKey,
                    emotionTags: emotionTags,
                    note: note,
                    date: date,
                    energyLevel: energyLevel,
                    stressLevel: stressLevel,
                    sleepQuality: sleepQuality
                ),
                requiresAuth: true
            )
            run(req, completion: completion)
        } catch {
            completion(.failure(error))
        }
    }

    func fetchSessions(completion: @escaping (Result<[Session], Error>) -> Void) {
        do {
            let req = try makeRequest(path: "sessions", requiresAuth: true)
            run(req, completion: completion)
        } catch {
            completion(.failure(error))
        }
    }

    func fetchMe(completion: @escaping (Result<User, Error>) -> Void) {
        do {
            let req = try makeRequest(path: "auth/me", requiresAuth: true)
            run(req, completion: completion)
        } catch {
            completion(.failure(error))
        }
    }

    func updateMe(name: String, phone: String?, age: Int?, gender: String?, profilePhoto: String?, completion: @escaping (Result<User, Error>) -> Void) {
        struct Payload: Encodable {
            let name: String
            let phone: String?
            let age: Int?
            let gender: String?
            let profilePhoto: String?
        }
        do {
            let req = try makeRequest(path: "auth/me", method: "PATCH", body: Payload(name: name, phone: phone, age: age, gender: gender, profilePhoto: profilePhoto), requiresAuth: true)
            run(req, completion: completion)
        } catch {
            completion(.failure(error))
        }
    }

    func createBooking(therapistId: String, sessionDate: Date, sessionTime: String, price: Double, completion: @escaping (Result<Booking, Error>) -> Void) {
        struct Payload: Encodable { let therapistId: String; let sessionDate: Date; let sessionTime: String; let price: Double }
        do {
            let req = try makeRequest(path: "bookings", method: "POST", body: Payload(therapistId: therapistId, sessionDate: sessionDate, sessionTime: sessionTime, price: price), requiresAuth: true)
            run(req, completion: completion)
        } catch {
            completion(.failure(error))
        }
    }

    func createBookingWithMeetURL(therapistId: String, reason: String, sessionDate: Date, sessionTime: String, price: Double, completion: @escaping (Result<(Booking, URL?, URL?), Error>) -> Void) {
        struct Payload: Encodable { let therapistId: String; let reason: String; let sessionDate: Date; let sessionTime: String; let price: Double }
        struct Response: Decodable { let id: String; let therapistId: String; let userId: String; let reason: String; let sessionDate: Date; let sessionTime: String; let price: Double; let status: String; let meetUrl: String?; let paymentUrl: String? }
        do {
            let req = try makeRequest(path: "bookings", method: "POST", body: Payload(therapistId: therapistId, reason: reason, sessionDate: sessionDate, sessionTime: sessionTime, price: price), requiresAuth: true)
            run(req) { (result: Result<Response, Error>) in
                switch result {
                case .success(let r):
                    let booking = Booking(id: r.id, therapistId: r.therapistId, userId: r.userId, sessionDate: r.sessionDate, sessionTime: r.sessionTime, price: r.price, status: r.status)
                    completion(.success((booking, r.meetUrl.flatMap(URL.init(string:)), r.paymentUrl.flatMap(URL.init(string:)))))
                case .failure(let e):
                    completion(.failure(e))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }

    func completeOnboarding(role: String, completion: @escaping (Result<User, Error>) -> Void) {
        struct Payload: Encodable { let role: String }
        struct Response: Decodable { let success: Bool; let user: User }
        do {
            let req = try makeRequest(path: "auth/onboarding/complete", method: "POST", body: Payload(role: role), requiresAuth: true)
            run(req) { (result: Result<Response, Error>) in
                switch result {
                case .success(let r):
                    completion(.success(r.user))
                case .failure(let e):
                    completion(.failure(e))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
}

private struct APIErrorResponse: Decodable {
    let error: String
}

// Helps encode `Encodable` values without generics leaking out.
private struct AnyEncodable: Encodable {
    let value: Encodable
    init(_ value: Encodable) { self.value = value }
    func encode(to encoder: Encoder) throws { try value.encode(to: encoder) }
}
