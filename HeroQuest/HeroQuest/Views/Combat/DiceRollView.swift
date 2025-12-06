import SwiftUI

struct DiceRollView: View {
    let results: [CombatDieResult]
    let title: String

    @State private var animatedResults: [CombatDieResult] = []
    @State private var isAnimating = true

    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption.bold())
                .foregroundColor(.gray)

            HStack(spacing: 8) {
                ForEach(0..<results.count, id: \.self) { index in
                    DieView(
                        result: index < animatedResults.count ? animatedResults[index] : .blank,
                        isAnimating: isAnimating
                    )
                }
            }
        }
        .onAppear {
            startAnimation()
        }
    }

    private func startAnimation() {
        // Animate dice rolling
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            if !isAnimating {
                timer.invalidate()
                return
            }
            animatedResults = (0..<results.count).map { _ in
                CombatDieResult.allCases.randomElement()!
            }
        }

        // Stop animation and show final results after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            isAnimating = false
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                animatedResults = results
            }
        }
    }
}

struct DieView: View {
    let result: CombatDieResult
    let isAnimating: Bool

    @State private var rotation: Double = 0

    var body: some View {
        ZStack {
            // Die background
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.white)
                .frame(width: 40, height: 40)
                .shadow(color: .black.opacity(0.3), radius: 2, x: 1, y: 1)

            // Die face
            dieContent
        }
        .rotation3DEffect(
            .degrees(isAnimating ? rotation : 0),
            axis: (x: 1, y: 1, z: 0)
        )
        .onChange(of: isAnimating) { _, animating in
            if animating {
                withAnimation(.linear(duration: 0.1).repeatForever(autoreverses: false)) {
                    rotation = 360
                }
            } else {
                rotation = 0
            }
        }
    }

    @ViewBuilder
    var dieContent: some View {
        switch result {
        case .skull:
            Image(systemName: "xmark")
                .font(.title2.bold())
                .foregroundColor(.red)

        case .whiteShield:
            Image(systemName: "shield.fill")
                .font(.title2)
                .foregroundColor(.blue)

        case .blackShield:
            Image(systemName: "shield.fill")
                .font(.title2)
                .foregroundColor(.black)

        case .blank:
            Circle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: 10, height: 10)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        DiceRollView(
            results: [.skull, .skull, .whiteShield],
            title: "Attack"
        )

        DiceRollView(
            results: [.blackShield, .blank],
            title: "Defense"
        )
    }
    .padding()
    .background(Color.black.opacity(0.8))
}
