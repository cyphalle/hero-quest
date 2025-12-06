import Foundation
import Observation

@Observable
final class GameViewModel {
    private(set) var gameState: GameState

    private let pathfinding = PathfindingService()
    private let combatService = CombatService()
    private let monsterAI = MonsterAI()

    init() {
        self.gameState = GameState()
    }

    // MARK: - Game Setup

    func startNewGame(characterClass: CharacterClass, heroName: String) {
        gameState = GameState()

        // Create hero
        let hero = Character(name: heroName, characterClass: characterClass)
        gameState.hero = hero

        // Setup board with training quest
        let monsters = QuestFactory.setupTrainingQuest(board: gameState.board)
        gameState.monsters = monsters

        // Place hero at stairs
        if let stairs = gameState.board.stairsPosition {
            hero.position = stairs
        }

        // Start first turn
        gameState.startNewTurn()
    }

    // MARK: - Player Actions

    func selectMoveAction() {
        gameState.selectedAction = .move
        calculateValidMoves()
    }

    func selectAttackAction() {
        gameState.selectedAction = .attack
        gameState.validMovePositions = []
    }

    func selectOpenDoorAction() {
        gameState.selectedAction = .openDoor
        gameState.validMovePositions = []
    }

    func clearAction() {
        gameState.selectedAction = nil
        gameState.validMovePositions = []
    }

    private func calculateValidMoves() {
        guard let heroPos = gameState.hero?.position else {
            gameState.validMovePositions = []
            return
        }

        let occupied = Set(gameState.aliveMonsters.compactMap { $0.position })

        gameState.validMovePositions = pathfinding.getReachablePositions(
            from: heroPos,
            maxDistance: gameState.movementRemaining,
            board: gameState.board,
            occupiedPositions: occupied
        )
    }

    // MARK: - Movement

    func moveHero(to position: Position) async {
        guard let hero = gameState.hero,
              let heroPos = hero.position,
              gameState.validMovePositions.contains(position) else {
            return
        }

        gameState.currentPhase = .playerMoving

        let occupied = Set(gameState.aliveMonsters.compactMap { $0.position })
        guard let path = pathfinding.findPath(
            from: heroPos,
            to: position,
            board: gameState.board,
            occupiedPositions: occupied
        ) else {
            gameState.currentPhase = .playerTurn
            return
        }

        // Animate movement step by step
        for (index, pos) in path.enumerated() {
            if index == 0 { continue } // Skip starting position
            hero.position = pos
            try? await Task.sleep(for: .milliseconds(150))
        }

        // Update movement used
        gameState.movementUsed += path.count - 1
        gameState.addCombatLog("\(hero.name) moves to (\(position.x), \(position.y))")

        // Recalculate valid moves
        calculateValidMoves()

        gameState.currentPhase = .playerTurn
    }

    // MARK: - Combat

    func getAdjacentMonsters() -> [Monster] {
        guard let heroPos = gameState.hero?.position else { return [] }
        return gameState.aliveMonsters.filter { monster in
            guard let monsterPos = monster.position else { return false }
            return heroPos.isAdjacent(to: monsterPos)
        }
    }

    func attackMonster(_ monster: Monster) async {
        guard let hero = gameState.hero else { return }

        gameState.currentPhase = .playerAttacking
        gameState.showingCombatResult = true

        // Perform combat
        let result = combatService.heroAttacksMonster(hero: hero, monster: monster)
        gameState.lastCombatResult = result

        // Log result
        var message = "\(hero.name) attacks \(monster.name)! "
        message += "\(result.skulls) skull(s) vs \(result.shields) shield(s). "
        if result.damage > 0 {
            message += "\(result.damage) damage!"
            if result.defenderKilled {
                message += " \(monster.name) slain!"
            }
        } else {
            message += "Blocked!"
        }
        gameState.addCombatLog(message)

        // Wait for player to see result
        try? await Task.sleep(for: .seconds(1.5))

        gameState.showingCombatResult = false
        gameState.hasActedThisTurn = true
        gameState.selectedAction = nil
        gameState.currentPhase = .playerTurn
    }

    // MARK: - Doors

    func openDoor(at position: Position) {
        if gameState.board.openDoor(at: position) {
            gameState.addCombatLog("Door opened at (\(position.x), \(position.y))")
        }
        gameState.selectedAction = nil
    }

    func openAdjacentDoor() {
        guard let heroPos = gameState.hero?.position,
              let doorPos = gameState.board.adjacentDoor(to: heroPos) else {
            return
        }
        openDoor(at: doorPos)
    }

    // MARK: - Turn Management

    func endPlayerTurn() async {
        gameState.selectedAction = nil
        gameState.validMovePositions = []

        // Check victory before AI turn
        if gameState.isVictory {
            gameState.currentPhase = .gameEnded(won: true)
            return
        }

        // Execute AI turn
        await executeAITurn()

        // Check defeat after AI turn
        if gameState.isDefeat {
            gameState.currentPhase = .gameEnded(won: false)
            return
        }

        // Start new player turn
        gameState.startNewTurn()
    }

    private func executeAITurn() async {
        gameState.currentPhase = .aiTurn
        gameState.addCombatLog("--- Evil Wizard's Turn ---")

        guard let hero = gameState.hero else { return }

        for monster in gameState.aliveMonsters {
            let action = monsterAI.decideAction(
                for: monster,
                hero: hero,
                board: gameState.board,
                allMonsters: gameState.monsters
            )

            switch action {
            case .wait:
                break

            case .move(let path):
                await animateMonsterMove(monster, along: path)

            case .attack(let target):
                await animateMonsterAttack(monster, target: target)

            case .moveAndAttack(let path, let target):
                await animateMonsterMove(monster, along: path)
                await animateMonsterAttack(monster, target: target)
            }

            // Brief pause between monster actions
            try? await Task.sleep(for: .milliseconds(300))

            // Check if hero died
            if !hero.isAlive {
                break
            }
        }
    }

    private func animateMonsterMove(_ monster: Monster, along path: [Position]) async {
        for (index, pos) in path.enumerated() {
            if index == 0 { continue }
            monster.position = pos
            try? await Task.sleep(for: .milliseconds(200))
        }

        if let finalPos = path.last {
            gameState.addCombatLog("\(monster.name) moves to (\(finalPos.x), \(finalPos.y))")
        }
    }

    private func animateMonsterAttack(_ monster: Monster, target: Character) async {
        gameState.showingCombatResult = true

        let result = combatService.monsterAttacksHero(monster: monster, hero: target)
        gameState.lastCombatResult = result

        var message = "\(monster.name) attacks \(target.name)! "
        message += "\(result.skulls) skull(s) vs \(result.shields) shield(s). "
        if result.damage > 0 {
            message += "\(result.damage) damage!"
            if result.defenderKilled {
                message += " \(target.name) has fallen!"
            }
        } else {
            message += "Blocked!"
        }
        gameState.addCombatLog(message)

        try? await Task.sleep(for: .seconds(1.5))
        gameState.showingCombatResult = false
    }

    // MARK: - Helpers

    var canMove: Bool {
        gameState.movementRemaining > 0 && gameState.currentPhase == .playerTurn
    }

    var canAttack: Bool {
        !gameState.hasActedThisTurn &&
        gameState.currentPhase == .playerTurn &&
        !getAdjacentMonsters().isEmpty
    }

    var canOpenDoor: Bool {
        guard let heroPos = gameState.hero?.position else { return false }
        return gameState.board.adjacentDoor(to: heroPos) != nil &&
               gameState.currentPhase == .playerTurn
    }
}
