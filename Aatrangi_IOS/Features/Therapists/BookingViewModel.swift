import Foundation
import Combine

class BookingViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var isBookingSuccessful = false
    @Published var errorMessage: String? = nil
    @Published var meetURL: URL? = nil
    @Published var paymentURL: URL? = nil
    
    func bookSession(therapistId: String, userId: String, reason: String, date: Date, time: String, price: Double) {
        isLoading = true
        errorMessage = nil
        meetURL = nil
        paymentURL = nil

        APIService.shared.createBookingWithMeetURL(therapistId: therapistId, reason: reason, sessionDate: date, sessionTime: time, price: price) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success((_, let meetURL, let paymentURL)):
                    self?.meetURL = meetURL
                    self?.paymentURL = paymentURL
                    self?.isBookingSuccessful = true
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                    self?.isBookingSuccessful = false
                }
            }
        }
    }
}
