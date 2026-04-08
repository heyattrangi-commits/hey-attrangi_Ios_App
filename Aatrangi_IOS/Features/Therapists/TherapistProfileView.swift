import SwiftUI

struct TherapistProfileView: View {
    let therapist: Therapist
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 12) {
                    TherapistAvatar(image: therapist.profileImage, size: 100)
                        .padding(.top, 20)
                    
                    Text(therapist.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("\(therapist.specialization) • \(therapist.experienceYears) Years Exp")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                // Professional Info
                VStack(alignment: .leading, spacing: 16) {
                    Text("Professional Info")
                        .font(.headline)
                    
                    VStack(spacing: 12) {
                        InfoRow(title: "Specialization", value: therapist.specialization)
                        Divider()
                        InfoRow(title: "Languages", value: therapist.languages.joined(separator: ", "))
                        Divider()
                        InfoRow(title: "Session Price", value: "₹\(Int(therapist.sessionPrice))")
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                }
                .padding(.horizontal)
                
                // Bio
                VStack(alignment: .leading, spacing: 12) {
                    Text("About")
                        .font(.headline)
                    
                    Text(therapist.bio)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .lineSpacing(4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                
                // Booking Section
                VStack(spacing: 16) {
                    VStack {
                        Text("Next Available Slot")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text(therapist.nextAvailableSlot.formatted(date: .abbreviated, time: .shortened))
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    NavigationLink(destination: BookingView(therapist: therapist)) {
                        Text("Book Session")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                Spacer(minLength: 40)
            }
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct InfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}
