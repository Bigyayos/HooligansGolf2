import SwiftUI

struct PlayerScoreRowMockup: View {
    let player: QuickMatch.Player
    let currentHole: GolfCourse.Hole?
    let score: Int
    let hcj: Int
    let ranking: Int
    let onScoreTap: () -> Void
    let onScoreChange: (Int) -> Void
    let scoringType: ScoringType
    let secondaryValue: String?
    
    var body: some View {
        HStack(spacing: 12) {
            // Ranking
            Text("\(ranking)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(AppColors.primary)
                .frame(width: 30)
            
            // Nombre del jugador y badges
            VStack(alignment: .leading, spacing: 4) {
                Text(player.name)
                    .font(.headline)
                    .foregroundColor(AppColors.text)
                
                HStack(spacing: 8) {
                    // Badge Tee
                    if let teeColor = player.teeColor {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(colorForTee(teeColor))
                                .frame(width: 8, height: 8)
                            Text(teeColor.capitalized)
                                .font(.caption)
                                .foregroundColor(AppColors.text.opacity(0.7))
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(4)
                    }
                    
                    // Badge HCJ
                    HStack(spacing: 4) {
                        Text("HCJ:")
                            .font(.caption)
                            .foregroundColor(AppColors.text.opacity(0.7))
                        Text("\(hcj)")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(AppColors.primary)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(4)
                }
            }
            
            Spacer()
            
            // Score y valor secundario
            HStack(spacing: 8) {
                if let secondaryValue = secondaryValue {
                    Text(secondaryValue)
                        .font(.subheadline)
                        .foregroundColor(AppColors.text.opacity(0.7))
                }
                
                Button(action: onScoreTap) {
                    Text(score > 0 ? "\(score)" : "-")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(score > 0 ? AppColors.primary : AppColors.text.opacity(0.3))
                        .frame(width: 44, height: 44)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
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