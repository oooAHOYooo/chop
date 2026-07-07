import Foundation

enum WritingMode: String, Codable, CaseIterable, Identifiable {
    case project
    case log
    case freewrite

    var id: String { rawValue }

    var title: String {
        switch self {
        case .project: return "Project"
        case .log: return "Log"
        case .freewrite: return "Free Write"
        }
    }

    var tagline: String {
        switch self {
        case .project: return "Move one piece forward."
        case .log: return "Record what happened."
        case .freewrite: return "No rules. Just words."
        }
    }

    var icon: String {
        switch self {
        case .project: return "square.stack.3d.up"
        case .log: return "calendar"
        case .freewrite: return "pencil.and.scribble"
        }
    }
}
