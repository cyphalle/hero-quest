import Foundation

struct PathfindingService {
    /// Find the shortest path between two positions using BFS
    /// Returns nil if no path exists
    func findPath(
        from start: Position,
        to end: Position,
        board: Board,
        occupiedPositions: Set<Position>
    ) -> [Position]? {
        guard board.isWalkable(end) else { return nil }
        guard !occupiedPositions.contains(end) else { return nil }

        if start == end { return [start] }

        var queue: [(position: Position, path: [Position])] = [(start, [start])]
        var visited: Set<Position> = [start]

        while !queue.isEmpty {
            let (current, path) = queue.removeFirst()

            for next in current.adjacentPositions {
                guard !visited.contains(next) else { continue }
                guard board.isWalkable(next) else { continue }

                // Allow end position even if occupied (for attack targeting)
                if next != end && occupiedPositions.contains(next) {
                    continue
                }

                let newPath = path + [next]

                if next == end {
                    return newPath
                }

                visited.insert(next)
                queue.append((next, newPath))
            }
        }

        return nil
    }

    /// Get all positions reachable within a given movement range
    func getReachablePositions(
        from start: Position,
        maxDistance: Int,
        board: Board,
        occupiedPositions: Set<Position>
    ) -> Set<Position> {
        var reachable: Set<Position> = []
        var queue: [(position: Position, distance: Int)] = [(start, 0)]
        var visited: Set<Position> = [start]

        while !queue.isEmpty {
            let (current, distance) = queue.removeFirst()

            if distance <= maxDistance && current != start {
                reachable.insert(current)
            }

            if distance >= maxDistance { continue }

            for next in current.adjacentPositions {
                guard !visited.contains(next) else { continue }
                guard board.isWalkable(next) else { continue }
                guard !occupiedPositions.contains(next) else { continue }

                visited.insert(next)
                queue.append((next, distance + 1))
            }
        }

        return reachable
    }
}
