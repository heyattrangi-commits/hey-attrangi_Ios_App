import Foundation
import Combine

class AppState: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var authToken: String? = nil
    @Published var currentUser: User? = nil
    @Published var needsOnboarding: Bool = false
    
    init() {
        // Validate existing token on launch.
        if let token = KeychainManager.shared.getToken() {
            self.authToken = token
            APIService.shared.fetchMe { [weak self] result in
                DispatchQueue.main.async {
                    switch result {
                    case .success(let user):
                        self?.currentUser = user
                        self?.isLoggedIn = true
                        self?.needsOnboarding = !(user.onboardingCompleted ?? false)
                    case .failure:
                        // Token is stale/invalid -> clear session.
                        self?.logout()
                    }
                }
            }
        }
    }
    
    func login(token: String, user: User, needsOnboarding: Bool) {
        self.authToken = token
        self.currentUser = user
        self.isLoggedIn = true
        self.needsOnboarding = needsOnboarding
        UserDefaults.standard.set(user.id, forKey: "currentUserId")
        _ = KeychainManager.shared.saveToken(token)
    }
    
    func completeOnboarding(with user: User) {
        self.currentUser = user
        self.needsOnboarding = false
        UserDefaults.standard.set(user.id, forKey: "currentUserId")
    }
    
    func logout() {
        self.authToken = nil
        self.currentUser = nil
        self.isLoggedIn = false
        self.needsOnboarding = false
        UserDefaults.standard.removeObject(forKey: "currentUserId")
        _ = KeychainManager.shared.deleteToken()
    }
}
