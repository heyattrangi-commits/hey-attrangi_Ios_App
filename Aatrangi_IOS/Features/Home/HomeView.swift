import SwiftUI
import Charts

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.openURL) private var openURL
    @StateObject private var viewModel = HomeViewModel()
    
    // Grid Setup for 2 columns
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                
                // 1️⃣ Header Greeting
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.greeting)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("How are you feeling today?")
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                // 2️⃣ Upcoming Session Card
                VStack(alignment: .leading, spacing: 12) {
                    Text("Upcoming Session")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    CardView {
                        if let session = viewModel.upcomingSession {
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(session.therapistName)
                                            .font(.headline)
                                        Text("\(session.date.formatted(date: .abbreviated, time: .omitted)) • \(session.time)")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "video.fill")
                                        .foregroundColor(.blue)
                                        .font(.title2)
                                }
                                
                                Button(action: {
                                    if let url = URL(string: session.sessionLink) {
                                        openURL(url)
                                    }
                                }) {
                                    Text("Join Session")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(Color.blue)
                                        .cornerRadius(8)
                                }
                            }
                        } else {
                            Text("No upcoming sessions")
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 10)
                        }
                    }
                    .padding(.horizontal)
                }
                
                // 3️⃣ Feature Cards
                VStack(alignment: .leading, spacing: 12) {
                    Text("Explore")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    LazyVGrid(columns: columns, spacing: 16) {
                        NavigationLink(destination: AIChatView()) {
                            CardView {
                                FeatureCard(icon: "message.fill",
                                            title: "Talk to AI",
                                            description: "Chat with your companion",
                                            color: .purple)
                            }
                        }
                        
                        NavigationLink(destination: TherapistListView()) {
                            CardView {
                                FeatureCard(icon: "magnifyingglass",
                                            title: "Find Therapist",
                                            description: "Browse professionals",
                                            color: .blue)
                            }
                        }
                        
                        NavigationLink(destination: MoodTrackerView()) {
                            CardView {
                                FeatureCard(icon: "face.smiling.fill",
                                            title: "Log Mood",
                                            description: "Track your emotions",
                                            color: .orange)
                            }
                        }
                        
                        NavigationLink(destination: SessionListView()) {
                            CardView {
                                FeatureCard(icon: "calendar",
                                            title: "My Sessions",
                                            description: "View schedule",
                                            color: .green)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
                // 4️⃣ Mood Trend Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Your Mood Trend")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    CardView {
                        if #available(iOS 16.0, *) {
                            Chart {
                                ForEach(viewModel.recentMoodEntries) { entry in
                                    LineMark(
                                        x: .value("Day", entry.date, unit: .day),
                                        y: .value("Mood", entry.moodScore)
                                    )
                                    .symbol(Circle())
                                    .interpolationMethod(.catmullRom)
                                }
                            }
                            .frame(height: 200)
                            .chartYScale(domain: 0...10)
                        } else {
                            Text("Charts available in iOS 16+")
                                .foregroundColor(.secondary)
                                .frame(height: 200)
                        }
                    }
                    .padding(.horizontal)
                }
                
                Spacer(minLength: 40)
            }
        }
        .navigationTitle("Home")
        .navigationBarHidden(true)
        .onAppear {
            viewModel.refresh(name: appState.currentUser?.name ?? "there")
        }
    }
}
