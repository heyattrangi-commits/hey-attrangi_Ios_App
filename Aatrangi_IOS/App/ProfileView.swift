import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = ProfileViewModel()
    @State private var isEditing = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                header

                if let user = viewModel.user {
                    infoCard(user: user)
                } else if viewModel.isLoading {
                    LoadingView(text: "Loading profile...")
                        .padding(.top, 24)
                }

                actions
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .background(Color.attrangiBackground)
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.load(appState: appState)
        }
        .sheet(isPresented: $isEditing) {
            editSheet
        }
        .alert("Profile Error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { newValue in if !newValue { viewModel.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "Something went wrong.")
        }
    }

    private var header: some View {
        VStack(spacing: 14) {
            ProfileAvatarView(
                photoURL: viewModel.user?.profilePhoto,
                displayName: viewModel.user?.name,
                emailFallback: viewModel.user?.email,
                size: 108
            )

            Text(viewModel.user?.name ?? "Your Account")
                .font(.title2)
                .fontWeight(.bold)

            if let email = viewModel.user?.email, !email.isEmpty {
                Text(email)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.attrangiCard)
                .shadow(color: .black.opacity(0.1), radius: 12, x: 0, y: 4)
        )
    }

    private func infoCard(user: User) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Account details")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)

                row("Role", (user.role ?? "PATIENT").capitalized)
                Divider().opacity(0.35)
                row("Phone", user.phone ?? "—")
                Divider().opacity(0.35)
                row("Age", user.age.map(String.init) ?? "—")
                Divider().opacity(0.35)
                row("Gender", user.gender ?? "—")
            }
        }
    }

    private var actions: some View {
        VStack(spacing: 12) {
            Button {
                if let user = viewModel.user {
                    viewModel.syncEditFields(from: user)
                }
                isEditing = true
            } label: {
                Text("Edit Profile")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.attrangiOrange)
                    .foregroundColor(.white)
                    .cornerRadius(14)
            }
            .disabled(viewModel.user == nil)

            Button(role: .destructive) {
                appState.logout()
            } label: {
                Text("Logout")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.attrangiRed.opacity(0.12))
                    .foregroundColor(.attrangiRed)
                    .cornerRadius(14)
            }
        }
        .padding(.top, 4)
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .foregroundColor(.white.opacity(0.7))
            Spacer(minLength: 16)
            Text(value)
                .multilineTextAlignment(.trailing)
                .fontWeight(.medium)
                .foregroundColor(.white)
        }
    }

    private var editSheet: some View {
        NavigationStack {
            Form {
                Section {
                    ProfileAvatarView(
                        photoURL: viewModel.editProfilePhoto.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            ? nil
                            : viewModel.editProfilePhoto,
                        displayName: viewModel.editName,
                        emailFallback: viewModel.user?.email,
                        size: 120
                    )
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                    .padding(.vertical, 8)
                } header: {
                    Text("Preview")
                } footer: {
                    Text("Your photo appears here and on your profile header. Use a direct link to an image (HTTPS).")
                        .font(.footnote)
                }

                Section("Basic") {
                    TextField("Name", text: $viewModel.editName)
                    TextField("Phone", text: $viewModel.editPhone)
                        .keyboardType(.phonePad)
                    TextField("Age", text: $viewModel.editAge)
                        .keyboardType(.numberPad)
                    TextField("Gender", text: $viewModel.editGender)
                }

                Section {
                    TextField("https://example.com/photo.jpg", text: $viewModel.editProfilePhoto)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                } header: {
                    Text("Photo link")
                } footer: {
                    Text("Clear the field to show your initials instead.")
                        .font(.footnote)
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isEditing = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.saveEdits(appState: appState) {
                            isEditing = false
                        }
                    }
                    .disabled(viewModel.editName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

// MARK: - Avatar (web-style: image or initials in gradient ring)

private struct ProfileAvatarView: View {
    let photoURL: String?
    let displayName: String?
    var emailFallback: String? = nil
    var size: CGFloat = 96
    var ringColor: Color = .attrangiOrange

    private var trimmedURL: String? {
        let s = photoURL?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !s.isEmpty, s.hasPrefix("http"), URL(string: s) != nil else { return nil }
        return s
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [ringColor.opacity(0.85), Color.attrangiCoral.opacity(0.65)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            if let s = trimmedURL, let url = URL(string: s) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img):
                        img
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        initialsContent
                    case .empty:
                        ProgressView()
                            .tint(.white)
                    @unknown default:
                        initialsContent
                    }
                }
            } else {
                initialsContent
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(
            Circle()
                .stroke(ringColor.opacity(0.4), lineWidth: max(3, size * 0.03))
        )
        .shadow(color: ringColor.opacity(0.2), radius: 8, x: 0, y: 4)
    }

    private var initialsContent: some View {
        Text(InitialsComposer.text(fromName: displayName, emailFallback: emailFallback))
            .font(.system(size: size * 0.34, weight: .semibold, design: .rounded))
            .foregroundColor(.white)
    }

    private enum InitialsComposer {
        static func text(fromName name: String?, emailFallback: String?) -> String {
            let n = name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if !n.isEmpty {
                let parts = n.split(separator: " ").filter { !$0.isEmpty }
                if parts.count >= 2 {
                    let a = parts[0].prefix(1)
                    let b = parts[1].prefix(1)
                    return String(a + b).uppercased()
                }
                return String(n.prefix(2)).uppercased()
            }
            let e = emailFallback?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if let c = e.first { return String(c).uppercased() }
            return "?"
        }
    }
}

#Preview {
    ProfileView()
}
