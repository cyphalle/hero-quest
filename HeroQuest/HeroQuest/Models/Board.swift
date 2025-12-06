import Foundation
import Observation

@Observable
final class Board {
    let width: Int = 26
    let height: Int = 20

    private(set) var grid: [Position: TileType] = [:]
    private(set) var doors: [Position: Door] = [:]
    private(set) var rooms: [Room] = []
    var stairsPosition: Position?

    init() {
        // Initialize with walls
        for x in 0..<width {
            for y in 0..<height {
                grid[Position(x: x, y: y)] = .wall
            }
        }
    }

    func tile(at position: Position) -> TileType? {
        grid[position]
    }

    func setTile(_ type: TileType, at position: Position) {
        guard isValidPosition(position) else { return }
        grid[position] = type
    }

    func isValidPosition(_ position: Position) -> Bool {
        position.x >= 0 && position.x < width &&
        position.y >= 0 && position.y < height
    }

    func isWalkable(_ position: Position) -> Bool {
        guard let tile = grid[position] else { return false }
        return tile.isWalkable
    }

    func openDoor(at position: Position) -> Bool {
        guard var door = doors[position], !door.isOpen else { return false }
        door.open()
        doors[position] = door
        grid[position] = .doorOpen
        return true
    }

    func addDoor(at position: Position, isSecret: Bool = false) {
        let door = Door(position: position, isSecret: isSecret)
        doors[position] = door
        grid[position] = .doorClosed
    }

    @discardableResult
    func addRoom(tiles: Set<Position>) -> Room {
        let room = Room(id: rooms.count, tiles: tiles)
        rooms.append(room)
        for tile in tiles {
            setTile(.room, at: tile)
        }
        return room
    }

    func room(at position: Position) -> Room? {
        rooms.first { $0.contains(position) }
    }

    func adjacentDoor(to position: Position) -> Position? {
        for adjacent in position.adjacentPositions {
            if let door = doors[adjacent], !door.isOpen {
                return adjacent
            }
        }
        return nil
    }
}
