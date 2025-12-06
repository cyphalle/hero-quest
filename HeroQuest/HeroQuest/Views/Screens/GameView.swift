import SwiftUI

struct GameView: View {
    @Bindable var viewModel: GameViewModel
    let onGameEnd: (Bool) -> Void

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                Color.black.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Top HUD - character status
                    if let hero = viewModel.gameState.hero {
                        CharacterStatusView(character: hero)
                            .frame(height: 80)
                    }

                    // Turn indicator
                    TurnIndicatorView(phase: viewModel.gameState.currentPhase)
                        .padding(.vertical, 4)

                    // Main game board
                    BoardView(viewModel: viewModel)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                    // Message log
                    MessageLogView(messages: viewModel.gameState.combatLog)
                        .frame(height: 80)

                    // Action bar
                    ActionBarView(viewModel: viewModel)
                        .frame(height: 70)
                        .padding(.bottom, 8)
                }

                // Combat result overlay
                if viewModel.gameState.showingCombatResult,
                   let result = viewModel.gameState.lastCombatResult {
                    CombatResultOverlay(result: result)
                }
            }
        }
        .navigationBarHidden(true)
        .onChange(of: viewModel.gameState.currentPhase) { _, newPhase in
            if case .gameEnded(let won) = newPhase {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    onGameEnd(won)
                }
            }
        }
    }
}

struct TurnIndicatorView: View {
    let phase: GamePhase

    var body: some View {
        HStack {
            Circle()
                .fill(indicatorColor)
                .frame(width: 12, height: 12)

            Text(phaseText)
                .font(.headline)
                .foregroundColor(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .background(Color.black.opacity(0.6))
        .cornerRadius(20)
    }

    var indicatorColor: Color {
        switch phase {
        case .playerTurn, .playerMoving, .playerAttacking:
            return .green
        case .aiTurn:
            return .red
        case .gameEnded(let won):
            return won ? .yellow : .red
        }
    }

    var phaseText: String {
        switch phase {
        case .playerTurn:
            return "Your Turn"
        case .playerMoving:
            return "Moving..."
        case .playerAttacking:
            return "Attacking..."
        case .aiTurn:
            return "Evil Wizard's Turn"
        case .gameEnded(let won):
            return won ? "Victory!" : "Defeat!"
        }
    }
}

#Preview {
    let vm = GameViewModel()
    vm.startNewGame(characterClass: .barbarian, heroName: "Test Hero")
    return GameView(viewModel: vm) { _ in }
}
