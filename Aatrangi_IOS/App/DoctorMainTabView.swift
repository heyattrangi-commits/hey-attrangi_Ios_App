import SwiftUI

struct DoctorMainTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                SessionListView()
            }
            .tabItem {
                Label("Sessions", systemImage: "calendar")
            }
            
            NavigationStack {
                AIChatView()
            }
            .tabItem {
                Label("AI", systemImage: "message")
            }
            
            NavigationStack {
                ProfileView()
            }
            .tabItem {
                Label("Profile", systemImage: "person")
            }
        }
        .tint(.teal)
    }
}

