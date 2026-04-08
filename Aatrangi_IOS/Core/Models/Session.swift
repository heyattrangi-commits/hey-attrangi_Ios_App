import Foundation

struct Session: Codable, Identifiable {
    let id: String
    let therapistName: String
    let therapistId: String
    let date: Date
    let time: String
    let status: String
    let sessionLink: String
    var channelName: String?
}
