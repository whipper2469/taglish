import Foundation

enum Language: String, Codable, CaseIterable, Identifiable {
    case english
    case tagalog
    case ilocano

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .tagalog: return "Tagalog"
        case .ilocano: return "Ilocano"
        }
    }

    var speechLocale: Locale {
        switch self {
        case .english: return Locale(identifier: "en-US")
        case .tagalog: return Locale(identifier: "fil-PH")
        case .ilocano: return Locale(identifier: "ilo-PH")
        }
    }
}
