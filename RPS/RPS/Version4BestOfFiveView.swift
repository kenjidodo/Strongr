import SwiftUI

struct Version4BestOfFiveView: View {
    @State private var playerChoice: String? = nil
    @State private var computerChoice: String? = nil
    @State private var resultText: String = "Choose your move"
    @State private var playerScore: Int = 0
    @State private var computerScore: Int = 0
    @State private var matchOver: Bool = false
    @State private var matchWinnerText: String = ""
    @State private var showResult: Bool = false
    @State private var roundID: Int = 0

    private let winsNeeded = 3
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
                // Floating glass scoreboard with round dots
                HStack(spacing: 0) {
                    VStack(spacing: 8) {
                        Text("You")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 5) {
                            ForEach(0..<winsNeeded, id: \.self) { i in
                                Circle()
                                    .fill(i < playerScore ? Color.blue : Color.blue.opacity(0.12))
                                    .frame(width: 12, height: 12)
                            }
                        }
                        .animation(.smooth(duration: 0.4), value: playerScore)
                        Text("\(playerScore)")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.blue)
                            .contentTransition(.numericText())
                            .animation(.smooth(duration: 0.4), value: playerScore)
                    }
                    .frame(maxWidth: .infinity)

                    Capsule()
                        .fill(.white.opacity(0.3))
                        .frame(width: 1, height: 28)

                    VStack(spacing: 8) {
                        Text("CPU")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 5) {
                            ForEach(0..<winsNeeded, id: \.self) { i in
                                Circle()
                                    .fill(i < computerScore ? Color.red : Color.red.opacity(0.12))
                                    .frame(width: 12, height: 12)
                            }
                        }
                        .animation(.smooth(duration: 0.4), value: computerScore)
                        Text("\(computerScore)")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.red)
                            .contentTransition(.numericText())
                            .animation(.smooth(duration: 0.4), value: computerScore)
                    }
                    .frame(maxWidth: .infinity)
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

                if matchOver {
                    // Match winner - glass panel
                    VStack(spacing: 18) {
                        let playerWon = matchWinnerText == "You Win the Match!"

                        Image(systemName: playerWon ? "trophy.fill" : "xmark.shield.fill")
                            .font(.system(size: 52))
                            .foregroundStyle(playerWon ? .yellow : .red)
                            .symbolRenderingMode(.hierarchical)

                        Text(matchWinnerText)
                            .font(.title3.bold())
                            .foregroundStyle(playerWon ? .green : .red)

                        Text("Final Score: \(playerScore) - \(computerScore)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Button {
                            resetGame()
                        } label: {
                            Text("Play Again")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 28)
                                .padding(.vertical, 12)
                                .background(.blue, in: Capsule())
                                .shadow(color: .blue.opacity(0.3), radius: 6, y: 3)
                        }
                        .buttonStyle(GlassButtonStyle())
                    }
                    .padding(28)
                    .frame(maxWidth: .infinity)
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
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                } else {
                    // Battle area - glass card
                    VStack(spacing: 16) {
                        if showResult, let player = playerChoice, let computer = computerChoice {
                            HStack(spacing: 32) {
                                VStack(spacing: 8) {
                                    Image(systemName: icons[player]!)
                                        .font(.system(size: 36))
                                        .foregroundStyle(.blue)
                                        .symbolRenderingMode(.hierarchical)
                                    Text(player)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .transition(.asymmetric(
                                    insertion: .move(edge: .leading).combined(with: .opacity),
                                    removal: .opacity
                                ))

                                Text("vs")
                                    .font(.footnote.weight(.medium))
                                    .foregroundStyle(.white.opacity(0.4))
                                    .transition(.opacity)

                                VStack(spacing: 8) {
                                    Image(systemName: icons[computer]!)
                                        .font(.system(size: 36))
                                        .foregroundStyle(.red)
                                        .symbolRenderingMode(.hierarchical)
                                    Text(computer)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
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

                        Text("First to \(winsNeeded) wins")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.vertical, 30)
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 150)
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
                }

                Spacer()

                if !matchOver {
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

                    // Glass pill reset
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
        }
        .navigationTitle("Best of 5")
        .navigationBarTitleDisplayMode(.inline)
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
            checkMatchOver()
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

    private func checkMatchOver() {
        if playerScore >= winsNeeded {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation(.smooth(duration: 0.5)) {
                    matchOver = true
                    matchWinnerText = "You Win the Match!"
                }
            }
        } else if computerScore >= winsNeeded {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation(.smooth(duration: 0.5)) {
                    matchOver = true
                    matchWinnerText = "CPU Wins the Match!"
                }
            }
        }
    }

    private func resetGame() {
        withAnimation(.smooth(duration: 0.35)) {
            showResult = false
            matchOver = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            playerChoice = nil
            computerChoice = nil
            matchWinnerText = ""
            withAnimation(.smooth(duration: 0.3)) {
                resultText = "Choose your move"
                playerScore = 0
                computerScore = 0
            }
        }
    }
}

#Preview {
    NavigationStack {
        Version4BestOfFiveView()
    }
}
