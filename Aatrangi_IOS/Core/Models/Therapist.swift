import Foundation

struct Therapist: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let profileImage: String
    let specialization: String
    let experienceYears: Int
    let languages: [String]
    let sessionPrice: Double
    let bio: String
    let nextAvailableSlot: Date
}
