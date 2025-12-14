import SwiftUI

struct ScramblePair: View {
    let pair: [QuickMatch.Player]
    let pairIndex: Int
    let scores: [String: Int]
    let selectedHoleIndex: Int
    let onScoreTap: () -> Void
    let isWinning: Bool
    // Propiedades para calcular HCJ, como en Foursome/Greensome
    var localMatch: QuickMatch

    private var pairScore: Int {
        let pairScoreKey = "\(pairIndex)-\(selectedHoleIndex)"
        return scores[pairScoreKey] ?? 0
    }

    private var hcjPareja: Int {
        guard pair.count == 2, let course = localMatch.course, let gameMode = localMatch.gameMode else { return 0 }
        return ScoringService.shared.calculateAdjustedPairHandicap(
            pair: pair,
            course: course,
            mode: gameMode
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Nombre de la pareja
            HStack {
                Text(pair.map { $0.name }.joined(separator: " / "))
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.primary)
                    .padding(.vertical, 4)
                    .padding(.horizontal, 10)
                    .background(Color.gray.opacity(0.10))
                    .cornerRadius(8)
                
                Text("HCJ Pareja: \(hcjPareja)")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.gray)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.gray.opacity(0.13))
                    .cornerRadius(8)

                Spacer()
                
                if isWinning {
                    Image(systemName: "trophy.fill")
                        .foregroundColor(.yellow)
                }
            }

            // Score de la pareja
            Button(action: onScoreTap) {
                HStack {
                    Text(pairScore > 0 ? "\(pairScore)" : "-")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.primary)
                    Text("Golpes")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .frame(minWidth: 80, idealWidth: 100, maxWidth: .infinity, minHeight: 44, idealHeight: 44, maxHeight: 44, alignment: .center)
                .background(Color(.systemGray6))
                .cornerRadius(10)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: Color.black.opacity(0.08), radius: 8, y: 2)
    }
} 