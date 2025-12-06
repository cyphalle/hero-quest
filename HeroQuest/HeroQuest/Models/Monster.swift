import Foundation
import Observation

struct MonsterType {
    let name: String
    let attackDice: Int
    let defenseDice: Int
    let bodyPoints: Int
    let movementSpeed: Int

    static let goblin = MonsterType(
        name: "Goblin",
        attackDice: 2,
        defenseDice: 1,
        bodyPoints: 1,
        movementSpeed: 10
    )

    static let orc = MonsterType(
        name: "Orc",
        attackDice: 2,
        defenseDice: 2,
        bodyPoints: 1,
        movementSpeed: 8
    )

    static let skeleton = MonsterType(
        name: "Skeleton",
        attackDice: 1,
        defenseDice: 1,
        bodyPoints: 1,
        movementSpeed: 8
    )
}

@Observable
final class Monster: Identifiable {
    let id: UUID
    let monsterType: MonsterType
    var position: Position?
    var bodyPoints: Int

    var isAlive: Bool { bodyPoints > 0 }
    var name: String { monsterType.name }
    var attackDice: Int { monsterType.attackDice }
    var defenseDice: Int { monsterType.defenseDice }
    var movementSpeed: Int { monsterType.movementSpeed }

    init(type: MonsterType, position: Position? = nil) {
        self.id = UUID()
        self.monsterType = type
        self.position = position
        self.bodyPoints = type.bodyPoints
    }

    func takeDamage(_ amount: Int) {
        bodyPoints = max(0, bodyPoints - amount)
    }
}
