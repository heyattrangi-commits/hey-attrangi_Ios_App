import SwiftUI

struct TherapistListView: View {
    @StateObject private var viewModel = TherapistViewModel()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Search Bar and Filter
                HStack {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        TextField("Search names, specializations...", text: $viewModel.searchText)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                            .foregroundColor(.white)
                    }
                    .padding(10)
                    .background(Color.attrangiCard)
                    .cornerRadius(10)
                    
                    Button(action: {
                        viewModel.filterTherapists() // UI placeholder trigger
                    }) {
                        Image(systemName: "slider.horizontal.3")
                            .padding(10)
                            .background(Color.attrangiCard)
                            .cornerRadius(10)
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal)
                
                // Therapist List
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.filteredTherapists) { therapist in
                        NavigationLink(destination: TherapistProfileView(therapist: therapist)) {
                            TherapistCard(therapist: therapist)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal)
                
                Spacer(minLength: 40)
            }
            .padding(.top, 10)
        }
        .background(Color.attrangiBackground)
        .navigationTitle("Therapists")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct TherapistCard: View {
    let therapist: Therapist
    
    var body: some View {
        CardView {
            HStack(alignment: .top, spacing: 16) {
                TherapistAvatar(image: therapist.profileImage, size: 70)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(therapist.name)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(therapist.specialization)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    HStack {
                        Image(systemName: "briefcase.fill")
                            .font(.caption)
                        Text("\(therapist.experienceYears) yrs")
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                    
                    HStack {
                        Text("₹\(Int(therapist.sessionPrice))/session")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.attrangiRed)
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("Next slot:")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text(therapist.nextAvailableSlot.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                    }
                    .padding(.top, 4)
                }
            }
        }
    }
}

struct TherapistAvatar: View {
    let image: String
    let size: CGFloat
    
    var body: some View {
        if image.hasPrefix("http"), let url = URL(string: image) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let loaded):
                    loaded
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                default:
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.attrangiOrange, .attrangiRed],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            Image(systemName: "person.fill")
                                .foregroundColor(.white.opacity(0.8))
                        )
                }
            }
            .frame(width: size, height: size)
            .clipShape(Circle())
        } else {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [.attrangiCoral, .attrangiYellow],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    Image(systemName: "person.fill")
                        .foregroundColor(.white.opacity(0.8))
                )
        }
    }
}
