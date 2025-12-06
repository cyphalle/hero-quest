import Foundation

struct QuestFactory {
    /// Create the training quest board layout
    /// Based on quest.py create_training_quest()
    static func setupTrainingQuest(board: Board) -> [Monster] {
        var monsters: [Monster] = []

        // Create starting room (5x5) with stairs
        var startTiles: Set<Position> = []
        for x in 2...6 {
            for y in 2...6 {
                startTiles.insert(Position(x: x, y: y))
            }
        }
        board.addRoom(tiles: startTiles)

        // Place stairs in starting room
        board.stairsPosition = Position(x: 4, y: 4)
        board.setTile(.stairs, at: Position(x: 4, y: 4))

        // Create a passage from start room to room 2
        for y in 7...9 {
            board.setTile(.passage, at: Position(x: 4, y: y))
        }

        // Add door between start room and passage
        board.addDoor(at: Position(x: 4, y: 7))

        // Create second room (6x4)
        var room2Tiles: Set<Position> = []
        for x in 2...7 {
            for y in 10...13 {
                room2Tiles.insert(Position(x: x, y: y))
            }
        }
        board.addRoom(tiles: room2Tiles)

        // Add door to second room
        board.addDoor(at: Position(x: 4, y: 10))

        // Create passage to third room
        for x in 8...10 {
            board.setTile(.passage, at: Position(x: x, y: 12))
        }
        board.addDoor(at: Position(x: 8, y: 12))

        // Create third room (4x4)
        var room3Tiles: Set<Position> = []
        for x in 11...14 {
            for y in 10...13 {
                room3Tiles.insert(Position(x: x, y: y))
            }
        }
        board.addRoom(tiles: room3Tiles)

        board.addDoor(at: Position(x: 11, y: 12))

        // Place monsters in room 2
        let goblin1 = Monster(type: .goblin, position: Position(x: 3, y: 11))
        monsters.append(goblin1)

        let goblin2 = Monster(type: .goblin, position: Position(x: 6, y: 11))
        monsters.append(goblin2)

        // Place monsters in room 3
        let orc = Monster(type: .orc, position: Position(x: 12, y: 11))
        monsters.append(orc)

        let skeleton = Monster(type: .skeleton, position: Position(x: 13, y: 12))
        monsters.append(skeleton)

        return monsters
    }
}
