import SwiftUI

struct SessionDetailView: View {
    let session: Session
    @ObservedObject var viewModel: SessionViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header Profiling
                VStack(spacing: 12) {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.blue.opacity(0.7))
                        .padding(.top, 20)
                    
                    Text(session.therapistName)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    if session.status == "upcoming" {
                        Text("Upcoming Session")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.blue)
                    } else if session.status == "completed" {
                        Text("Completed Session")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.green)
                    } else {
                        Text("Cancelled Session")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.red)
                    }
                }
                
                // Detailed Information Card
                CardView {
                    VStack(spacing: 16) {
                        SessionDetailRow(icon: "calendar", title: "Date", value: session.date.formatted(date: .long, time: .omitted))
                        Divider()
                        SessionDetailRow(icon: "clock", title: "Time", value: session.time)
                        Divider()
                        SessionDetailRow(icon: "video.fill", title: "Platform", value: "Hey Attrangi Video")
                    }
                    .padding(.vertical, 4)
                }
                .padding(.horizontal)
                
                // Primary Action handling
                if session.status == "upcoming" {
                    NavigationLink(destination: VideoSessionView(session: session)) {
                        Text("Join Session")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                } else {
                    PrimaryButton(title: "Book Again") {
                        // In reality, this would navigate to booking view for this therapist
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                }
                
                Spacer(minLength: 40)
            }
        }
        .navigationTitle("Session Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SessionDetailRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 24)
            
            Text(title)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .fontWeight(.medium)
        }
    }
}
