import Foundation

struct Position: Hashable, Codable, Equatable {
    let x: Int
    let y: Int

    func distance(to other: Position) -> Int {
        abs(x - other.x) + abs(y - other.y)
    }

    func isAdjacent(to other: Position) -> Bool {
        let dx = abs(x - other.x)
        let dy = abs(y - other.y)
        return (dx == 1 && dy == 0) || (dx == 0 && dy == 1)
    }

    var adjacentPositions: [Position] {
        [
            Position(x: x + 1, y: y),
            Position(x: x - 1, y: y),
            Position(x: x, y: y + 1),
            Position(x: x, y: y - 1)
        ]
    }
}
