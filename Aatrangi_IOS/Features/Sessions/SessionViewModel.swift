import Foundation
import UIKit
import Combine

class SessionViewModel: ObservableObject {
    @Published var upcomingSessions: [Session] = []
    @Published var pastSessions: [Session] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    init() {
        fetchSessions()
    }
    
    func fetchSessions() {
        isLoading = true
        errorMessage = nil
        
        APIService.shared.fetchSessions { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let sessions):
                    let now = Date()
                    self?.upcomingSessions = sessions.filter { $0.status.lowercased() == "upcoming" || $0.date >= now }
                    self?.pastSessions = sessions.filter { !(( $0.status.lowercased() == "upcoming") || ($0.date >= now)) }
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                    self?.upcomingSessions = []
                    self?.pastSessions = []
                }
            }
        }
    }
    
    func joinSession(link: String) {
        if let url = URL(string: link), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
}
