import Foundation

enum CombatDieResult: CaseIterable {
    case skull
    case whiteShield
    case blackShield
    case blank

    var isHit: Bool { self == .skull }
    var isBlock: Bool { self == .whiteShield || self == .blackShield }
}

struct Dice {
    /// Roll movement dice (sum of 1d6 per die)
    static func rollMovement(dice: Int = 1) -> Int {
        (0..<dice).reduce(0) { sum, _ in
            sum + Int.random(in: 1...6)
        }
    }

    /// Roll combat dice
    /// Combat dice have: 3 skulls (hit), 2 shields (block), 1 blank
    static func rollCombat(dice: Int, forMonster: Bool = false) -> [CombatDieResult] {
        (0..<dice).map { _ in
            let roll = Int.random(in: 1...6)
            switch roll {
            case 1...3:
                return .skull
            case 4...5:
                return forMonster ? .blackShield : .whiteShield
            default:
                return .blank
            }
        }
    }
}
