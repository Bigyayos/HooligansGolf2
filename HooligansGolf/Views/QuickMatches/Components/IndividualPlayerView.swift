import SwiftUI

struct IndividualPlayerView: View {
    let player: QuickMatch.Player
    let currentHole: GolfCourse.Hole?
    let selectedHoleIndex: Int
    let scores: [String: Int]
    let course: GolfCourse?
    let scoringType: ScoringType
    @Binding var showingScoreInputForPlayer: QuickMatch.Player?
    let onScoreChange: (Int) -> Void
    
    private var playerScore: Int {
        let key = "\(player.id)_\(selectedHoleIndex)"
        return scores[key] ?? 0
    }
    
    private var hcj: Int {
        if let course = course {
            return HandicapCalculator.calculateHCJ(for: player, course: course, mode: nil)
        }
        return Int(player.handicap)
    }
    
    private var secondaryValue: String? {
        guard let currentHole = currentHole else { return nil }
        if scoringType.name.lowercased() == "stableford" {
            let points = ScoreCalculation.calculateStablefordScore(par: currentHole.par, strokes: playerScore)
            return playerScore > 0 ? "\(points) pts" : nil
        } else {
            let extraStrokes = ScoringService.shared.calculateExtraStrokes(handicap: hcj, holeIndex: currentHole.handicapIndex)
            let neto = playerScore > 0 ? playerScore - extraStrokes - currentHole.par : nil
            return neto != nil ? (neto! > 0 ? "+\(neto!)" : "\(neto!)") : nil
        }
    }
    
    var body: some View {
        PlayerScoreRowMockup(
            player: player,
            currentHole: currentHole,
            score: playerScore,
            hcj: hcj,
            ranking: 1,
            onScoreTap: { showingScoreInputForPlayer = player },
            onScoreChange: { newScore in
                onScoreChange(newScore)
            },
            scoringType: scoringType,
            secondaryValue: secondaryValue
        )
        .padding(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
    }
} 