import SwiftUI
import UIKit

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = AuthViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 24) {
                    Spacer()
                    
                    VStack(spacing: 8) {
                        Text("Welcome Back")
                            .font(.system(size: 32, weight: .bold))
                        
                        Text("Hey Attrangi is here for you")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 20)
                    
                    VStack(spacing: 16) {
                        TextField("Email / Phone", text: $viewModel.email)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            .padding(.horizontal)
                        
                        SecureField("Password", text: $viewModel.password)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .padding(.horizontal)
                    }
                    
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                    }
                    
                    PrimaryButton(title: "Login") {
                        viewModel.login(appState: appState)
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    .disabled(viewModel.isLoading)

                    Button(action: {
                        viewModel.loginWithGoogle(appState: appState)
                    }) {
                        Text("Continue with Google")
                            .font(.headline)
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(.systemBackground))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .disabled(viewModel.isLoading)
                    
                    NavigationLink(destination: SignupView()) {
                        Text("Don't have an account? Create one")
                            .font(.callout)
                            .fontWeight(.medium)
                            .foregroundColor(.blue)
                    }
                    .padding(.top, 10)
                    
                    Spacer()
                }
                
                if viewModel.isLoading {
                    LoadingView()
                }
            }
            .navigationBarHidden(true)
        }
    }
}
