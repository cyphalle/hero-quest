import Foundation

struct Room: Identifiable {
    let id: Int
    let tiles: Set<Position>
    var treasureSearched: Bool = false

    func contains(_ position: Position) -> Bool {
        tiles.contains(position)
    }
}
