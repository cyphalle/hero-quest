import SwiftUI

struct TileGridView: View {
    let board: Board
    let tileSize: CGFloat

    var body: some View {
        Canvas { context, size in
            for x in 0..<board.width {
                for y in 0..<board.height {
                    let position = Position(x: x, y: y)
                    let tile = board.tile(at: position) ?? .wall

                    let rect = CGRect(
                        x: CGFloat(x) * tileSize,
                        y: CGFloat(y) * tileSize,
                        width: tileSize,
                        height: tileSize
                    )

                    // Draw tile background
                    context.fill(
                        Path(rect),
                        with: .color(tile.color)
                    )

                    // Draw grid lines
                    context.stroke(
                        Path(rect),
                        with: .color(.black.opacity(0.3)),
                        lineWidth: 0.5
                    )

                    // Draw special markers
                    if tile == .stairs {
                        drawStairs(context: context, in: rect)
                    } else if tile == .doorClosed {
                        drawDoor(context: context, in: rect, isOpen: false)
                    } else if tile == .doorOpen {
                        drawDoor(context: context, in: rect, isOpen: true)
                    }
                }
            }
        }
    }

    private func drawStairs(context: GraphicsContext, in rect: CGRect) {
        let stepHeight = rect.height / 4
        for i in 0..<4 {
            let stepRect = CGRect(
                x: rect.minX + CGFloat(i) * rect.width / 4,
                y: rect.minY + CGFloat(i) * stepHeight,
                width: rect.width - CGFloat(i) * rect.width / 4,
                height: stepHeight
            )
            context.fill(
                Path(stepRect),
                with: .color(Color(white: 0.4 + Double(i) * 0.1))
            )
        }
    }

    private func drawDoor(context: GraphicsContext, in rect: CGRect, isOpen: Bool) {
        let inset = rect.insetBy(dx: rect.width * 0.15, dy: rect.height * 0.1)

        if isOpen {
            // Open door - gap in the middle
            context.fill(
                Path(CGRect(x: inset.minX, y: inset.minY, width: inset.width * 0.3, height: inset.height)),
                with: .color(Color(red: 0.4, green: 0.25, blue: 0.1))
            )
            context.fill(
                Path(CGRect(x: inset.maxX - inset.width * 0.3, y: inset.minY, width: inset.width * 0.3, height: inset.height)),
                with: .color(Color(red: 0.4, green: 0.25, blue: 0.1))
            )
        } else {
            // Closed door - solid rectangle with lines
            context.fill(Path(inset), with: .color(Color(red: 0.5, green: 0.3, blue: 0.15)))
            // Draw wood grain lines
            for i in 1..<3 {
                let y = inset.minY + CGFloat(i) * inset.height / 3
                context.stroke(
                    Path { p in
                        p.move(to: CGPoint(x: inset.minX, y: y))
                        p.addLine(to: CGPoint(x: inset.maxX, y: y))
                    },
                    with: .color(.black.opacity(0.3)),
                    lineWidth: 1
                )
            }
        }
    }
}

struct ValidMovesOverlay: View {
    let positions: Set<Position>
    let tileSize: CGFloat

    var body: some View {
        ForEach(Array(positions), id: \.self) { position in
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.green.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.green, lineWidth: 2)
                )
                .frame(width: tileSize - 4, height: tileSize - 4)
                .position(
                    x: CGFloat(position.x) * tileSize + tileSize / 2,
                    y: CGFloat(position.y) * tileSize + tileSize / 2
                )
        }
    }
}
