import SwiftUI

enum TileType: String, Codable, CaseIterable {
    case wall
    case room
    case passage
    case doorClosed
    case doorOpen
    case stairs
    case blocked

    var isWalkable: Bool {
        switch self {
        case .room, .passage, .doorOpen, .stairs:
            return true
        default:
            return false
        }
    }

    var color: Color {
        switch self {
        case .wall:
            return Color(red: 0.3, green: 0.2, blue: 0.1)
        case .room:
            return Color(red: 0.6, green: 0.5, blue: 0.4)
        case .passage:
            return Color(red: 0.5, green: 0.4, blue: 0.3)
        case .doorClosed:
            return Color(red: 0.4, green: 0.25, blue: 0.1)
        case .doorOpen:
            return Color(red: 0.55, green: 0.45, blue: 0.35)
        case .stairs:
            return Color(red: 0.7, green: 0.6, blue: 0.3)
        case .blocked:
            return Color.black
        }
    }

    var symbol: String {
        switch self {
        case .wall: return "#"
        case .room: return "."
        case .passage: return ":"
        case .doorClosed: return "+"
        case .doorOpen: return "/"
        case .stairs: return "S"
        case .blocked: return "X"
        }
    }
}
