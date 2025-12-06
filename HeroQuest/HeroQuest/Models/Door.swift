import Foundation

struct Door: Identifiable {
    let id: UUID
    let position: Position
    var isOpen: Bool
    let isSecret: Bool

    init(position: Position, isSecret: Bool = false) {
        self.id = UUID()
        self.position = position
        self.isOpen = false
        self.isSecret = isSecret
    }

    mutating func open() {
        isOpen = true
    }
}
