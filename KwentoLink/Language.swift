import Foundation

enum Language: String, Codable {
    case english
    case tagalog

    var displayName: String {
        switch self {
        case .english: return "English"
        case .tagalog: return "Tagalog"
        }
    }
}
