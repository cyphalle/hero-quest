import Foundation

enum CharacterClass: String, CaseIterable, Codable {
    case barbarian = "Barbare"
    case wizard = "Enchanteur"
    // Deferred: dwarf, elf

    var displayName: String {
        switch self {
        case .barbarian: return "Barbarian"
        case .wizard: return "Wizard"
        }
    }

    var description: String {
        switch self {
        case .barbarian:
            return "A mighty warrior with high HP and powerful attacks"
        case .wizard:
            return "A frail spellcaster with low HP but magical abilities"
        }
    }

    var stats: CharacterStats {
        switch self {
        case .barbarian:
            return CharacterStats(
                bodyPoints: 8,
                mindPoints: 2,
                attackDice: 3,
                defenseDice: 2,
                movementDice: 2
            )
        case .wizard:
            return CharacterStats(
                bodyPoints: 4,
                mindPoints: 6,
                attackDice: 1,
                defenseDice: 2,
                movementDice: 2
            )
        }
    }
}

struct CharacterStats: Codable {
    let bodyPoints: Int
    let mindPoints: Int
    let attackDice: Int
    let defenseDice: Int
    let movementDice: Int
}
