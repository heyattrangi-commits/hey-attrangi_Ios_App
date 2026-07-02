import SwiftUI

struct MainTabView: View {
    init() {
        // Set tab bar appearance for a consistent charcoal look
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.attrangiBackground
        
        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }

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
        .tint(.attrangiOrange)
    }
}
