import SwiftUI

struct MessageLogView: View {
    let messages: [CombatEvent]

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 4) {
                ForEach(messages) { event in
                    Text(event.message)
                        .font(.caption)
                        .foregroundColor(messageColor(for: event.message))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color.black.opacity(0.7))
    }

    private func messageColor(for message: String) -> Color {
        if message.contains("slain") || message.contains("fallen") {
            return .red
        } else if message.contains("Blocked") {
            return .cyan
        } else if message.contains("damage") {
            return .orange
        } else if message.contains("Evil Wizard") {
            return .red.opacity(0.8)
        } else if message.contains("Your turn") {
            return .green
        } else {
            return .gray
        }
    }
}

#Preview {
    let events = [
        CombatEvent(message: "Your turn! Movement roll: 7"),
        CombatEvent(message: "Barbarian attacks Goblin! 2 skull(s) vs 1 shield(s). 1 damage! Goblin slain!"),
        CombatEvent(message: "--- Evil Wizard's Turn ---"),
        CombatEvent(message: "Orc attacks Barbarian! 1 skull(s) vs 2 shield(s). Blocked!")
    ]
    return MessageLogView(messages: events)
        .frame(height: 100)
}
