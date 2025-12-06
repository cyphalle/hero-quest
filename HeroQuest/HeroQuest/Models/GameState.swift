import Foundation
import Observation

enum GamePhase: Equatable {
    case playerTurn
    case playerMoving
    case playerAttacking
    case aiTurn
    case gameEnded(won: Bool)
}

enum PlayerAction {
    case move
    case attack
    case openDoor
}

struct CombatEvent: Identifiable {
    let id = UUID()
    let message: String
    let timestamp = Date()
}

@Observable
final class GameState {
    // Board
    var board: Board

    // Characters
    var hero: Character?
    var monsters: [Monster] = []

    // Quest
    var quest: Quest = .training

    // Turn state
    var currentPhase: GamePhase = .playerTurn
    var movementRoll: Int = 0
    var movementUsed: Int = 0
    var hasActedThisTurn: Bool = false
    var selectedAction: PlayerAction? = nil

    // UI state
    var validMovePositions: Set<Position> = []
    var combatLog: [CombatEvent] = []
    var lastCombatResult: CombatResult? = nil
    var showingCombatResult: Bool = false

    var movementRemaining: Int {
        max(0, movementRoll - movementUsed)
    }

    var aliveMonsters: [Monster] {
        monsters.filter { $0.isAlive }
    }

    var isVictory: Bool {
        quest.isCompleted(monsters: monsters, hero: hero, stairsPosition: board.stairsPosition)
    }

    var isDefeat: Bool {
        guard let hero = hero else { return false }
        return !hero.isAlive
    }

    init() {
        self.board = Board()
    }

    func addCombatLog(_ message: String) {
        combatLog.insert(CombatEvent(message: message), at: 0)
        // Keep only last 50 messages
        if combatLog.count > 50 {
            combatLog.removeLast()
        }
    }

    func startNewTurn() {
        movementRoll = Dice.rollMovement(dice: hero?.movementDice ?? 2)
        movementUsed = 0
        hasActedThisTurn = false
        selectedAction = nil
        validMovePositions = []
        currentPhase = .playerTurn
        addCombatLog("Your turn! Movement roll: \(movementRoll)")
    }
}
