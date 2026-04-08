import SwiftUI

struct BookingView: View {
    let therapist: Therapist
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var viewModel = BookingViewModel()
    
    @State private var selectedDate = Date()
    @State private var selectedSlot: String? = nil
    @State private var reason = ""
    @State private var shouldOpenMeet = false
    
    let slots = ["10:00 AM", "10:45 AM", "11:30 AM", "02:00 PM", "03:30 PM", "05:00 PM"]
    let unavailableSlots = ["10:45 AM", "02:00 PM"]
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    
                    // Session Details Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Book a session with")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text(therapist.name)
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    // Date Picker
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Select Date")
                            .font(.headline)
                        
                        DatePicker("Date", selection: $selectedDate, in: Date()..., displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                    }
                    .padding(.horizontal)
                    
                    // Time Slots
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Select Time")
                            .font(.headline)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(slots, id: \.self) { slot in
                                let isAvailable = !unavailableSlots.contains(slot)
                                let isSelected = selectedSlot == slot
                                
                                Button(action: {
                                    if isAvailable {
                                        selectedSlot = slot
                                    }
                                }) {
                                    Text(slot)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundColor(isSelected ? .white : (isAvailable ? .primary : .gray))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(isSelected ? Color.blue : (isAvailable ? Color(.systemBackground) : Color(.systemGray5)))
                                        .cornerRadius(8)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(isSelected ? Color.blue : Color(.systemGray4), lineWidth: 1)
                                        )
                                }
                                .disabled(!isAvailable)
                            }
                        }
                    }
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Reason for Session")
                            .font(.headline)
                        TextEditor(text: $reason)
                            .frame(minHeight: 110)
                            .padding(8)
                            .background(Color(.systemBackground))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                            .cornerRadius(10)
                    }
                    .padding(.horizontal)
                    
                    // Summary Section
                    if let selectedSlot = selectedSlot {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Booking Summary")
                                .font(.headline)
                            
                            VStack(spacing: 12) {
                                SummaryRow(title: "Date", value: selectedDate.formatted(date: .abbreviated, time: .omitted))
                                SummaryRow(title: "Time", value: selectedSlot)
                                Divider()
                                SummaryRow(title: "Total Amount", value: "₹\(Int(therapist.sessionPrice))")
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                            
                            PrimaryButton(title: "Confirm Booking") {
                                viewModel.bookSession(
                                    therapistId: therapist.id,
                                    userId: appState.currentUser?.id ?? "unknown",
                                    reason: reason,
                                    date: selectedDate,
                                    time: selectedSlot,
                                    price: therapist.sessionPrice
                                )
                            }
                            .disabled(viewModel.isLoading || reason.trimmingCharacters(in: .whitespacesAndNewlines).count < 3)
                        }
                        .padding(.horizontal)
                        .padding(.top, 10)
                    }
                    
                    Spacer(minLength: 40)
                }
            }
            
            if viewModel.isLoading {
                LoadingView(text: "Booking Session...")
            }
        }
        .navigationTitle("Schedule Session")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Booking Error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { newValue in if !newValue { viewModel.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "Something went wrong.")
        }
        .alert(isPresented: $viewModel.isBookingSuccessful) {
            Alert(
                title: Text("Proceed to Payment"),
                message: Text("Now complete dummy payment to confirm your session and generate meeting link."),
                primaryButton: .default(Text("Open Payment")) {
                    if let url = viewModel.paymentURL {
                        UIApplication.shared.open(url)
                    }
                },
                secondaryButton: .cancel(Text("Later")) {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }
}

struct SummaryRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.bold)
        }
    }
}
