import Foundation

struct Quest {
    let name: String
    let description: String
    let reward: Int

    /// Check if quest victory conditions are met
    func isCompleted(monsters: [Monster], hero: Character?, stairsPosition: Position?) -> Bool {
        // All monsters must be dead
        let allMonstersDead = monsters.allSatisfy { !$0.isAlive }
        guard allMonstersDead else { return false }

        // Hero must be alive and at stairs
        guard let hero = hero,
              hero.isAlive,
              let heroPos = hero.position,
              let stairs = stairsPosition else {
            return false
        }

        return heroPos == stairs
    }

    static let training = Quest(
        name: "L'Epreuve (The Trial)",
        description: """
        Mentor has summoned you for your first trial.
        You must explore the fortress, defeat the monsters within,
        and return alive to the stairs.

        Objective: Explore all rooms, eliminate all monsters, and return to the stairs.
        """,
        reward: 50
    )
}
