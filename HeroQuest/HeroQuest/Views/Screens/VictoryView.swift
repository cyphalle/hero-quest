import SwiftUI

struct VictoryView: View {
    let didWin: Bool
    let onMainMenu: () -> Void

    var body: some View {
        ZStack {
            // Background
            (didWin ? Color(red: 0.1, green: 0.15, blue: 0.1) : Color(red: 0.15, green: 0.05, blue: 0.05))
                .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                // Result icon
                ZStack {
                    Circle()
                        .fill(didWin ? Color.yellow.opacity(0.2) : Color.red.opacity(0.2))
                        .frame(width: 150, height: 150)

                    Image(systemName: didWin ? "crown.fill" : "xmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(didWin ? .yellow : .red)
                }

                // Title
                Text(didWin ? "VICTORY!" : "DEFEAT")
                    .font(.system(size: 48, weight: .bold, design: .serif))
                    .foregroundColor(didWin ? .yellow : .red)

                // Message
                Text(didWin ?
                    "You have completed the quest!\nThe darkness retreats... for now." :
                    "The evil wizard has triumphed.\nYour quest ends here."
                )
                .font(.title3)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

                if didWin {
                    // Reward
                    HStack {
                        Image(systemName: "bitcoinsign.circle.fill")
                            .foregroundColor(.yellow)
                        Text("50 Gold Earned")
                            .foregroundColor(.white)
                    }
                    .font(.title2)
                    .padding()
                    .background(Color.black.opacity(0.3))
                    .cornerRadius(8)
                }

                Spacer()

                // Return button
                Button(action: onMainMenu) {
                    Text("RETURN TO MENU")
                        .font(.system(size: 20, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                        .frame(width: 250, height: 55)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.gray.opacity(0.4))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray, lineWidth: 2)
                        )
                }
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview("Victory") {
    VictoryView(didWin: true, onMainMenu: {})
}

#Preview("Defeat") {
    VictoryView(didWin: false, onMainMenu: {})
}
