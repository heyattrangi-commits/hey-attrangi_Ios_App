import SwiftUI
import UIKit

struct SignupView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var viewModel = AuthViewModel()
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Create Account")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .padding(.top, 20)
                        .padding(.bottom, 10)
                    
                    VStack(spacing: 16) {
                        Picker("Role", selection: $viewModel.role) {
                            Text("Patient").tag("PATIENT")
                            Text("Caregiver").tag("CAREGIVER")
                            Text("Doctor").tag("DOCTOR")
                        }
                        .pickerStyle(.segmented)
                        
                        TextField("Full Name", text: $viewModel.name)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        
                        TextField("Email", text: $viewModel.email)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                        
                        TextField("Phone", text: $viewModel.phone)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.phonePad)
                        
                        TextField("Age", text: $viewModel.age)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.numberPad)
                            
                        TextField("Gender (optional)", text: $viewModel.gender)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            
                        SecureField("Password", text: $viewModel.password)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    .padding(.horizontal)
                    
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                    }
                    
                    PrimaryButton(title: "Create Account") {
                        viewModel.signup {
                            // On Success go back to login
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
        .navigationTitle("Sign Up")
        .navigationBarTitleDisplayMode(.inline)
    }
}
