import SwiftUI

struct RootView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(.systemBackground), Color.teal.opacity(0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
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
        }
    }
}
