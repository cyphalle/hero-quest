import SwiftUI

struct CharacterStatusView: View {
    let character: Character

    var body: some View {
        HStack(spacing: 16) {
            // Character icon
            ZStack {
                Circle()
                    .fill(characterColor)
                    .frame(width: 50, height: 50)

                Text(String(character.characterClass.displayName.prefix(1)))
                    .font(.title2.bold())
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 6) {
                // Name and class
                Text(character.name)
                    .font(.headline)
                    .foregroundColor(.white)

                // HP Bar
                HStack(spacing: 8) {
                    HPBarView(
                        current: character.bodyPoints,
                        max: character.maxBodyPoints
                    )

                    Text("\(character.bodyPoints)/\(character.maxBodyPoints)")
                        .font(.caption.monospacedDigit())
                        .foregroundColor(.white)
                }
            }

            Spacer()

            // Stats
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: "bolt.fill")
                        .foregroundColor(.orange)
                    Text("\(character.attackDice)")
                        .foregroundColor(.white)
                }

                HStack(spacing: 4) {
                    Image(systemName: "shield.fill")
                        .foregroundColor(.blue)
                    Text("\(character.defenseDice)")
                        .foregroundColor(.white)
                }
            }
            .font(.caption)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.7))
    }

    var characterColor: Color {
        switch character.characterClass {
        case .barbarian: return .orange
        case .wizard: return .purple
        }
    }
}

struct HPBarView: View {
    let current: Int
    let max: Int

    var percentage: CGFloat {
        CGFloat(current) / CGFloat(max)
    }

    var barColor: Color {
        if percentage > 0.5 {
            return .green
        } else if percentage > 0.25 {
            return .yellow
        } else {
            return .red
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Background
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))

                // Health bar
                RoundedRectangle(cornerRadius: 4)
                    .fill(barColor)
                    .frame(width: geo.size.width * percentage)
            }
        }
        .frame(width: 100, height: 12)
    }
}

#Preview {
    let hero = Character(name: "Conan", characterClass: .barbarian)
    hero.takeDamage(3)
    return CharacterStatusView(character: hero)
        .background(Color.gray)
}
