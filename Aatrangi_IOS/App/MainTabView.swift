import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: "house")
            }
            
            NavigationStack {
                TherapistListView()
            }
            .tabItem {
                Label("Therapists", systemImage: "heart.text.square")
            }
            
            NavigationStack {
                AIChatView()
            }
            .tabItem {
                Label("AI Companion", systemImage: "message")
            }
            
            NavigationStack {
                MoodTrackerView()
            }
            .tabItem {
                Label("Mood", systemImage: "face.smiling")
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
