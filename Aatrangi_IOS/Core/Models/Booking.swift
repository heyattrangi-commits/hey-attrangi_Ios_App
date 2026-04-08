import Foundation

struct Booking: Codable, Identifiable {
    let id: String
    let therapistId: String
    let userId: String
    let sessionDate: Date
    let sessionTime: String
    let price: Double
    let status: String
}
