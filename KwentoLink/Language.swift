import Foundation

enum Language: String, Codable, CaseIterable, Identifiable {
    case english
    case tagalog
    case cebuano
    case ilocano

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .tagalog: return "Tagalog"
        case .cebuano: return "Cebuano"
        case .ilocano: return "Ilocano"
        }
    }
}
