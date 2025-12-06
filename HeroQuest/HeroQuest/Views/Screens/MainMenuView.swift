import SwiftUI

struct MainMenuView: View {
    let onNewGame: () -> Void

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.05, blue: 0.15),
                    Color(red: 0.2, green: 0.1, blue: 0.05)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                // Title
                VStack(spacing: 8) {
                    Text("HERO QUEST")
                        .font(.system(size: 48, weight: .bold, design: .serif))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.yellow, .orange],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: .black, radius: 4, x: 2, y: 2)

                    Text("Adventure in the Darkness")
                        .font(.system(size: 18, weight: .medium, design: .serif))
                        .foregroundColor(.gray)
                }

                Spacer()

                // New Game Button
                Button(action: onNewGame) {
                    Text("NEW GAME")
                        .font(.system(size: 22, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                        .frame(width: 220, height: 55)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(red: 0.6, green: 0.3, blue: 0.1))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.orange, lineWidth: 2)
                        )
                }
                .shadow(color: .black.opacity(0.5), radius: 4, x: 2, y: 2)

                Spacer()

                // Footer
                Text("A fan-made tribute to the classic board game")
                    .font(.caption)
                    .foregroundColor(.gray.opacity(0.6))
                    .padding(.bottom, 20)
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    MainMenuView(onNewGame: {})
}
