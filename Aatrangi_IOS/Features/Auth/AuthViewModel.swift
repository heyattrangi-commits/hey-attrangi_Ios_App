import Foundation
import Combine

class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var name = ""
    @Published var phone = ""
    @Published var age = ""
    @Published var gender = ""
    @Published var role = "PATIENT"
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func login(appState: AppState) {
        errorMessage = nil
        
        guard !email.isEmpty else {
            errorMessage = "Email cannot be empty."
            return
        }
        
        guard !password.isEmpty else {
            errorMessage = "Password cannot be empty."
            return
        }
        
        isLoading = true
        
        APIService.shared.loginUser(email: email, password: password) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let (token, user, needsOnboarding)):
                    appState.login(token: token, user: user, needsOnboarding: needsOnboarding)
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func signup(appState: AppState, onSuccess: @escaping () -> Void) {
        errorMessage = nil
        
        guard !name.isEmpty else {
            errorMessage = "Name is required."
            return
        }
        
        guard !email.isEmpty else {
            errorMessage = "Email is required."
            return
        }
        
        guard !phone.isEmpty else {
            errorMessage = "Phone is required."
            return
        }
        
        guard password.count >= 8 else {
            errorMessage = "Password must be at least 8 characters."
            return
        }
        
        isLoading = true
        
        APIService.shared.signupUser(name: name, email: email, role: role, phone: phone, password: password, age: age, gender: gender) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let (user, needsOnboarding)):
                    if let token = KeychainManager.shared.getToken() {
                        appState.login(token: token, user: user, needsOnboarding: needsOnboarding)
                    }
                    onSuccess()
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }

    func loginWithGoogle(appState: AppState) {
        errorMessage = nil
        isLoading = true

        GoogleAuthService.shared.signIn { [weak self] signInResult in
            switch signInResult {
            case .success(let idToken):
                APIService.shared.googleLogin(idToken: idToken) { apiResult in
                    DispatchQueue.main.async {
                        self?.isLoading = false
                        switch apiResult {
                        case .success(let (token, user, needsOnboarding)):
                            appState.login(token: token, user: user, needsOnboarding: needsOnboarding)
                        case .failure(let error):
                            self?.errorMessage = error.localizedDescription
                        }
                    }
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self?.isLoading = false
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
