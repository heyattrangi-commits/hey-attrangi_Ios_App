import Foundation

struct User: Codable, Identifiable {
    let id: String
    var name: String
    var email: String
    var role: String?
    var onboardingCompleted: Bool?
    var phone: String?
    var age: Int?
    var gender: String?
    var profilePhoto: String?
}
