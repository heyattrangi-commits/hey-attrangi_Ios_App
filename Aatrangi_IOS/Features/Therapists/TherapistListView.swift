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
                    }
                    .padding(10)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    
                    Button(action: {
                        viewModel.filterTherapists() // UI placeholder trigger
                    }) {
                        Image(systemName: "slider.horizontal.3")
                            .padding(10)
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                            .foregroundColor(.primary)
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
                        .foregroundColor(.primary)
                    
                    Text(therapist.specialization)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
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
                            .foregroundColor(.blue)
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
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .foregroundColor(.blue.opacity(0.7))
                }
            }
            .frame(width: size, height: size)
            .clipShape(Circle())
        } else {
            Image(systemName: image.isEmpty ? "person.circle.fill" : image)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: size, height: size)
                .foregroundColor(.blue.opacity(0.7))
        }
    }
}
