import SwiftUI

struct PairScoringCard: View {
    let pairIndex: Int
    let pair: [QuickMatch.Player]
    let course: GolfCourse?
    let hcjPareja: Int
    let isWinning: Bool
    let scoringType: String // "conjunto" o "individual"
    let score: Int
    let generalClassification: String? // Para mostrar "2 Up", "AS", etc.
    let onScoreTap: (() -> Void)?
    let playerScores: [QuickMatch.Player: Int]?
    let onPlayerScoreTap: ((QuickMatch.Player) -> Void)?

    var body: some View {
        VStack(spacing: 0) {
            // Encabezado de la pareja
            HStack {
                Text("PAREJA \(pairIndex + 1)")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(AppColors.primary)
                    .cornerRadius(8)
                Spacer()
                if isWinning {
                    Label("LIDERANDO", systemImage: "crown.fill")
                        .font(.caption)
                        .foregroundColor(AppColors.success)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AppColors.success.opacity(0.1))
                        .cornerRadius(6)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)

            // Información de los jugadores
            VStack(spacing: 12) {
                ForEach(pair, id: \.id) { player in
                    HStack {
                        Text(player.name)
                            .font(.subheadline)
                        Spacer()
                        if let teeColor = player.teeColor {
                            Circle()
                                .fill(colorForTee(teeColor))
                                .frame(width: 12, height: 12)
                        }
                        if let course = course {
                            Text("HCJ: \(HandicapCalculator.calculateHCJ(for: player, course: course, mode: nil))")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        if scoringType == "individual", let playerScores = playerScores, let playerScore = playerScores[player] {
                            Button(action: { onPlayerScoreTap?(player) }) {
                                Text(playerScore > 0 ? "\(playerScore)" : "-")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(AppColors.primary)
                                    .frame(width: 36, height: 36)
                                    .background(Color.gray.opacity(0.13))
                                    .cornerRadius(8)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.vertical, 12)
            .background(Color.gray.opacity(0.05))

            // HCJ de la pareja
            if course != nil {
                Text("HCJ Pareja: \(hcjPareja)")
                    .font(.subheadline)
                    .foregroundColor(AppColors.accent)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 16)
            }

            Divider()
                .padding(.horizontal, 16)

            // Score conjunto (si aplica)
            if scoringType == "conjunto" || scoringType == "stableford" || scoringType == "matchplay" {
                VStack(spacing: 8) {
                    Text(scoringType == "stableford" ? "PUNTOS STABLEFORD" : 
                         scoringType == "matchplay" ? "SCORE MATCH PLAY" : "SCORE CONJUNTO")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.primary)
                    Button(action: { onScoreTap?() }) {
                        HStack(spacing: 12) {
                            Image(systemName: "person.2.fill")
                                .font(.title2)
                                .foregroundColor(score > 0 ? AppColors.primary : .gray)
                            VStack(spacing: 2) {
                                Text(score > 0 ? "\(score)" : "- -")
                                    .font(.system(size: 32, weight: .bold, design: .rounded))
                                    .foregroundColor(score > 0 ? AppColors.primary : .gray)
                                Text(scoringType == "stableford" ? "puntos del hoyo" :
                                     scoringType == "matchplay" ? "golpes brutos" : "golpes de la pareja")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(score > 0 ? AppColors.primary.opacity(0.1) : Color.gray.opacity(0.1))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(score > 0 ? AppColors.primary : Color.gray.opacity(0.3), lineWidth: 2)
                                )
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    Text("Toca para ingresar el score conjunto de la pareja")
                        .font(.caption2)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }

            if let classification = generalClassification {
                Text(classification)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(isWinning ? AppColors.success : AppColors.text)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(isWinning ? AppColors.success.opacity(0.1) : Color.clear)
                    .cornerRadius(8)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isWinning ? AppColors.success.opacity(0.05) : Color(.systemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isWinning ? AppColors.success : Color.gray.opacity(0.2), lineWidth: isWinning ? 2 : 1)
                )
        )
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }

    private func colorForTee(_ color: String) -> Color {
        switch color.lowercased() {
        case "amarillas": return Color.yellow.opacity(0.55)
        case "blancas": return Color.white.opacity(0.95)
        case "azules": return Color.blue.opacity(0.28)
        case "rojas": return Color.red.opacity(0.28)
        case "negras": return Color.black.opacity(0.28)
        case "verdes": return Color.green.opacity(0.28)
        default: return Color(.systemGray5)
        }
    }
} 