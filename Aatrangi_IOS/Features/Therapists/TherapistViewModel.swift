import Foundation
import Combine

class TherapistViewModel: ObservableObject {
    @Published var therapists: [Therapist] = []
    @Published var filteredTherapists: [Therapist] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var searchText: String = "" {
        didSet {
            searchTherapists()
        }
    }
    
    init() {
        fetchTherapists()
    }
    
    func fetchTherapists() {
        isLoading = true
        errorMessage = nil
        
        APIService.shared.fetchTherapists { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let therapists):
                    self?.therapists = therapists
                    self?.filteredTherapists = therapists
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                    self?.therapists = []
                    self?.filteredTherapists = []
                }
            }
        }
    }
    
    func filterTherapists() {
        // UI filter button action logic placeholder
        // In reality, this would filter by specific criteria (e.g. price, languages)
        self.filteredTherapists = self.therapists
    }
    
    func searchTherapists() {
        if searchText.isEmpty {
            filteredTherapists = therapists
        } else {
            let lowerSearchText = searchText.lowercased()
            filteredTherapists = therapists.filter { therapist in
                therapist.name.lowercased().contains(lowerSearchText) ||
                therapist.specialization.lowercased().contains(lowerSearchText) ||
                therapist.languages.contains(where: { $0.lowercased().contains(lowerSearchText) })
            }
        }
    }
}
