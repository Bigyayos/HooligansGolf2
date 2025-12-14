import SwiftUI

struct LiveScoringFoursomeView: View {
    var match: QuickMatch
    var onFinish: (QuickMatch) -> Void
    @State private var localMatch: QuickMatch
    @State private var currentHoleIndex: Int = 0
    @State private var scores: [String: Int] = [:]
    @State private var isSaving = false
    @State private var saveMessage: String?
    @State private var showingScoreInputForPlayer: QuickMatch.Player? = nil
    @State private var selectedHoleIndex: Int = 0
    @State private var showHolePicker = false
    @State private var showRanking = false
    @Environment(\.presentationMode) var presentationMode

    init(match: QuickMatch, onFinish: @escaping (QuickMatch) -> Void) {
        self.match = match
        self.onFinish = onFinish
        _localMatch = State(initialValue: match)
    }

    var holes: [GolfCourse.Hole] { localMatch.course?.holes ?? [] }
    var players: [QuickMatch.Player] { localMatch.players ?? [] }
    var currentHole: GolfCourse.Hole? { holes.indices.contains(selectedHoleIndex) ? holes[selectedHoleIndex] : nil }
    private var teeColors: [(name: String, color: Color, distance: Int)] {
        guard let currentHole = currentHole,
              let distances = currentHole.distances else { return [] }
        let usedTeeColors = Set(players.compactMap { $0.teeColor?.lowercased() })
        var result: [(String, Color, Int)] = []
        for (color, distance) in distances {
            if usedTeeColors.contains(color.lowercased()) {
                let swiftColor: Color = colorForTee(color)
                result.append((color.capitalized, swiftColor, distance))
            }
        }
        return result
    }

    var pairs: [[QuickMatch.Player]] {
        stride(from: 0, to: players.count, by: 2).map { idx in
            Array(players.dropFirst(idx).prefix(2))
        }
    }
    var netosPorPareja: [Int?] {
        pairs.map { pair in
            if let currentHole = currentHole, pair.count == 2 {
                if let course = localMatch.course {
                    let hcjPareja = ScoringService.shared.calculateAdjustedPairHandicap(
                        pair: pair,
                        course: course,
                        mode: localMatch.gameMode
                    )
                    let score = getPairScore(pairs.firstIndex(of: pair)!, selectedHoleIndex)
                    
                    if let scoringType = localMatch.scoringType {
                        switch scoringType.name.lowercased() {
                        case "stableford":
                            let extraStrokes = ScoringService.shared.calculateExtraStrokes(handicap: hcjPareja, holeIndex: currentHole.handicapIndex)
                            let netScore = score - extraStrokes
                            let points = ScoreCalculation.calculateStablefordScore(par: currentHole.par, strokes: netScore)
                            return score > 0 ? points : nil
                        case "matchplay":
                            return score > 0 ? score : nil
                        default:
                            // Stroke play
                            let extraStrokes = ScoringService.shared.calculateExtraStrokes(handicap: hcjPareja, holeIndex: currentHole.handicapIndex)
                            return score > 0 ? score - extraStrokes - currentHole.par : nil
                        }
                    } else {
                        // Por defecto, stroke play
                        let extraStrokes = ScoringService.shared.calculateExtraStrokes(handicap: hcjPareja, holeIndex: currentHole.handicapIndex)
                        return score > 0 ? score - extraStrokes - currentHole.par : nil
                    }
                }
            }
            return nil
        }
    }
    var minNeto: Int? { netosPorPareja.compactMap { $0 }.min() }
    var ganadores: [Int] {
        netosPorPareja.enumerated().compactMap { idx, neto in
            (neto != nil && neto == minNeto) ? idx : nil
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Cabecera
            HStack(alignment: .center, spacing: 18) {
                Button(action: { showHolePicker = true }) {
                    VStack(spacing: 2) {
                        Text("HOYO")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        Text("\(selectedHoleIndex + 1)")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .frame(width: 64, height: 90)
                    .background(AppColors.primary)
                    .cornerRadius(18)
                    .shadow(color: AppColors.primary.opacity(0.10), radius: 4, x: 0, y: 2)
                }
                .buttonStyle(PlainButtonStyle())
                if let currentHole = currentHole {
                    HoleInfoBox(currentHole: currentHole, teeColors: teeColors)
                        .frame(height: 90)
                        .padding(.leading, 8)
                }
            }
            .frame(height: 90)
            .padding(14)
            .background(Color(.systemBackground))
            .cornerRadius(18)
            .shadow(color: AppColors.primary.opacity(0.06), radius: 8, x: 0, y: 3)
            .padding(.horizontal)
            .padding(.top, 10)
            Spacer().frame(height: 8)
            // --- SCORING AGRUPADO POR PAREJAS EN FOURSOME ---
            ScrollView {
                VStack(spacing: 18) {
                    ForEach(Array(pairs.enumerated()), id: \.offset) { pairIdx, pair in
                        FoursomePairRow(
                            pair: pair,
                            pairIndex: pairIdx,
                            selectedHoleIndex: selectedHoleIndex,
                            scores: scores,
                            localMatch: localMatch,
                            isWinning: ganadores.contains(pairIdx) && ganadores.count == 1,
                            onScoreTap: { showingScoreInputForPlayer = pair.first }
                        )
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
            Spacer()
            // Botones inferiores, popups, etc.
            HStack(spacing: 16) {
                Button(action: { showRanking = true }) {
                    HStack {
                        Image(systemName: "trophy.fill")
                        Text("Clasificación")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 150, height: 40)
                    .background(AppColors.accent)
                    .cornerRadius(12)
                    .shadow(color: AppColors.accent.opacity(0.13), radius: 6, x: 0, y: 2)
                }
                HStack(spacing: 0) {
                    Button(action: {
                        if selectedHoleIndex > 0 {
                            selectedHoleIndex -= 1
                            initializeScores()
                        }
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(.white)
                            .frame(width: 44, height: 40)
                            .background(AppColors.accent)
                            .opacity(selectedHoleIndex == 0 ? 0.4 : 1.0)
                    }
                    .cornerRadius(10, corners: [.topLeft, .bottomLeft])
                    .disabled(selectedHoleIndex == 0)
                    Button(action: {
                        if selectedHoleIndex < holes.count - 1 {
                            selectedHoleIndex += 1
                            initializeScores()
                        }
                    }) {
                        Image(systemName: "chevron.right")
                            .font(.title2)
                            .foregroundColor(.white)
                            .frame(width: 44, height: 40)
                            .background(AppColors.accent)
                            .opacity(selectedHoleIndex == holes.count - 1 ? 0.4 : 1.0)
                    }
                    .cornerRadius(10, corners: [.topRight, .bottomRight])
                    .disabled(selectedHoleIndex == holes.count - 1)
                }
                if allScoresEntered() {
                    Button(action: {
                        Task {
                            await saveScores()
                        }
                    }) {
                        if isSaving {
                            ProgressView()
                                .frame(width: 100, height: 40)
                        } else {
                            Text("Guardar")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 100, height: 40)
                                .background(AppColors.primary)
                                .cornerRadius(12)
                                .shadow(color: AppColors.primary.opacity(0.13), radius: 6, x: 0, y: 2)
                        }
                    }
                    .disabled(isSaving)
                }
                
                // Botón para finalizar partido cuando todos los hoyos estén completos
                if ScoringService.isMatchReadyToFinalize(match: localMatch) {
                    Button(action: {
                        Task {
                            await finalizeMatch()
                        }
                    }) {
                        if isSaving {
                            ProgressView()
                                .frame(width: 150, height: 40)
                        } else {
                            Text("Finalizar Partido")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 150, height: 40)
                                .background(AppColors.success)
                                .cornerRadius(12)
                                .shadow(color: AppColors.success.opacity(0.13), radius: 6, x: 0, y: 2)
                        }
                    }
                    .disabled(isSaving)
                }
            }
            .padding(.bottom, 10)
            if let msg = saveMessage {
                Text(msg)
                    .foregroundColor(AppColors.success)
                    .padding(.bottom, 4)
            }
        }
        .onAppear { initializeScores() }
        .sheet(item: $showingScoreInputForPlayer) { player in
            ScoreInputView(
                initialScore: getPlayerScore(player, selectedHoleIndex),
                onScoreSelected: { newScore in
                    // Encontrar el índice del jugador en la lista de jugadores
                    if let playerIndex = players.firstIndex(of: player) {
                        let pairIndex = playerIndex / 2 // Cada pareja tiene 2 jugadores
                        scores[scoreKey(pairIndex, selectedHoleIndex)] = newScore
                    }
                    showingScoreInputForPlayer = nil
                },
                onCancel: { showingScoreInputForPlayer = nil }
            )
        }
        .sheet(isPresented: $showRanking) {
            FinalRankingModal(
                players: players,
                scoringType: localMatch.scoringType,
                isPresented: $showRanking,
                gameMode: localMatch.gameMode,
                course: localMatch.course
        )
        }
    }

    private func getPairScore(_ pairIndex: Int, _ holeIndex: Int) -> Int {
        let key = scoreKey(pairIndex, holeIndex)
        if let savedScore = scores[key] {
            return savedScore
        }
        if let firstPlayer = pairs[pairIndex].first,
           let playerScores = firstPlayer.scores,
           let score = playerScores[String(holeIndex + 1)] {
            return score
        }
        return 0
    }

    private func scoreKey(_ pairIndex: Int, _ holeIndex: Int) -> String {
        return "\(pairIndex)-\(holeIndex)"
    }

    private func initializeScores() {
        for (pairIdx, pair) in pairs.enumerated() {
            if let firstPlayer = pair.first,
               let playerScores = firstPlayer.scores,
               let score = playerScores[String(selectedHoleIndex + 1)] {
                if score > 0 {
                    scores[scoreKey(pairIdx, selectedHoleIndex)] = score
                }
            }
        }
    }

    private func getPlayerScore(_ player: QuickMatch.Player, _ holeIndex: Int) -> Int {
        if let playerScores = player.scores,
           let score = playerScores[String(holeIndex + 1)] {
            return score
        }
        return 0
    }

    private func allScoresEntered() -> Bool {
        // Ahora comprobamos que cada pareja tenga score para el hoyo
        for idx in 0..<pairs.count {
            if scores["\(idx)-\(selectedHoleIndex)"] == nil || scores["\(idx)-\(selectedHoleIndex)"] == 0 { return false }
        }
        return true
    }

    private func saveScores() async {
        await MainActor.run { isSaving = true }
        
        do {
            _ = try await ScoringService.savePairScoresAndFinalizeMatch(
                localMatch: localMatch,
                scores: scores,
                selectedHoleIndex: selectedHoleIndex,
                pairs: pairs
            )
            
            await MainActor.run { 
                saveMessage = "Scores guardados correctamente"
                isSaving = false
            }
            
            // Navegar al siguiente hoyo o finalizar
            if selectedHoleIndex < holes.count - 1 {
                await MainActor.run {
                    selectedHoleIndex += 1
                    initializeScores()
                }
            } else {
                // Al llegar al último hoyo, mostrar mensaje pero no finalizar automáticamente
                await MainActor.run {
                    saveMessage = "Todos los hoyos completados. Puedes finalizar el partido cuando estés listo."
                }
            }
        } catch {
            await MainActor.run { 
                saveMessage = "Error al guardar: \(error.localizedDescription)"
                isSaving = false
            }
        }
    }

    private func finalizeMatch() async {
        await MainActor.run { isSaving = true }
        
        do {
            try await ScoringService.finalizeMatch(match: localMatch)
            
            await MainActor.run { 
                saveMessage = "¡Partido finalizado exitosamente!"
                isSaving = false
            }
            
            // Mostrar la clasificación final y luego volver al detalle del partido
            await MainActor.run { showRanking = true }
            
        } catch {
            await MainActor.run { 
                saveMessage = "Error al finalizar el partido: \(error.localizedDescription)"
                isSaving = false
            }
        }
    }
}

/// Vista para una fila de pareja en Foursome
private struct FoursomePairRow: View {
    let pair: [QuickMatch.Player]
    let pairIndex: Int
    let selectedHoleIndex: Int
    let scores: [String: Int]
    let localMatch: QuickMatch
    let isWinning: Bool
    let onScoreTap: () -> Void
    
    private var hcjPareja: Int {
        guard let course = localMatch.course else { return 0 }
        return ScoringService.shared.calculateAdjustedPairHandicap(
            pair: pair,
            course: course,
            mode: localMatch.gameMode
        )
    }
    
    private var pairScore: Int {
        scores["\(pairIndex)-\(selectedHoleIndex)"] ?? 0
    }
    
    private var scoringInfo: (type: String, value: String) {
        guard let scoringType = localMatch.scoringType,
              let course = localMatch.course,
              let currentHole = course.holes?.first(where: { $0.holeNumber == selectedHoleIndex + 1 }) else {
            return ("conjunto", "\(pairScore)")
        }
        
        switch scoringType.name.lowercased() {
        case "stableford":
            let extraStrokes = ScoringService.shared.calculateExtraStrokes(handicap: hcjPareja, holeIndex: currentHole.handicapIndex)
            let netScore = pairScore - extraStrokes
            let points = ScoreCalculation.calculateStablefordScore(par: currentHole.par, strokes: netScore)
            return ("stableford", "\(points) ptos")
        case "matchplay":
            return ("matchplay", "\(pairScore)")
        default:
            return ("conjunto", "\(pairScore)")
        }
    }
    
    var body: some View {
        PairScoringCard(
            pairIndex: pairIndex,
            pair: pair,
            course: localMatch.course,
            hcjPareja: hcjPareja,
            isWinning: isWinning,
            scoringType: scoringInfo.type,
            score: pairScore,
            generalClassification: scoringInfo.value,
            onScoreTap: onScoreTap,
            playerScores: nil,
            onPlayerScoreTap: nil
        )
    }
} 