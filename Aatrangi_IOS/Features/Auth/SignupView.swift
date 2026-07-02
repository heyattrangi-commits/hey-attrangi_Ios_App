import SwiftUI
import UIKit

struct SignupView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = AuthViewModel()
    
    var body: some View {
        ZStack {
            // Premium Background Gradient
            LinearGradient(
                colors: [Color.teal.opacity(0.1), Color(.systemBackground)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Text("Create Account")
                            .font(.system(size: 34, weight: .bold))
                            .tracking(-0.5)
                        
                        Text("Join our community for wellness")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 40)
                    
                    VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("I am a...")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)
                                .padding(.leading, 4)
                            
                            Picker("Role", selection: $viewModel.role) {
                                Text("Patient").tag("PATIENT")
                                Text("Caregiver").tag("CAREGIVER")
                                Text("Doctor").tag("DOCTOR")
                            }
                            .pickerStyle(.segmented)
                        }
                        
                        CustomInputField(title: "Full Name", placeholder: "John Doe", text: $viewModel.name)
                        CustomInputField(title: "Email", placeholder: "john@example.com", text: $viewModel.email, keyboardType: .emailAddress)
                        CustomInputField(title: "Phone", placeholder: "+1234567890", text: $viewModel.phone, keyboardType: .phonePad)
                        
                        HStack(spacing: 16) {
                            CustomInputField(title: "Age", placeholder: "25", text: $viewModel.age, keyboardType: .numberPad)
                            CustomInputField(title: "Gender", placeholder: "Optional", text: $viewModel.gender)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)
                                .padding(.leading, 4)
                            
                            SecureField("Create a password", text: $viewModel.password)
                                .padding()
                                .background(Color(.secondarySystemBackground))
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                    
                    if let error = viewModel.errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                            Text(error)
                        }
                        .foregroundColor(.red)
                        .font(.caption)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                    }
                    
                    PrimaryButton(title: "Create Account") {
                        viewModel.signup(appState: appState) {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    .disabled(viewModel.isLoading)
                    
                    Spacer(minLength: 40)
                }
            }
            
            if viewModel.isLoading {
                LoadingView()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct CustomInputField: View {
    var title: String
    var placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
                .padding(.leading, 4)
            
            TextField(placeholder, text: $text)
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
                .keyboardType(keyboardType)
                .textInputAutocapitalization(.never)
        }
    }
}
