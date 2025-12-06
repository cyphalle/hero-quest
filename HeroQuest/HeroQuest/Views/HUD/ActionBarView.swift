import SwiftUI

struct ActionBarView: View {
    @Bindable var viewModel: GameViewModel

    var body: some View {
        HStack(spacing: 12) {
            // Move button
            ActionButton(
                icon: "figure.walk",
                label: "Move",
                badge: "\(viewModel.gameState.movementRemaining)",
                isSelected: viewModel.gameState.selectedAction == .move,
                isEnabled: viewModel.canMove
            ) {
                if viewModel.gameState.selectedAction == .move {
                    viewModel.clearAction()
                } else {
                    viewModel.selectMoveAction()
                }
            }

            // Attack button
            ActionButton(
                icon: "bolt.fill",
                label: "Attack",
                badge: nil,
                isSelected: viewModel.gameState.selectedAction == .attack,
                isEnabled: viewModel.canAttack
            ) {
                if viewModel.gameState.selectedAction == .attack {
                    viewModel.clearAction()
                } else {
                    viewModel.selectAttackAction()
                    // Auto-attack if only one adjacent monster
                    let adjacentMonsters = viewModel.getAdjacentMonsters()
                    if adjacentMonsters.count == 1 {
                        Task {
                            await viewModel.attackMonster(adjacentMonsters[0])
                        }
                    }
                }
            }

            // Open Door button
            ActionButton(
                icon: "door.left.hand.open",
                label: "Door",
                badge: nil,
                isSelected: viewModel.gameState.selectedAction == .openDoor,
                isEnabled: viewModel.canOpenDoor
            ) {
                viewModel.openAdjacentDoor()
            }

            Spacer()

            // End Turn button
            Button {
                Task {
                    await viewModel.endPlayerTurn()
                }
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                    Text("End Turn")
                        .font(.caption)
                }
                .frame(width: 70, height: 50)
                .foregroundColor(.white)
                .background(Color.orange.opacity(0.8))
                .cornerRadius(8)
            }
            .disabled(viewModel.gameState.currentPhase != .playerTurn)
        }
        .padding(.horizontal)
    }
}

struct ActionButton: View {
    let icon: String
    let label: String
    let badge: String?
    let isSelected: Bool
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: icon)
                        .font(.title2)

                    if let badge = badge {
                        Text(badge)
                            .font(.caption2.bold())
                            .foregroundColor(.white)
                            .padding(4)
                            .background(Circle().fill(Color.blue))
                            .offset(x: 8, y: -8)
                    }
                }

                Text(label)
                    .font(.caption)
            }
            .frame(width: 60, height: 50)
            .foregroundColor(isEnabled ? .white : .gray)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.blue : Color.gray.opacity(0.3))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.5)
    }
}

#Preview {
    let vm = GameViewModel()
    vm.startNewGame(characterClass: .barbarian, heroName: "Test")
    return ActionBarView(viewModel: vm)
        .background(Color.black)
}
