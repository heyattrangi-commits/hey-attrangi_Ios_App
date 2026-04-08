import SwiftUI

struct RoleOnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("Welcome to Hey Attrangi")
                .font(.title2)
                .fontWeight(.bold)
            Text("You are not registered yet. Start onboarding by choosing your role.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            
            Button {
                complete(role: "PATIENT")
            } label: {
                Text("Seeking Help")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.teal)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .disabled(isLoading)
            .padding(.horizontal)
            
            Button {
                complete(role: "DOCTOR")
            } label: {
                Text("I am Therapist")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color(.systemBackground))
                    .foregroundColor(.primary)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(.systemGray4), lineWidth: 1)
                    )
                    .cornerRadius(12)
            }
            .disabled(isLoading)
            .padding(.horizontal)
            
            if let errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.footnote)
                    .padding(.horizontal)
            }
            
            Spacer()
            Button("Logout") {
                appState.logout()
            }
            .foregroundColor(.red)
            .padding(.bottom, 24)
        }
    }
    
    private func complete(role: String) {
        isLoading = true
        errorMessage = nil
        APIService.shared.completeOnboarding(role: role) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let user):
                    appState.completeOnboarding(with: user)
                case .failure(let error):
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}

