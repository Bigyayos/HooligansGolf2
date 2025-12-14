import SwiftUI

struct LiveScoringGreensomeView: View {
    @Binding var localMatch: QuickMatch
    let onFinish: (QuickMatch) -> Void
    
    @State private var selectedHoleIndex: Int = 0
    @State private var scores: [String: Int] = [:]
    @State private var showingScoreInputForPlayer: QuickMatch.Player?
    @State private var isSaving = false
    @State private var saveMessage: String?
    @State private var showHolePicker = false
    @State private var showRanking = false
    
    private var players: [QuickMatch.Player] {
        localMatch.players ?? []
    }
    
    private var pairs: [[QuickMatch.Player]] {
        stride(from: 0, to: players.count, by: 2).map {
            Array(players[$0..<min($0 + 2, players.count)])
        }
    }
    
    private var holes: [GolfCourse.Hole] {
        localMatch.course?.holes ?? []
    }
    
    private var currentHole: GolfCourse.Hole? {
        holes.indices.contains(selectedHoleIndex) ? holes[selectedHoleIndex] : nil
    }
    
    private var ganadores: [Int] {
        var mejoresPares: [Int] = []
        var mejorScore: Int?
        
        for (pairIdx, pair) in pairs.enumerated() {
            let score = pair.map { player in
                getPlayerScore(player, selectedHoleIndex)
            }.min() ?? 0
            
            if mejorScore == nil || score < mejorScore! {
                mejorScore = score
                mejoresPares = [pairIdx]
            } else if score == mejorScore {
                mejoresPares.append(pairIdx)
            }
        }
        
        return mejoresPares
    }
    
    private var teeColors: [(name: String, color: Color, distance: Int)] {
        guard let currentHole = currentHole, let distances = currentHole.distances else { return [] }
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
    
    var body: some View {
        VStack(spacing: 0) {
            headerView()
            holeSelectorView()
            ScrollView {
                VStack(spacing: 18) {
                    ForEach(pairs.indices, id: \.self) { idx in
                        GreensomePairRow(
                            pair: pairs[idx],
                            pairIndex: idx,
                            selectedHoleIndex: selectedHoleIndex,
                            scores: scores,
                            localMatch: localMatch,
                            isWinning: ganadores.contains(idx) && ganadores.count == 1,
                            onScoreTap: { showingScoreInputForPlayer = pairs[idx].first }
                        )
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
            Spacer()
            // Barra de acciones inferior igual que Foursome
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
                    scores[scoreKey(player, selectedHoleIndex)] = newScore
                    showingScoreInputForPlayer = nil
                },
                onCancel: { showingScoreInputForPlayer = nil }
            )
        }
        .sheet(isPresented: $showRanking) {
            FinalRankingModal(
                players: players,
                scoringType: localMatch.scoringType ?? ScoringType(id: "", name: "", displayName: "", description: "", createdAt: Date(), updatedAt: Date()),
                isPresented: $showRanking,
                gameMode: localMatch.gameMode ?? GameMode(id: "", name: "", displayName: "", description: "", minPlayers: 2, maxPlayers: 4, createdAt: Date(), updatedAt: Date()),
                course: localMatch.course
            )
        }
    }
    
    private func headerView() -> some View {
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
    }
    
    private func holeSelectorView() -> some View {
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
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(holes.enumerated()), id: \.offset) { index, hole in
                        Button(action: {
                            selectedHoleIndex = index
                            initializeScores()
                        }) {
                            Text("\(hole.holeNumber)")
                                .font(.headline)
                                .foregroundColor(selectedHoleIndex == index ? .white : AppColors.primary)
                                .frame(width: 44, height: 40)
                                .background(selectedHoleIndex == index ? AppColors.primary : Color.white)
                                .cornerRadius(10)
                                .shadow(color: Color.black.opacity(0.1), radius: 2, y: 1)
                        }
                    }
                }
                .padding(.horizontal, 8)
            }
            .frame(height: 40)
            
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
        .padding(.horizontal)
        .padding(.top, 8)
    }
    
    private func initializeScores() {
        for (pairIdx, pair) in pairs.enumerated() {
            if let firstPlayer = pair.first,
               let playerScores = firstPlayer.scores {
                let scoreKey = String(selectedHoleIndex + 1)
                if let score = playerScores[scoreKey], score > 0 {
                    scores["\(pairIdx)-\(selectedHoleIndex)"] = score
                }
            }
        }
    }
    
    private func getPlayerScore(_ player: QuickMatch.Player, _ holeIndex: Int) -> Int {
        _ = scoreKey(player, holeIndex)
        if let pairIdx = pairs.firstIndex(where: { $0.contains(where: { $0.id == player.id }) }) {
            let pairKey = "\(pairIdx)-\(holeIndex)"
            return scores[pairKey] ?? 0
        }
        return 0
    }
    
    private func scoreKey(_ player: QuickMatch.Player, _ holeIndex: Int) -> String {
        if let pairIdx = pairs.firstIndex(where: { $0.contains(where: { $0.id == player.id }) }) {
            return "\(pairIdx)-\(holeIndex)"
        }
        return ""
    }
    
    private func allScoresEntered() -> Bool {
        for (idx, _) in pairs.enumerated() {
            let key = "\(idx)-\(selectedHoleIndex)"
            if scores[key] == nil || scores[key] == 0 {
                return false
            }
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

/// Vista para una fila de pareja en Greensome
private struct GreensomePairRow: View {
    let pair: [QuickMatch.Player]
    let pairIndex: Int
    let selectedHoleIndex: Int
    let scores: [String: Int]
    let localMatch: QuickMatch
    let isWinning: Bool
    let onScoreTap: () -> Void
    
    private var hcjPareja: Int {
        guard let course = localMatch.course, let gameMode = localMatch.gameMode else { return 0 }
        return ScoringService.shared.calculateAdjustedPairHandicap(
            pair: pair,
            course: course,
            mode: gameMode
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