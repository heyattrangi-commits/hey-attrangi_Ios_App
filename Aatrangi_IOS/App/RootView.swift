import SwiftUI

struct RootView: View {
    @EnvironmentObject var appState: AppState
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            if showSplash {
                SplashView()
                    .transition(.opacity)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation {
                                showSplash = false
                            }
                        }
                    }
            } else {
                Group {
                    if appState.isLoggedIn {
                        if appState.needsOnboarding {
                            RoleOnboardingView()
                        } else if (appState.currentUser?.role ?? "PATIENT") == "DOCTOR" {
                            DoctorMainTabView()
                        } else {
                            MainTabView()
                        }
                    } else {
                        LoginView()
                    }
                }
                .transition(.opacity)
            }
        }
    }
}
