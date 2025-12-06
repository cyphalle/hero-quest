import SwiftUI

struct CharacterSelectView: View {
    let onSelect: (CharacterClass, String) -> Void

    @State private var selectedClass: CharacterClass = .barbarian
    @State private var heroName: String = ""

    var body: some View {
        ZStack {
            // Background
            Color(red: 0.1, green: 0.08, blue: 0.12)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("Choose Your Hero")
                    .font(.system(size: 32, weight: .bold, design: .serif))
                    .foregroundColor(.orange)
                    .padding(.top, 20)

                // Character cards
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(CharacterClass.allCases, id: \.self) { charClass in
                            CharacterCard(
                                characterClass: charClass,
                                isSelected: selectedClass == charClass
                            ) {
                                selectedClass = charClass
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .frame(height: 280)

                // Selected character details
                VStack(spacing: 12) {
                    Text(selectedClass.displayName)
                        .font(.title2.bold())
                        .foregroundColor(.white)

                    Text(selectedClass.description)
                        .font(.body)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    // Stats
                    HStack(spacing: 24) {
                        StatBadge(label: "HP", value: "\(selectedClass.stats.bodyPoints)")
                        StatBadge(label: "ATK", value: "\(selectedClass.stats.attackDice)d")
                        StatBadge(label: "DEF", value: "\(selectedClass.stats.defenseDice)d")
                    }
                }
                .padding()
                .background(Color.black.opacity(0.3))
                .cornerRadius(12)
                .padding(.horizontal)

                // Name input
                VStack(alignment: .leading, spacing: 8) {
                    Text("Hero Name")
                        .font(.headline)
                        .foregroundColor(.gray)

                    TextField("Enter name", text: $heroName)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(8)
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 32)

                Spacer()

                // Start button
                Button {
                    let name = heroName.isEmpty ? selectedClass.displayName : heroName
                    onSelect(selectedClass, name)
                } label: {
                    Text("BEGIN QUEST")
                        .font(.system(size: 20, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.green.opacity(0.8))
                        )
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 32)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct CharacterCard: View {
    let characterClass: CharacterClass
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            // Character icon placeholder
            ZStack {
                Circle()
                    .fill(characterColor)
                    .frame(width: 80, height: 80)

                Text(characterClass.displayName.prefix(1))
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
            }

            Text(characterClass.displayName)
                .font(.headline)
                .foregroundColor(.white)

            // Quick stats
            VStack(spacing: 4) {
                Text("HP: \(characterClass.stats.bodyPoints)")
                Text("ATK: \(characterClass.stats.attackDice)")
            }
            .font(.caption)
            .foregroundColor(.gray)
        }
        .frame(width: 140, height: 240)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.4))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? Color.orange : Color.gray.opacity(0.3), lineWidth: isSelected ? 3 : 1)
        )
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3), value: isSelected)
        .onTapGesture(perform: onTap)
    }

    var characterColor: Color {
        switch characterClass {
        case .barbarian: return .red
        case .wizard: return .purple
        }
    }
}

struct StatBadge: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3.bold())
                .foregroundColor(.white)
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(width: 60)
    }
}

#Preview {
    CharacterSelectView { _, _ in }
}
