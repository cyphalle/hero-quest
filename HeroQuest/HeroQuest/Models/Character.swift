import Foundation
import Observation

@Observable
final class Character: Identifiable {
    let id: UUID
    var name: String
    let characterClass: CharacterClass

    var bodyPoints: Int
    let maxBodyPoints: Int
    var mindPoints: Int
    let maxMindPoints: Int

    let attackDice: Int
    let defenseDice: Int
    let movementDice: Int

    var position: Position?
    var gold: Int = 0
    var equipment: [String] = []

    var isAlive: Bool { bodyPoints > 0 }

    init(name: String, characterClass: CharacterClass) {
        self.id = UUID()
        self.name = name
        self.characterClass = characterClass

        let stats = characterClass.stats
        self.bodyPoints = stats.bodyPoints
        self.maxBodyPoints = stats.bodyPoints
        self.mindPoints = stats.mindPoints
        self.maxMindPoints = stats.mindPoints
        self.attackDice = stats.attackDice
        self.defenseDice = stats.defenseDice
        self.movementDice = stats.movementDice
    }

    func takeDamage(_ amount: Int) {
        bodyPoints = max(0, bodyPoints - amount)
    }

    func heal(_ amount: Int) {
        bodyPoints = min(maxBodyPoints, bodyPoints + amount)
    }
}
