import SwiftUI

struct LiveScoringScrambleView: View {
    @Binding var localMatch: QuickMatch
    let onFinish: (QuickMatch) -> Void
    
    @State private var selectedHoleIndex: Int = 0
    @State private var scores: [String: Int] = [:]
    @State private var showingScoreInputForPair: Int?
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
        
        for (pairIdx, _) in pairs.enumerated() {
            let pairScoreKey = "\(pairIdx)-\(selectedHoleIndex)"
            let score = scores[pairScoreKey] ?? 0
            
            if score == 0 { continue } // Saltar parejas sin score
            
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
            // --- SCORING AGRUPADO POR PAREJAS EN SCRAMBLE ---
            ScrollView {
                VStack(spacing: 18) {
                    ForEach(Array(pairs.enumerated()), id: \.offset) { pairIdx, pair in
                        ScramblePair(
                            pair: pair,
                            pairIndex: pairIdx,
                            scores: scores,
                            selectedHoleIndex: selectedHoleIndex,
                            onScoreTap: {
                                showingScoreInputForPair = pairIdx
                            },
                            isWinning: ganadores.contains(pairIdx) && ganadores.count == 1,
                            localMatch: localMatch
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
        .sheet(isPresented: Binding(
            get: { showingScoreInputForPair != nil },
            set: { if !$0 { showingScoreInputForPair = nil } }
        )) {
            if let pairIdx = showingScoreInputForPair {
                ScoreInputView(
                    initialScore: getPairScore(pairIdx),
                    onScoreSelected: { newScore in
                        scores["\(pairIdx)-\(selectedHoleIndex)"] = newScore
                        showingScoreInputForPair = nil
                    },
                    onCancel: { showingScoreInputForPair = nil }
                )
            }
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
    
    // --- Scoring Logic ---
    private func saveScores() async {
        await MainActor.run { isSaving = true }
        
        do {
            // En Scramble, ambos jugadores de la pareja deben tener el mismo score
            // (el mejor score de la pareja para ese hoyo)
            for (pairIdx, pair) in pairs.enumerated() {
                let pairScoreKey = "\(pairIdx)-\(selectedHoleIndex)"
                guard let pairScore = scores[pairScoreKey], pairScore > 0 else { continue }
                
                // Asignar el mismo score a ambos jugadores de la pareja
                for player in pair {
                    if let playerIndex = localMatch.players?.firstIndex(where: { $0.id == player.id }) {
                        if localMatch.players![playerIndex].scores == nil {
                            localMatch.players![playerIndex].scores = [:]
                        }
                        if let playerScores = localMatch.players![playerIndex].scores,
                           let _ = playerScores[String(selectedHoleIndex + 1)] {
                            localMatch.players![playerIndex].scores![String(selectedHoleIndex + 1)] = pairScore
                        }
                    }
                }
            }
            
            // Guardar en la base de datos
            let updatedMatch = try await ScoringService.savePairScoresAndFinalizeMatch(
                localMatch: localMatch,
                scores: scores,
                selectedHoleIndex: selectedHoleIndex,
                pairs: pairs
            )
            
            // Actualizar el localMatch con los datos actualizados
            await MainActor.run {
                localMatch = updatedMatch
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
    
    // --- Helpers ---
    private func initializeScores() {
        // En Scramble, inicializamos los scores por pareja
        for (pairIdx, pair) in pairs.enumerated() {
            let pairScoreKey = "\(pairIdx)-\(selectedHoleIndex)"
            
            // Buscar si ya existe un score para esta pareja en este hoyo
            if let existingScore = scores[pairScoreKey], existingScore > 0 {
                continue // Ya existe un score para esta pareja
            }
            
            // Si no existe, buscar en los scores de los jugadores
            var pairScore: Int = 0
            for player in pair {
                if let playerScores = player.scores,
                   let score = playerScores[String(selectedHoleIndex + 1)],
                   score > 0 {
                    pairScore = score
                    break // Usar el primer score válido encontrado
                }
            }
            
            if pairScore > 0 {
                scores[pairScoreKey] = pairScore
            }
        }
    }
    
    private func allScoresEntered() -> Bool {
        // En Scramble, verificamos que cada pareja tenga un score válido
        for (pairIdx, _) in pairs.enumerated() {
            let pairScoreKey = "\(pairIdx)-\(selectedHoleIndex)"
            if scores[pairScoreKey] == nil || scores[pairScoreKey] == 0 { 
                return false 
            }
        }
        return true
    }
    
    private func getPairScore(_ pairIdx: Int) -> Int {
        let pairScoreKey = "\(pairIdx)-\(selectedHoleIndex)"
        return scores[pairScoreKey] ?? 0
    }
    
    private func finalizeMatch() async {
        await MainActor.run { isSaving = true }
        
        do {
            // 1. Asegurar que todos los scores estén guardados en el estado local
            // Recorrer todos los hoyos y guardar los scores de cada pareja
            for holeIndex in 0..<holes.count {
                for (pairIdx, pair) in pairs.enumerated() {
                    let pairScoreKey = "\(pairIdx)-\(holeIndex)"
                    guard let pairScore = scores[pairScoreKey], pairScore > 0 else { continue }
                    
                    // Asignar el mismo score a ambos jugadores de la pareja
                    for player in pair {
                        if let playerIndex = localMatch.players?.firstIndex(where: { $0.id == player.id }) {
                            if localMatch.players![playerIndex].scores == nil {
                                localMatch.players![playerIndex].scores = [:]
                            }
                            if let playerScores = localMatch.players![playerIndex].scores,
                               let _ = playerScores[String(holeIndex + 1)] {
                                localMatch.players![playerIndex].scores![String(holeIndex + 1)] = pairScore
                                print("🔍 [DEBUG] Score actualizado: Jugador \(localMatch.players![playerIndex].name) - Hoyo \(holeIndex + 1): \(pairScore)")
                            }
                        }
                    }
                }
            }
            
            // 2. Verificar que todos los scores estén completos antes de finalizar
            let allScoresComplete = localMatch.players?.allSatisfy { player in
                let playerScores = player.scores ?? [:]
                let hasCompleteScores = playerScores.count == holes.count
                let hasValidScores = !playerScores.values.contains(0)
                print("🔍 [DEBUG] Verificación final: \(player.name) - \(playerScores.count)/\(holes.count) hoyos, válidos: \(hasValidScores)")
                return hasCompleteScores && hasValidScores
            } ?? false
            
            guard allScoresComplete else {
                throw APIError.serverError(message: "No se puede finalizar el partido: faltan scores por completar.")
            }
            
            // 3. Guardar todos los scores en la base de datos usando el servicio
            // Nota: savePairScoresAndFinalizeMatch solo guarda el hoyo actual, 
            // pero ya hemos actualizado todos los scores en el estado local
            let updatedMatch = try await ScoringService.savePairScoresAndFinalizeMatch(
                localMatch: localMatch,
                scores: scores,
                selectedHoleIndex: selectedHoleIndex,
                pairs: pairs
            )
            
            // Actualizar el localMatch con los datos actualizados
            await MainActor.run {
                localMatch = updatedMatch
            }
            
            // 4. Finalizar el partido (marcar como completed)
            try await ScoringService.finalizeMatch(match: localMatch)
            
            await MainActor.run { 
                saveMessage = "¡Partido finalizado exitosamente!"
                isSaving = false
            }
            
            // Mostrar la clasificación final
            await MainActor.run { showRanking = true }
            
        } catch {
            await MainActor.run { 
                saveMessage = "Error al finalizar el partido: \(error.localizedDescription)"
                isSaving = false
            }
        }
    }
} 