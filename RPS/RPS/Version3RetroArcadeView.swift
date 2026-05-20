import SwiftUI

struct Version3RetroArcadeView: View {
    @State private var playerChoice: String? = nil
    @State private var computerChoice: String? = nil
    @State private var resultText: String = "INSERT COIN"
    @State private var playerScore: Int = 0
    @State private var computerScore: Int = 0

    private let choices = ["Rock", "Paper", "Scissors"]
    private let icons: [String: String] = [
        "Rock": "hammer.fill",
        "Paper": "newspaper.fill",
        "Scissors": "scissors"
    ]

    private let neonGreen = Color(red: 0.0, green: 1.0, blue: 0.3)
    private let neonPink = Color(red: 1.0, green: 0.1, blue: 0.5)
    private let neonCyan = Color(red: 0.0, green: 0.9, blue: 1.0)
    private let arcadeYellow = Color(red: 1.0, green: 0.85, blue: 0.0)
    private let darkBg = Color(red: 0.04, green: 0.02, blue: 0.12)
    private let panelBg = Color(red: 0.08, green: 0.04, blue: 0.18)

    var body: some View {
        ZStack {
            darkBg.ignoresSafeArea()

            // Scanline overlay
            VStack(spacing: 0) {
                ForEach(0..<200, id: \.self) { _ in
                    Rectangle()
                        .fill(Color.white.opacity(0.015))
                        .frame(height: 1)
                    Rectangle()
                        .fill(Color.clear)
                        .frame(height: 2)
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 16) {
                // Title block
                VStack(spacing: 2) {
                    Text("R.P.S.")
                        .font(.system(size: 40, weight: .black, design: .monospaced))
                        .foregroundStyle(neonPink)
                        .shadow(color: neonPink.opacity(0.8), radius: 12)
                        .shadow(color: neonPink.opacity(0.4), radius: 24)

                    Text("A R E N A")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(neonCyan)
                        .tracking(6)
                        .shadow(color: neonCyan.opacity(0.6), radius: 6)
                }

                // Score panel
                HStack(spacing: 0) {
                    Text("P1")
                        .foregroundStyle(neonGreen)
                        .shadow(color: neonGreen.opacity(0.6), radius: 4)
                    Spacer()
                    Text("\(playerScore)")
                        .foregroundStyle(.white)
                    Text(" - ")
                        .foregroundStyle(arcadeYellow.opacity(0.5))
                    Text("\(computerScore)")
                        .foregroundStyle(.white)
                    Spacer()
                    Text("CPU")
                        .foregroundStyle(neonPink)
                        .shadow(color: neonPink.opacity(0.6), radius: 4)
                }
                .font(.system(size: 22, weight: .bold, design: .monospaced))
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 2)
                        .fill(panelBg)
                        .overlay(
                            RoundedRectangle(cornerRadius: 2)
                                .stroke(neonGreen.opacity(0.3), lineWidth: 1)
                        )
                )

                // Battle area
                VStack(spacing: 10) {
                    if let player = playerChoice, let computer = computerChoice {
                        HStack(spacing: 24) {
                            VStack(spacing: 6) {
                                Image(systemName: icons[player]!)
                                    .font(.system(size: 36))
                                    .foregroundStyle(neonGreen)
                                    .shadow(color: neonGreen.opacity(0.7), radius: 8)
                                Text(player.uppercased())
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .foregroundStyle(neonGreen.opacity(0.7))
                            }
                            Text("VS")
                                .font(.system(size: 16, weight: .heavy, design: .monospaced))
                                .foregroundStyle(arcadeYellow)
                                .shadow(color: arcadeYellow.opacity(0.6), radius: 6)
                            VStack(spacing: 6) {
                                Image(systemName: icons[computer]!)
                                    .font(.system(size: 36))
                                    .foregroundStyle(neonPink)
                                    .shadow(color: neonPink.opacity(0.7), radius: 8)
                                Text(computer.uppercased())
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .foregroundStyle(neonPink.opacity(0.7))
                            }
                        }
                    }

                    Text(resultText)
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundStyle(resultColor)
                        .shadow(color: resultColor.opacity(0.7), radius: 10)
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: 100)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 2)
                        .fill(panelBg)
                        .overlay(
                            RoundedRectangle(cornerRadius: 2)
                                .stroke(neonPink.opacity(0.2), lineWidth: 1)
                        )
                )

                // Choice buttons
                HStack(spacing: 8) {
                    ForEach(choices, id: \.self) { choice in
                        Button {
                            play(choice)
                        } label: {
                            VStack(spacing: 6) {
                                Image(systemName: icons[choice]!)
                                    .font(.system(size: 24))
                                    .foregroundStyle(arcadeYellow)
                                    .shadow(color: arcadeYellow.opacity(0.5), radius: 4)
                                Text(choice.uppercased())
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .foregroundStyle(arcadeYellow.opacity(0.8))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(panelBg)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 2)
                                            .stroke(arcadeYellow.opacity(0.4), lineWidth: 1)
                                    )
                            )
                        }
                    }
                }

                // Reset
                Button {
                    resetGame()
                } label: {
                    Text("[ RESET ]")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(neonGreen)
                        .shadow(color: neonGreen.opacity(0.5), radius: 4)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 2)
                                .stroke(neonGreen.opacity(0.4), lineWidth: 1)
                        )
                }
            }
            .padding(16)
        }
        .navigationTitle("Retro Arcade")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var resultColor: Color {
        switch resultText {
        case "YOU WIN!": return neonGreen
        case "YOU LOSE!": return neonPink
        case "TIE GAME!": return arcadeYellow
        default: return neonCyan
        }
    }

    private func play(_ choice: String) {
        playerChoice = choice
        computerChoice = choices.randomElement()!
        resultText = determineResult(player: playerChoice!, computer: computerChoice!)
    }

    private func determineResult(player: String, computer: String) -> String {
        if player == computer {
            return "TIE GAME!"
        }
        let wins = ["Rock": "Scissors", "Paper": "Rock", "Scissors": "Paper"]
        if wins[player] == computer {
            playerScore += 1
            return "YOU WIN!"
        } else {
            computerScore += 1
            return "YOU LOSE!"
        }
    }

    private func resetGame() {
        playerChoice = nil
        computerChoice = nil
        resultText = "INSERT COIN"
        playerScore = 0
        computerScore = 0
    }
}

#Preview {
    NavigationStack {
        Version3RetroArcadeView()
    }
}
