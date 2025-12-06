import SwiftUI

struct EntitySpriteView: View {
    let name: String
    let color: Color
    let position: Position
    let tileSize: CGFloat

    @State private var animationOffset: CGFloat = 0

    var body: some View {
        ZStack {
            // Shadow
            Circle()
                .fill(Color.black.opacity(0.3))
                .frame(width: tileSize * 0.7, height: tileSize * 0.3)
                .offset(y: tileSize * 0.25)

            // Entity circle
            Circle()
                .fill(
                    RadialGradient(
                        colors: [color, color.opacity(0.7)],
                        center: .center,
                        startRadius: 0,
                        endRadius: tileSize * 0.4
                    )
                )
                .frame(width: tileSize * 0.7, height: tileSize * 0.7)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.5), lineWidth: 2)
                )
                .shadow(color: color.opacity(0.5), radius: 4)
                .offset(y: animationOffset)

            // Letter
            Text(String(name.prefix(1)))
                .font(.system(size: tileSize * 0.4, weight: .bold))
                .foregroundColor(.white)
                .shadow(color: .black, radius: 1)
                .offset(y: animationOffset)
        }
        .position(
            x: CGFloat(position.x) * tileSize + tileSize / 2,
            y: CGFloat(position.y) * tileSize + tileSize / 2
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                animationOffset = -3
            }
        }
    }
}

struct BoardInteractionLayer: View {
    @Bindable var viewModel: GameViewModel
    let tileSize: CGFloat

    var body: some View {
        Color.clear
            .contentShape(Rectangle())
            .onTapGesture { location in
                let x = Int(location.x / tileSize)
                let y = Int(location.y / tileSize)
                let tappedPosition = Position(x: x, y: y)
                handleTap(at: tappedPosition)
            }
    }

    private func handleTap(at position: Position) {
        switch viewModel.gameState.selectedAction {
        case .move:
            if viewModel.gameState.validMovePositions.contains(position) {
                Task {
                    await viewModel.moveHero(to: position)
                }
            }
        case .attack:
            if let monster = viewModel.gameState.monsters.first(where: {
                $0.position == position && $0.isAlive
            }) {
                Task {
                    await viewModel.attackMonster(monster)
                }
            }
        case .openDoor:
            viewModel.openDoor(at: position)
        case nil:
            // Check if tapped on valid move position
            if viewModel.canMove && viewModel.gameState.validMovePositions.contains(position) {
                Task {
                    await viewModel.moveHero(to: position)
                }
            }
        }
    }
}

#Preview {
    EntitySpriteView(
        name: "Barbarian",
        color: .orange,
        position: Position(x: 5, y: 5),
        tileSize: 40
    )
    .frame(width: 400, height: 400)
    .background(Color.gray)
}
