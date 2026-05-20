import SwiftUI

struct Version1NativeView: View {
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

    var body: some View {
        ZStack {
            // Rich gradient wallpaper for glass refraction
            LinearGradient(
                colors: [
                    Color(red: 0.85, green: 0.90, blue: 1.0),
                    Color(red: 0.93, green: 0.88, blue: 0.98),
                    Color(red: 0.88, green: 0.93, blue: 0.98),
                    Color(red: 0.95, green: 0.92, blue: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Floating glass scoreboard
                HStack(spacing: 0) {
                    scoreColumn(label: "You", score: playerScore, color: .blue)
                    Capsule()
                        .fill(.white.opacity(0.3))
                        .frame(width: 1, height: 28)
                    scoreColumn(label: "CPU", score: computerScore, color: .red)
                }
                .padding(.vertical, 20)
                .padding(.horizontal, 28)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(
                            LinearGradient(
                                colors: [.white.opacity(0.5), .white.opacity(0.15)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.5
                        )
                )
                .shadow(color: .black.opacity(0.06), radius: 12, y: 4)
                .padding(.horizontal)
                .padding(.top, 12)

                Spacer()

                // Battle area - glass card
                VStack(spacing: 18) {
                    if showResult, let player = playerChoice, let computer = computerChoice {
                        HStack(spacing: 32) {
                            choiceDisplay(name: player, color: .blue)
                                .transition(.asymmetric(
                                    insertion: .move(edge: .leading).combined(with: .opacity),
                                    removal: .opacity
                                ))
                            Text("vs")
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(.white.opacity(0.4))
                                .transition(.opacity)
                            choiceDisplay(name: computer, color: .red)
                                .transition(.asymmetric(
                                    insertion: .move(edge: .trailing).combined(with: .opacity),
                                    removal: .opacity
                                ))
                        }
                        .id(roundID)
                    }

                    Text(resultText)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(resultColor)
                        .animation(.easeInOut(duration: 0.3), value: resultText)
                }
                .padding(.vertical, 30)
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 140)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26))
                .overlay(
                    RoundedRectangle(cornerRadius: 26)
                        .stroke(
                            LinearGradient(
                                colors: [.white.opacity(0.5), .white.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.5
                        )
                )
                .shadow(color: .black.opacity(0.06), radius: 12, y: 4)
                .padding(.horizontal)

                Spacer()

                // Glass pill choice buttons
                HStack(spacing: 10) {
                    ForEach(choices, id: \.self) { choice in
                        Button {
                            play(choice)
                        } label: {
                            VStack(spacing: 7) {
                                Image(systemName: icons[choice]!)
                                    .font(.system(size: 24))
                                    .symbolRenderingMode(.hierarchical)
                                Text(choice)
                                    .font(.caption2.weight(.medium))
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 78)
                            .background(.ultraThinMaterial, in: Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(
                                        LinearGradient(
                                            colors: [.white.opacity(0.6), .white.opacity(0.15)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        ),
                                        lineWidth: 0.5
                                    )
                            )
                            .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
                        }
                        .buttonStyle(GlassButtonStyle())
                        .foregroundStyle(.primary)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 16)

                // Glass pill reset button
                Button {
                    resetGame()
                } label: {
                    Text("Reset Game")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.red.opacity(0.8))
                        .padding(.horizontal, 28)
                        .padding(.vertical, 11)
                        .background(.ultraThinMaterial, in: Capsule())
                        .overlay(
                            Capsule()
                                .stroke(
                                    LinearGradient(
                                        colors: [.white.opacity(0.5), .white.opacity(0.15)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ),
                                    lineWidth: 0.5
                                )
                        )
                        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
                }
                .buttonStyle(GlassButtonStyle())
                .padding(.bottom, 12)
            }
        }
        .navigationTitle("Liquid Glass")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func scoreColumn(label: String, score: Int, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("\(score)")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(color)
                .contentTransition(.numericText())
                .animation(.smooth(duration: 0.4), value: score)
        }
        .frame(maxWidth: .infinity)
    }

    private func choiceDisplay(name: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icons[name]!)
                .font(.system(size: 36))
                .foregroundStyle(color)
                .symbolRenderingMode(.hierarchical)
            Text(name)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var resultColor: Color {
        switch resultText {
        case "You Win!": return .green
        case "You Lose!": return .red
        case "It's a Tie!": return .orange
        default: return .primary
        }
    }

    private func play(_ choice: String) {
        withAnimation(.easeOut(duration: 0.15)) {
            showResult = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            playerChoice = choice
            computerChoice = choices.randomElement()!
            resultText = determineResult(player: playerChoice!, computer: computerChoice!)
            roundID += 1
            withAnimation(.smooth(duration: 0.45)) {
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
        withAnimation(.smooth(duration: 0.35)) {
            showResult = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            playerChoice = nil
            computerChoice = nil
            withAnimation(.smooth(duration: 0.3)) {
                resultText = "Choose your move"
                playerScore = 0
                computerScore = 0
            }
        }
    }
}

// Reusable press-scale style for glass buttons
struct GlassButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(.smooth(duration: 0.2), value: configuration.isPressed)
    }
}

#Preview {
    NavigationStack {
        Version1NativeView()
    }
}
