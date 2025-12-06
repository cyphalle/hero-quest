import SwiftUI

struct CombatResultOverlay: View {
    let result: CombatResult

    @State private var showResult = false

    var body: some View {
        ZStack {
            // Dim background
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture { }

            // Combat result card
            VStack(spacing: 16) {
                Text("COMBAT")
                    .font(.headline)
                    .foregroundColor(.orange)

                // Attack dice
                VStack(spacing: 8) {
                    Text("Attack")
                        .font(.caption)
                        .foregroundColor(.gray)

                    HStack(spacing: 8) {
                        ForEach(0..<result.attackRolls.count, id: \.self) { i in
                            DieResultView(result: result.attackRolls[i])
                        }
                    }

                    Text("\(result.skulls) skull\(result.skulls == 1 ? "" : "s")")
                        .font(.caption.bold())
                        .foregroundColor(.red)
                }

                Divider()
                    .background(Color.gray)

                // Defense dice
                VStack(spacing: 8) {
                    Text("Defense")
                        .font(.caption)
                        .foregroundColor(.gray)

                    HStack(spacing: 8) {
                        ForEach(0..<result.defenseRolls.count, id: \.self) { i in
                            DieResultView(result: result.defenseRolls[i])
                        }
                    }

                    Text("\(result.shields) shield\(result.shields == 1 ? "" : "s")")
                        .font(.caption.bold())
                        .foregroundColor(.blue)
                }

                Divider()
                    .background(Color.gray)

                // Result
                if showResult {
                    if result.damage > 0 {
                        VStack(spacing: 4) {
                            Text("\(result.damage) DAMAGE!")
                                .font(.title2.bold())
                                .foregroundColor(.red)

                            if result.defenderKilled {
                                Text("SLAIN!")
                                    .font(.headline)
                                    .foregroundColor(.orange)
                            }
                        }
                        .transition(.scale.combined(with: .opacity))
                    } else {
                        Text("BLOCKED!")
                            .font(.title2.bold())
                            .foregroundColor(.cyan)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(red: 0.15, green: 0.12, blue: 0.1))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.orange.opacity(0.5), lineWidth: 2)
            )
            .scaleEffect(showResult ? 1 : 0.9)
            .animation(.spring(response: 0.3), value: showResult)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation {
                    showResult = true
                }
            }
        }
    }
}

struct DieResultView: View {
    let result: CombatDieResult

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.white)
                .frame(width: 36, height: 36)

            switch result {
            case .skull:
                Image(systemName: "xmark")
                    .font(.title3.bold())
                    .foregroundColor(.red)

            case .whiteShield:
                Image(systemName: "shield.fill")
                    .font(.title3)
                    .foregroundColor(.blue)

            case .blackShield:
                Image(systemName: "shield.fill")
                    .font(.title3)
                    .foregroundColor(.black)

            case .blank:
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 8, height: 8)
            }
        }
        .shadow(color: .black.opacity(0.2), radius: 1, x: 1, y: 1)
    }
}

#Preview {
    let result = CombatResult(
        attackRolls: [.skull, .skull, .blank],
        defenseRolls: [.whiteShield, .blank],
        skulls: 2,
        shields: 1,
        damage: 1,
        defenderKilled: true
    )
    return CombatResultOverlay(result: result)
}
