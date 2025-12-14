import SwiftUI

struct FourballPairView: View {
    let pair: [QuickMatch.Player]
    let pairIdx: Int
    let currentHole: GolfCourse.Hole?
    let selectedHoleIndex: Int
    let scores: [String: Int]
    let course: GolfCourse
    let gameMode: GameMode?
    @Binding var showingScoreInputForPlayer: QuickMatch.Player?
    let onScoreChange: (QuickMatch.Player, Int) -> Void
    
    private var netos: [Int?] {
        guard let currentHole = currentHole, pair.count == 2 else { return [] }
        return pair.map { player -> Int? in
            let hcj = HandicapCalculator.calculateHCJ(for: player, course: course, mode: gameMode)
            let score = getPlayerScore(player)
            let extraStrokes = ScoringService.shared.calculateExtraStrokes(handicap: hcj, holeIndex: currentHole.handicapIndex)
            return score > 0 ? score - extraStrokes - currentHole.par : nil
        }
    }
    
    private var mejorNeto: Int? {
        netos.compactMap { $0 }.min()
    }
    
    private var esGanadora: Bool {
        guard let mejorNeto = mejorNeto else { return false }
        return mejorNeto < 0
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
                Spacer()
            }
            
            VStack(spacing: 10) {
                ForEach(pair, id: \.id) { player in
                    let hcj = HandicapCalculator.calculateHCJ(for: player, course: course, mode: gameMode)
                    PlayerScoreRowMockup(
                        player: player,
                        currentHole: currentHole,
                        score: getPlayerScore(player),
                        hcj: hcj,
                        ranking: pairIdx * 2 + 1,
                        onScoreTap: { showingScoreInputForPlayer = player },
                        onScoreChange: { newScore in
                            onScoreChange(player, newScore)
                        },
                        scoringType: ScoringType(id: "stroke_play", name: "stroke_play", displayName: "Stroke Play", description: "Stroke Play", createdAt: Date(), updatedAt: Date()),
                        secondaryValue: nil
                    )
                }
            }
            
            // Resultado de la pareja para el hoyo actual
            if let currentHole = currentHole, pair.count == 2 {
                HStack {
                    Spacer()
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(esGanadora ? Color.yellow : (mejorNeto != nil ? (mejorNeto! < 0 ? Color.green : (mejorNeto! == 0 ? Color.blue : Color.red)) : Color.gray.opacity(0.2)))
                            .frame(width: 54, height: 44)
                        HStack(spacing: 4) {
                            if esGanadora {
                                Image(systemName: "trophy.fill")
                                    .foregroundColor(.orange)
                            }
                            Text(mejorNeto != nil ? (mejorNeto! > 0 ? "+\(mejorNeto!)" : "\(mejorNeto!)") : "-")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.trailing, 8)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: Color.black.opacity(0.08), radius: 8, y: 2)
    }
    
    private func getPlayerScore(_ player: QuickMatch.Player) -> Int {
        let key = "\(player.id)_\(selectedHoleIndex)"
        return scores[key] ?? 0
    }
} 