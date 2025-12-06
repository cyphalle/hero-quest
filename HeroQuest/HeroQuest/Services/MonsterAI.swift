import Foundation

enum MonsterAction {
    case wait
    case move(path: [Position])
    case attack(target: Character)
    case moveAndAttack(path: [Position], target: Character)
}

struct MonsterAI {
    private let pathfinding = PathfindingService()

    /// Decide what action a monster should take
    func decideAction(
        for monster: Monster,
        hero: Character,
        board: Board,
        allMonsters: [Monster]
    ) -> MonsterAction {
        guard let monsterPos = monster.position,
              let heroPos = hero.position,
              hero.isAlive else {
            return .wait
        }

        // Check if hero is adjacent - attack immediately
        if monsterPos.isAdjacent(to: heroPos) {
            return .attack(target: hero)
        }

        // Get occupied positions (other monsters, but not the hero)
        var occupied = Set(allMonsters.compactMap { $0.position })
        occupied.remove(monsterPos) // Remove self

        // Find path to hero
        guard let fullPath = pathfinding.findPath(
            from: monsterPos,
            to: heroPos,
            board: board,
            occupiedPositions: occupied
        ) else {
            return .wait
        }

        // Determine how far the monster can move
        let maxMove = monster.movementSpeed

        // Get the path we can actually take (up to movement speed, but stop before hero)
        var movePath: [Position] = []
        for (index, pos) in fullPath.enumerated() {
            if index == 0 { continue } // Skip starting position
            if index > maxMove { break }
            if pos == heroPos { break } // Don't move onto hero
            if occupied.contains(pos) { break } // Don't move through others
            movePath.append(pos)
        }

        if movePath.isEmpty {
            return .wait
        }

        // Check if we'll be adjacent to hero after moving
        let finalPos = movePath.last!
        if finalPos.isAdjacent(to: heroPos) {
            return .moveAndAttack(path: [monsterPos] + movePath, target: hero)
        }

        return .move(path: [monsterPos] + movePath)
    }
}
