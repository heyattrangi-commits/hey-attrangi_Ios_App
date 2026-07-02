import SwiftUI
import UIKit

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = AuthViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Premium Dark Background
                Color.attrangiBackground
                    .ignoresSafeArea()
                
                VStack(spacing: 32) {
                    Spacer()
                    
                    VStack(spacing: 12) {
                        Image(systemName: "heart.text.square.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.attrangiOrange)
                            .padding(.bottom, 8)
                        
                        Text("Welcome Back")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(.white)
                            .tracking(-0.5)
                        
                        Text("Your companion for mental wellness")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.bottom, 20)
                    
                    VStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email or Phone")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.gray)
                                .padding(.leading, 4)
                            
                            TextField("Enter your email or phone", text: $viewModel.email)
                                .padding()
                                .background(Color.attrangiCard)
                                .cornerRadius(12)
                                .foregroundColor(.white)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.gray)
                                .padding(.leading, 4)
                            
                            SecureField("Enter your password", text: $viewModel.password)
                                .padding()
                                .background(Color.attrangiCard)
                                .cornerRadius(12)
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal)
                    
                    if let error = viewModel.errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                            Text(error)
                        }
                        .foregroundColor(.attrangiRed)
                        .font(.caption)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                    }
                    
                    VStack(spacing: 16) {
                        PrimaryButton(title: "Sign In") {
                            viewModel.login(appState: appState)
                        }
                        .disabled(viewModel.isLoading)
                        
                        HStack {
                            Rectangle().frame(height: 1).foregroundColor(Color.attrangiCard)
                            Text("OR").font(.caption2).foregroundColor(.gray)
                            Rectangle().frame(height: 1).foregroundColor(Color.attrangiCard)
                        }
                        .padding(.vertical, 8)
                        
                        Button(action: {
                            viewModel.loginWithGoogle(appState: appState)
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "g.circle.fill")
                                    .font(.title3)
                                Text("Continue with Google")
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.attrangiCard)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                    
                    NavigationLink(destination: SignupView()) {
                        HStack {
                            Text("Don't have an account?")
                                .foregroundColor(.gray)
                            Text("Create one")
                                .fontWeight(.bold)
                                .foregroundColor(.attrangiOrange)
                        }
                        .font(.callout)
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
