import SwiftUI

struct LiveScoringIndividualView: View {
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
    var teeColors: [(name: String, color: Color, distance: Int)] {
        guard let currentHole = currentHole else { return [] }
        let usedTeeColors = Set(players.compactMap { $0.teeColor?.lowercased() })
        var result: [(String, Color, Int)] = []
        for (color, distance) in currentHole.distances ?? [:] {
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
            // --- SCORING INDIVIDUAL ---
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Array(players.enumerated()), id: \.offset) { idx, player in
                        PlayerScoreRow(
                            player: player,
                            idx: idx,
                            selectedHoleIndex: selectedHoleIndex,
                            currentHole: currentHole,
                            localMatch: localMatch,
                            scores: $scores,
                            showingScoreInputForPlayer: $showingScoreInputForPlayer
                        )
                    }
                }
                .background(Color.white)
                .cornerRadius(22)
                .shadow(color: AppColors.primary.opacity(0.07), radius: 8, x: 0, y: 3)
                .padding(.horizontal)
                .padding(.top, 8)
            }
            Spacer()
            // Botones inferiores, popups, etc. (igual que antes)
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
                        Task { await saveScores() }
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
                scoringType: localMatch.scoringType,
                isPresented: $showRanking,
                gameMode: localMatch.gameMode,
                course: localMatch.course
            )
        }
        .sheet(isPresented: $showHolePicker) {
            VStack(spacing: 20) {
                Text("Selecciona un hoyo")
                    .font(.headline)
                    .padding(.top, 20)
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 16) {
                        ForEach(0..<(holes.count), id: \ .self) { idx in
                            Button(action: {
                                selectedHoleIndex = idx
                                showHolePicker = false
                                initializeScores()
                            }) {
                                Text("\(idx + 1)")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .frame(width: 40, height: 40)
                                    .background(selectedHoleIndex == idx ? AppColors.primary : Color(.systemGray6))
                                    .foregroundColor(selectedHoleIndex == idx ? .white : .black)
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding()
                }
                Button("Cerrar") {
                    showHolePicker = false
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(AppColors.primary)
                .cornerRadius(14)
                .padding(.horizontal, 40)
                .padding(.bottom, 24)
            }
        }
    }

    // --- Helpers ---
    private func scoreKey(_ player: QuickMatch.Player, _ holeIndex: Int) -> String {
        "\(player.id)-\(holeIndex)"
    }

    private func initializeScores() {
        for player in players {
            let key = scoreKey(player, selectedHoleIndex)
            if let arr = player.scores, let score = arr[String(selectedHoleIndex + 1)] {
                scores[key] = score
            }
        }
    }

    private func getPlayerScore(_ player: QuickMatch.Player, _ holeIndex: Int) -> Int {
        let key = scoreKey(player, holeIndex)
        if let savedScore = scores[key] {
            return savedScore
        }
        if let playerScores = player.scores,
           let score = playerScores[String(holeIndex + 1)] {
            return score
        }
        return 0
    }

    private func allScoresEntered() -> Bool {
        for player in players {
            let key = scoreKey(player, selectedHoleIndex)
            if scores[key] == nil || scores[key] == 0 { return false }
        }
        return true
    }

    private func saveScores() async {
        await MainActor.run { isSaving = true }
        
        do {
            // Actualizar scores en localMatch (modificando el array de jugadores)
            if var playersArray = localMatch.players {
                for (idx, var player) in playersArray.enumerated() {
                    let key = scoreKey(player, selectedHoleIndex)
                    if let score = scores[key] {
                        if player.scores == nil {
                            player.scores = [:]
                        }
                        while player.scores!.count <= selectedHoleIndex {
                            player.scores![String(player.scores!.count + 1)] = 0
                        }
                        player.scores![String(selectedHoleIndex + 1)] = score
                        playersArray[idx] = player
                    }
                }
                localMatch.players = playersArray
            }

            // Guardar en la base de datos
            if var playersArray = localMatch.players, let course = localMatch.course {
                for (idx, var player) in playersArray.enumerated() {
                    let hcj = HandicapCalculator.calculateHCJ(for: player, course: course, mode: localMatch.gameMode)
                    let scoresArr = player.scores ?? [:]
                    
                    // Calcular total_score
                    player.totalScore = scoresArr.values.reduce(0, +)
                    
                    // Calcular puntos stableford y netos SIEMPRE
                    var stablefordPoints: [String: Int] = [:]
                    var totalStableford = 0
                    var netScores: [String: Int] = [:]
                    var totalNet = 0
                    for (holeKey, score) in scoresArr {
                        if let holeNumber = Int(holeKey),
                           let holes = course.holes,
                           holes.indices.contains(holeNumber - 1) {
                            let hole = holes[holeNumber - 1]
                            let extra = ScoringService.shared.calculateExtraStrokes(handicap: hcj, holeIndex: hole.handicapIndex)
                            let netScore = score - extra
                            let points = ScoreCalculation.calculateStablefordScore(par: hole.par, strokes: netScore)
                            stablefordPoints[holeKey] = points
                            totalStableford += points

                            let netScoreForNet = score - extra - hole.par
                            netScores[holeKey] = netScoreForNet
                            totalNet += netScoreForNet
                        }
                    }
                    player.stablefordPoints = stablefordPoints
                    player.totalStableford = totalStableford
                    player.netScores = netScores
                    player.totalNet = totalNet
                    playersArray[idx] = player
                    
                    // Actualizar el jugador en la base de datos
                    let scoresArray = (1...18).map { holeNumber in
                        player.scores?[String(holeNumber)] ?? 0
                    }
                    let stablefordArray = (1...18).map { holeNumber in
                        player.stablefordPoints?[String(holeNumber)] ?? 0
                    }
                    let netScoresArray = (1...18).map { holeNumber in
                        player.netScores?[String(holeNumber)] ?? 0
                    }
                    
                    let playerUpdate = SupabaseService.QuickMatchPlayerUpdate(
                        scores: scoresArray,
                        total_score: player.totalScore ?? 0,
                        stableford_points: stablefordArray,
                        net_scores: netScoresArray,
                        total_stableford: player.totalStableford ?? 0,
                        total_net: player.totalNet ?? 0
                    )
                    try await SupabaseService.shared.updateQuickMatchPlayer(id: player.id, playerData: playerUpdate)
                }
                localMatch.players = playersArray
            }
            
            await MainActor.run { 
                saveMessage = "Scores guardados correctamente"
                isSaving = false
            }
            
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
                saveMessage = "Error al guardar los scores: \(error.localizedDescription)"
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

struct PlayerScoreRow: View {
    let player: QuickMatch.Player
    let idx: Int
    let selectedHoleIndex: Int
    let currentHole: GolfCourse.Hole?
    let localMatch: QuickMatch
    @Binding var scores: [String: Int]
    @Binding var showingScoreInputForPlayer: QuickMatch.Player?
    
    private func scoreKey(_ player: QuickMatch.Player, _ holeIndex: Int) -> String {
        "\(player.id)-\(holeIndex)"
    }
    
    private func getPlayerScore(_ player: QuickMatch.Player, _ holeIndex: Int) -> Int {
        let key = scoreKey(player, holeIndex)
        if let savedScore = scores[key] {
            return savedScore
        }
        if let playerScores = player.scores,
           let score = playerScores[String(holeIndex + 1)] {
            return score
        }
        return 0
    }
    
    var body: some View {
        let score = getPlayerScore(player, selectedHoleIndex)
        let hcj = HandicapCalculator.calculateHCJ(for: player, course: localMatch.course!, mode: localMatch.gameMode)
        let secondaryValue: String? = {
            if let currentHole = currentHole {
                let extraStrokes = ScoringService.shared.calculateExtraStrokes(handicap: hcj, holeIndex: currentHole.handicapIndex)
                let netStrokes = score > 0 ? score - extraStrokes : nil
                if localMatch.scoringType?.name.lowercased() == "stableford" {
                    if let netStrokes = netStrokes {
                        let points = ScoreCalculation.calculateStablefordScore(par: currentHole.par, strokes: netStrokes)
                        return "\(points) pts"
                    }
                    return nil
                } else {
                    if let netStrokes = netStrokes {
                        let neto = netStrokes - currentHole.par
                        return neto > 0 ? "+\(neto)" : "\(neto)"
                    }
                    return nil
                }
            }
            return nil
        }()
        
        VStack {
            PlayerScoreRowMockup(
                player: player,
                currentHole: currentHole,
                score: score,
                hcj: hcj,
                ranking: idx + 1,
                onScoreTap: { showingScoreInputForPlayer = player },
                onScoreChange: { newScore in
                    scores[scoreKey(player, selectedHoleIndex)] = newScore
                },
                scoringType: localMatch.scoringType ?? ScoringType(id: "strokePlay", name: "strokePlay", displayName: "Stroke Play", description: "Stroke Play", createdAt: Date(), updatedAt: Date()),
                secondaryValue: secondaryValue
            )
            .padding(.horizontal)
            .padding(.vertical, 12)
            
            if player.id != localMatch.players?.last?.id {
                Divider().padding(.horizontal, 8)
            }
        }
    }
} 