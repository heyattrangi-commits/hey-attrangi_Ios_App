import SwiftUI

struct SessionListView: View {
    @StateObject private var viewModel = SessionViewModel()
    @State private var selectedTab = 0
    
    var body: some View {
        VStack(spacing: 0) {
            Picker("Sessions", selection: $selectedTab) {
                Text("Upcoming").tag(0)
                Text("Past").tag(1)
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()
            
            ScrollView {
                LazyVStack(spacing: 16) {
                    if selectedTab == 0 {
                        // Upcoming List
                        if viewModel.upcomingSessions.isEmpty {
                            Text("No upcoming sessions")
                                .foregroundColor(.secondary)
                                .padding(.top, 40)
                        } else {
                            ForEach(viewModel.upcomingSessions) { session in
                                NavigationLink(destination: SessionDetailView(session: session, viewModel: viewModel)) {
                                    SessionCard(session: session) {
                                        viewModel.joinSession(link: session.sessionLink)
                                    }
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    } else {
                        // Past List
                        if viewModel.pastSessions.isEmpty {
                            Text("No past sessions")
                                .foregroundColor(.secondary)
                                .padding(.top, 40)
                        } else {
                            ForEach(viewModel.pastSessions) { session in
                                NavigationLink(destination: SessionDetailView(session: session, viewModel: viewModel)) {
                                    SessionCard(session: session)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("My Sessions")
        .navigationBarTitleDisplayMode(.inline)
    }
}
