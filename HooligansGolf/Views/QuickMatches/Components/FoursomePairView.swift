import SwiftUI

struct FoursomePairView: View {
    let pair: [QuickMatch.Player]
    let pairIdx: Int
    let currentHole: GolfCourse.Hole?
    let selectedHoleIndex: Int
    let score: Int
    let course: GolfCourse?
    let onScoreChange: (Int) -> Void
    @State private var showingScoreInput = false
    
    private var hcjPareja: Int {
        guard let course = course, pair.count == 2 else { return 0 }
        let hcj1 = HandicapCalculator.calculateHCJ(for: pair[0], course: course, mode: nil)
        let hcj2 = HandicapCalculator.calculateHCJ(for: pair[1], course: course, mode: nil)
        return Int(round(Double(hcj1 + hcj2) * 0.5))
    }
    private var neto: Int? {
        guard let currentHole = currentHole, pair.count == 2 else { return nil }
        let extraStrokes = ScoringService.shared.calculateExtraStrokes(handicap: hcjPareja, holeIndex: currentHole.handicapIndex)
        return score > 0 ? score - extraStrokes - currentHole.par : nil
    }
    private var esGanadora: Bool {
        guard let neto = neto else { return false }
        return neto < 0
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
            HStack(spacing: 12) {
                Button(action: { showingScoreInput = true }) {
                    HStack {
                        Text(score > 0 ? "\(score)" : "-")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.primary)
                        Text("Golpes")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .frame(width: 80, height: 44)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                }
                .sheet(isPresented: $showingScoreInput) {
                    ScoreInputView(
                        initialScore: score,
                        onScoreSelected: { newScore in
                            onScoreChange(newScore)
                            showingScoreInput = false
                        },
                        onCancel: { showingScoreInput = false }
                    )
                }
                Text("HCJ Pareja: \(hcjPareja)")
                    .font(.caption)
                    .foregroundColor(.gray)
                }
            // Resultado de la pareja para el hoyo actual
            if pair.count == 2 {
                HStack {
                    Spacer()
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(esGanadora ? Color.yellow : (neto != nil ? (neto! < 0 ? Color.green : (neto! == 0 ? Color.blue : Color.red)) : Color.gray.opacity(0.2)))
                            .frame(width: 54, height: 44)
                        HStack(spacing: 4) {
                            if esGanadora {
                                Image(systemName: "trophy.fill")
                                    .foregroundColor(.orange)
                            }
                            Text(neto != nil ? (neto! > 0 ? "+\(neto!)" : "\(neto!)") : "-")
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
    private func calculateHCJ(for player: QuickMatch.Player, isFoursome: Bool) -> Int {
        guard let course = course else { return Int(player.handicap) }
        return HandicapCalculator.calculateHCJ(for: player, course: course, mode: nil)
    }
} 