import SwiftUI

struct Version2MaterialView: View {
    @State private var playerChoice: String? = nil
    @State private var computerChoice: String? = nil
    @State private var resultText: String = "Choose your move"
    @State private var playerScore: Int = 0
    @State private var computerScore: Int = 0
    @State private var showResult: Bool = false
    @State private var roundID: Int = 0

    private let choices = ["Rock", "Paper", "Scissors"]
    private let icons: [String: String] = [
        "Rock": "mountain.2.fill",
        "Paper": "doc.fill",
        "Scissors": "scissors"
    ]

    // M3 vibrant tonal palette
    private let primary = Color(red: 0.39, green: 0.24, blue: 0.71)
    private let onPrimary = Color.white
    private let primaryContainer = Color(red: 0.92, green: 0.84, blue: 1.0)
    private let onPrimaryContainer = Color(red: 0.15, green: 0.03, blue: 0.38)
    private let secondaryContainer = Color(red: 0.91, green: 0.88, blue: 0.98)
    private let tertiary = Color(red: 0.49, green: 0.28, blue: 0.35)
    private let tertiaryContainer = Color(red: 1.0, green: 0.85, blue: 0.90)
    private let surface = Color(red: 0.98, green: 0.96, blue: 1.0)
    private let surfaceTint = Color(red: 0.95, green: 0.91, blue: 1.0)
    private let surfaceContainerLow = Color(red: 0.96, green: 0.93, blue: 1.0)
    private let onSurface = Color(red: 0.12, green: 0.11, blue: 0.14)
    private let onSurfaceVariant = Color(red: 0.29, green: 0.27, blue: 0.33)
    private let outline = Color(red: 0.48, green: 0.45, blue: 0.52)
    private let error = Color(red: 0.73, green: 0.18, blue: 0.18)

    var body: some View {
        ZStack {
            surface.ignoresSafeArea()

            VStack(spacing: 16) {
                // Display title - large
                Text("Rock Paper Scissors")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(onSurface)

                // Score card - purple surface tint
                HStack {
                    VStack(spacing: 6) {
                        Text("YOU")
                            .font(.system(.caption2, design: .rounded, weight: .semibold))
                            .foregroundStyle(primary.opacity(0.7))
                            .tracking(1)
                        Text("\(playerScore)")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(primary)
                            .contentTransition(.numericText())
                            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: playerScore)
                    }
                    .frame(maxWidth: .infinity)

                    Circle()
                        .fill(primary.opacity(0.2))
                        .frame(width: 5, height: 5)

                    VStack(spacing: 6) {
                        Text("CPU")
                            .font(.system(.caption2, design: .rounded, weight: .semibold))
                            .foregroundStyle(tertiary.opacity(0.7))
                            .tracking(1)
                        Text("\(computerScore)")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(tertiary)
                            .contentTransition(.numericText())
                            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: computerScore)
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.vertical, 24)
                .padding(.horizontal, 20)
                .background(
                    RoundedRectangle(cornerRadius: 28)
                        .fill(surfaceTint)
                        .shadow(color: primary.opacity(0.08), radius: 1, y: 1)
                        .shadow(color: primary.opacity(0.06), radius: 4, y: 2)
                        .shadow(color: primary.opacity(0.04), radius: 12, y: 6)
                )

                // Result area - elevated card
                VStack(spacing: 16) {
                    if showResult, let player = playerChoice, let computer = computerChoice {
                        HStack(spacing: 20) {
                            // Player chip
                            VStack(spacing: 8) {
                                Image(systemName: icons[player]!)
                                    .font(.system(size: 34))
                                    .foregroundStyle(primary)
                                    .symbolRenderingMode(.hierarchical)
                                Text(player)
                                    .font(.system(.caption, design: .rounded, weight: .medium))
                                    .foregroundStyle(onPrimaryContainer)
                            }
                            .padding(.vertical, 14)
                            .padding(.horizontal, 18)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(primaryContainer)
                            )
                            .transition(.offset(x: -40).combined(with: .opacity))

                            Text("vs")
                                .font(.system(.subheadline, design: .rounded, weight: .bold))
                                .foregroundStyle(outline)
                                .transition(.scale.combined(with: .opacity))

                            // CPU chip
                            VStack(spacing: 8) {
                                Image(systemName: icons[computer]!)
                                    .font(.system(size: 34))
                                    .foregroundStyle(tertiary)
                                    .symbolRenderingMode(.hierarchical)
                                Text(computer)
                                    .font(.system(.caption, design: .rounded, weight: .medium))
                                    .foregroundStyle(Color(red: 0.30, green: 0.15, blue: 0.20))
                            }
                            .padding(.vertical, 14)
                            .padding(.horizontal, 18)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(tertiaryContainer)
                            )
                            .transition(.offset(x: 40).combined(with: .opacity))
                        }
                        .id(roundID)
                    }

                    Text(resultText)
                        .font(.system(.title3, design: .rounded, weight: .bold))
                        .foregroundStyle(resultColor)
                        .animation(.easeInOut(duration: 0.25), value: resultText)
                }
                .padding(.vertical, 28)
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 150)
                .background(
                    RoundedRectangle(cornerRadius: 28)
                        .fill(surfaceContainerLow)
                        .shadow(color: primary.opacity(0.06), radius: 1, y: 1)
                        .shadow(color: primary.opacity(0.05), radius: 6, y: 3)
                        .shadow(color: primary.opacity(0.03), radius: 16, y: 8)
                )

                // Choice buttons - large filled
                HStack(spacing: 10) {
                    ForEach(choices, id: \.self) { choice in
                        Button {
                            play(choice)
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: icons[choice]!)
                                    .font(.system(size: 26))
                                    .symbolRenderingMode(.hierarchical)
                                Text(choice)
                                    .font(.system(.caption, design: .rounded, weight: .semibold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                            .foregroundStyle(onPrimary)
                            .background(
                                RoundedRectangle(cornerRadius: 22)
                                    .fill(primary)
                                    .shadow(color: primary.opacity(0.35), radius: 6, y: 3)
                            )
                        }
                        .buttonStyle(M3ButtonStyle())
                    }
                }

                // Reset - bold filled pill
                Button {
                    resetGame()
                } label: {
                    Text("Reset Game")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundStyle(onPrimary)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(error)
                                .shadow(color: error.opacity(0.3), radius: 4, y: 2)
                        )
                }
                .buttonStyle(M3ButtonStyle())
            }
            .padding(16)
        }
        .navigationTitle("Material 3")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var resultColor: Color {
        switch resultText {
        case "You Win!": return Color(red: 0.15, green: 0.55, blue: 0.25)
        case "You Lose!": return error
        case "It's a Tie!": return Color(red: 0.6, green: 0.5, blue: 0.0)
        default: return onSurface
        }
    }

    private func play(_ choice: String) {
        withAnimation(.easeOut(duration: 0.12)) {
            showResult = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            playerChoice = choice
            computerChoice = choices.randomElement()!
            resultText = determineResult(player: playerChoice!, computer: computerChoice!)
            roundID += 1
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                showResult = true
            }
        }
    }

    private func determineResult(player: String, computer: String) -> String {
        if player == computer {
            return "It's a Tie!"
        }
        let wins = ["Rock": "Scissors", "Paper": "Rock", "Scissors": "Paper"]
        if wins[player] == computer {
            playerScore += 1
            return "You Win!"
        } else {
            computerScore += 1
            return "You Lose!"
        }
    }

    private func resetGame() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            showResult = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            playerChoice = nil
            computerChoice = nil
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                resultText = "Choose your move"
                playerScore = 0
                computerScore = 0
            }
        }
    }
}

// M3 playful bounce press style
struct M3ButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.5), value: configuration.isPressed)
    }
}

#Preview {
    NavigationStack {
        Version2MaterialView()
    }
}
