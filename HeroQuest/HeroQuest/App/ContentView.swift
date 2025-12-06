import SwiftUI

enum GameRoute: Hashable {
    case characterSelect
    case game
    case victory(won: Bool)
}

struct ContentView: View {
    @State private var navigationPath = NavigationPath()
    @State private var gameViewModel: GameViewModel?

    var body: some View {
        NavigationStack(path: $navigationPath) {
            MainMenuView(onNewGame: {
                navigationPath.append(GameRoute.characterSelect)
            })
            .navigationDestination(for: GameRoute.self) { route in
                switch route {
                case .characterSelect:
                    CharacterSelectView { selectedClass, name in
                        let vm = GameViewModel()
                        vm.startNewGame(characterClass: selectedClass, heroName: name)
                        gameViewModel = vm
                        navigationPath.append(GameRoute.game)
                    }
                case .game:
                    if let vm = gameViewModel {
                        GameView(viewModel: vm) { won in
                            navigationPath.removeLast(navigationPath.count)
                            navigationPath.append(GameRoute.victory(won: won))
                        }
                    }
                case .victory(let won):
                    VictoryView(didWin: won) {
                        navigationPath.removeLast(navigationPath.count)
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
