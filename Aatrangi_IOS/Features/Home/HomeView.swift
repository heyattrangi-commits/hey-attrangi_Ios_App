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
        ZStack {
            Color.attrangiBackground.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 32) { // Increased vertical spacing
                    
                    // 1️⃣ Header Greeting
                    VStack(alignment: .leading, spacing: 6) {
                        Text(viewModel.greeting)
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("How are you feeling today?")
                            .font(.system(size: 17))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    // 2️⃣ Upcoming Session Card
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Upcoming Session")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        CardView {
                            if let session = viewModel.upcomingSession {
                                VStack(alignment: .leading, spacing: 16) {
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text(session.therapistName)
                                                .font(.headline)
                                                .foregroundColor(.white)
                                            Text("\(session.date.formatted(date: .abbreviated, time: .omitted)) • \(session.time)")
                                                .font(.subheadline)
                                                .foregroundColor(.gray)
                                        }
                                        Spacer()
                                        Image(systemName: "video.fill")
                                            .foregroundColor(.attrangiOrange)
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
                                            .background(Color.attrangiOrange)
                                            .cornerRadius(12)
                                    }
                                }
                            } else {
                                Text("No upcoming sessions")
                                    .foregroundColor(.gray)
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
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: columns, spacing: 20) { // Increased spacing
                            NavigationLink(destination: AIChatView()) {
                                FeatureCard(icon: "sparkles",
                                            title: "Talk to AI",
                                            description: "Chat with your companion",
                                            color: .attrangiCoral)
                            }
                            
                            NavigationLink(destination: TherapistListView()) {
                                FeatureCard(icon: "person.2.fill",
                                            title: "Find Therapist",
                                            description: "Browse professionals",
                                            color: .attrangiRed)
                            }
                            
                            NavigationLink(destination: MoodTrackerView()) {
                                FeatureCard(icon: "heart.fill",
                                            title: "Log Mood",
                                            description: "Track your emotions",
                                            color: .attrangiYellow)
                            }
                            
                            NavigationLink(destination: SessionListView()) {
                                FeatureCard(icon: "calendar.badge.clock",
                                            title: "My Sessions",
                                            description: "View schedule",
                                            color: .attrangiOrange)
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // 4️⃣ Mood Trend Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Your Mood Trend")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        CardView {
                            if #available(iOS 16.0, *) {
                                Chart {
                                    ForEach(viewModel.recentMoodEntries) { entry in
                                        LineMark(
                                            x: .value("Day", entry.date, unit: .day),
                                            y: .value("Mood", entry.moodScore)
                                        )
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.attrangiYellow, .attrangiRed],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .lineStyle(StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                                        .symbol {
                                            Circle()
                                                .fill(Color.white)
                                                .frame(width: 8, height: 8)
                                                .overlay(Circle().stroke(Color.attrangiOrange, lineWidth: 2))
                                        }
                                        .interpolationMethod(.catmullRom)
                                        
                                        AreaMark(
                                            x: .value("Day", entry.date, unit: .day),
                                            y: .value("Mood", entry.moodScore)
                                        )
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.attrangiYellow.opacity(0.2), .attrangiRed.opacity(0.05)],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                        .interpolationMethod(.catmullRom)
                                    }
                                }
                                .frame(height: 180)
                                .chartYScale(domain: 0...10)
                                .chartXAxis {
                                    AxisMarks(values: .stride(by: .day)) { _ in
                                        AxisTick().foregroundStyle(.white.opacity(0.1))
                                        AxisGridLine().foregroundStyle(.white.opacity(0.1))
                                        AxisValueLabel().foregroundStyle(.gray)
                                    }
                                }
                                .chartYAxis {
                                    AxisMarks(position: .leading) { _ in
                                        AxisGridLine().foregroundStyle(.white.opacity(0.05))
                                        AxisValueLabel().foregroundStyle(.gray)
                                    }
                                }
                            } else {
                                Text("Charts available in iOS 16+")
                                    .foregroundColor(.gray)
                                    .frame(height: 180)
                            }
                        }
                        .padding(.horizontal)
                        
                        if viewModel.recentMoodEntries.count < 2 {
                            Text("Start logging your mood to see your personal trend.")
                                .font(.caption)
                                .foregroundColor(.gray)
                                .padding(.horizontal)
                                .padding(.top, 4)
                        }
                    }
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .navigationTitle("Home")
        .navigationBarHidden(true)
        .onAppear {
            viewModel.refresh(name: appState.currentUser?.name ?? "there")
        }
    }
}
