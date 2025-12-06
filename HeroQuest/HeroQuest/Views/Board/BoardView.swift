import SwiftUI

struct BoardView: View {
    @Bindable var viewModel: GameViewModel

    @State private var zoomScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero

    var body: some View {
        GeometryReader { geometry in
            let tileSize = calculateTileSize(for: geometry.size)

            ScrollView([.horizontal, .vertical], showsIndicators: false) {
                ZStack {
                    // Layer 1: Tiles
                    TileGridView(
                        board: viewModel.gameState.board,
                        tileSize: tileSize
                    )

                    // Layer 2: Valid move highlights
                    ValidMovesOverlay(
                        positions: viewModel.gameState.validMovePositions,
                        tileSize: tileSize
                    )

                    // Layer 3: Monsters
                    ForEach(viewModel.gameState.monsters) { monster in
                        if monster.isAlive, let pos = monster.position {
                            EntitySpriteView(
                                name: monster.name,
                                color: .red,
                                position: pos,
                                tileSize: tileSize
                            )
                        }
                    }

                    // Layer 4: Hero
                    if let hero = viewModel.gameState.hero,
                       let pos = hero.position {
                        EntitySpriteView(
                            name: hero.characterClass.displayName,
                            color: heroColor(for: hero.characterClass),
                            position: pos,
                            tileSize: tileSize
                        )
                    }

                    // Layer 5: Touch interaction
                    BoardInteractionLayer(
                        viewModel: viewModel,
                        tileSize: tileSize
                    )
                }
                .frame(
                    width: tileSize * CGFloat(viewModel.gameState.board.width),
                    height: tileSize * CGFloat(viewModel.gameState.board.height)
                )
            }
            .background(Color.black)
        }
    }

    private func calculateTileSize(for size: CGSize) -> CGFloat {
        // Size tiles to fit board width on screen
        let widthBased = size.width / CGFloat(viewModel.gameState.board.width)
        return max(widthBased, 20) * zoomScale
    }

    private func heroColor(for charClass: CharacterClass) -> Color {
        switch charClass {
        case .barbarian: return .orange
        case .wizard: return .purple
        }
    }
}

#Preview {
    let vm = GameViewModel()
    vm.startNewGame(characterClass: .barbarian, heroName: "Test")
    return BoardView(viewModel: vm)
}
