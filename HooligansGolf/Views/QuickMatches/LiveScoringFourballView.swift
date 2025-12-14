import SwiftUI

struct LiveScoringFourballView: View {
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

    var pairs: [[QuickMatch.Player]] {
        stride(from: 0, to: players.count, by: 2).map { idx in
            Array(players.dropFirst(idx).prefix(2))
        }
    }

    /// Calcula la mejor puntuación neta de cada pareja para el hoyo actual.
    /// El resultado es un array donde cada elemento corresponde a una pareja.
    var puntuacionNetaPorHoyo: [Int?] {
        guard let currentHole = currentHole, let course = localMatch.course else {
            return Array(repeating: nil, count: pairs.count)
        }
        
        return pairs.map { pair in
            let netosJugadores = pair.compactMap { player -> Int? in
                let scoreBruto = getPlayerScore(player, selectedHoleIndex)
                guard scoreBruto > 0 else { return nil }
                
                // HCJ ya viene ajustado al 90% desde el HandicapCalculator
                let hcj = HandicapCalculator.calculateHCJ(for: player, course: course, mode: localMatch.gameMode)
                let golpesExtra = ScoringService.shared.calculateExtraStrokes(handicap: hcj, holeIndex: currentHole.handicapIndex)
                
                return scoreBruto - golpesExtra
            }
            // Devolvemos el mejor resultado (el más bajo) de la pareja.
            return netosJugadores.min()
        }
    }

    /// Determina la clasificación general del partido (ej: "2 Up", "1 Down", "AS").
    /// Devuelve un array de strings, uno para cada pareja.
    var clasificacionGeneral: [String] {
        let numeroDeParejas = pairs.count
        guard numeroDeParejas > 1 else { return Array(repeating: "AS", count: numeroDeParejas) }

        var scoresParejas = Array(repeating: 0, count: numeroDeParejas)

        // Recorremos todos los hoyos jugados hasta el momento
        for i in 0..<holes.count {
            let hole = holes[i]
            
            // Calculamos el mejor neto de cada pareja para este hoyo 'i'
            let netosDelHoyo = pairs.map { pair -> Int? in
                let netos = pair.compactMap { player -> Int? in
                    let score = getPlayerScore(player, i)
                    guard score > 0 else { return nil }
                    let hcj = HandicapCalculator.calculateHCJ(for: player, course: localMatch.course!, mode: localMatch.gameMode)
                    let golpesExtra = ScoringService.shared.calculateExtraStrokes(handicap: hcj, holeIndex: hole.handicapIndex)
                    return score - golpesExtra
                }
                return netos.min()
            }
            
            // Si no hay scores para este hoyo, lo saltamos
            guard !netosDelHoyo.compactMap({ $0 }).isEmpty else { continue }
            
            // Encontramos el mejor score neto del hoyo
            if let mejorNetoDelHoyo = netosDelHoyo.compactMap({ $0 }).min() {
                // Buscamos si una o más parejas empataron con el mejor score
                let ganadoresDelHoyo = netosDelHoyo.indices.filter { netosDelHoyo[$0] == mejorNetoDelHoyo }
                
                // Si solo hay un ganador, ajustamos la puntuación. Si hay empate, no hay cambios.
                if ganadoresDelHoyo.count == 1, let ganadorIdx = ganadoresDelHoyo.first {
                    for j in 0..<numeroDeParejas {
                        if j == ganadorIdx {
                            scoresParejas[j] += 1 // Gana el hoyo
                        } else {
                            scoresParejas[j] -= 1 // Pierden contra el ganador
                        }
                    }
                }
            }
        }

        // Convertimos los scores a formato "Up", "Down", "AS"
        // Esta es una simplificación. Para N parejas, mostramos el score relativo.
        // Aquí asumimos 2 parejas para Up/Down.
        if numeroDeParejas == 2 {
            let diff = scoresParejas[0] - scoresParejas[1]
            if diff > 0 {
                return ["\(diff / 2) Up", "\(diff / 2) Down"]
            } else if diff < 0 {
                return ["\(-diff / 2) Down", "\(-diff / 2) Up"]
            } else {
                return ["AS", "AS"]
            }
        }
        
        // Para más de 2 parejas, simplemente devolvemos el score.
        return scoresParejas.map { "\($0)" }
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
            // --- SCORING AGRUPADO POR PAREJAS EN FOURBALL ---
            ScrollView {
                VStack(spacing: 18) {
                    ForEach(Array(pairs.enumerated()), id: \.offset) { pairIdx, pair in
                        let course = localMatch.course
                        
                        // Determinar si la pareja va ganando el hoyo actual
                        let esGanadoraDelHoyo: Bool = {
                            let netosDelHoyo = puntuacionNetaPorHoyo
                            if let mejorNeto = netosDelHoyo.compactMap({ $0 }).min(),
                               let miNeto = netosDelHoyo[pairIdx],
                               miNeto == mejorNeto {
                                // Es ganadora si su neto es el mejor y no hay empate
                                return netosDelHoyo.filter({ $0 == mejorNeto }).count == 1
                            } else {
                                return false
                            }
                        }()
                        
                        let playerScoresDict = Dictionary(uniqueKeysWithValues: pair.map { ($0, getPlayerScore($0, selectedHoleIndex)) })
                        
                        PairScoringCard(
                            pairIndex: pairIdx,
                            pair: pair,
                            course: course,
                            hcjPareja: 0, // HCJ de pareja no es relevante en Fourball, cada jugador usa el suyo
                            isWinning: esGanadoraDelHoyo,
                            scoringType: "individual", // En Fourball cada jugador anota su resultado
                            score: 0,
                            generalClassification: clasificacionGeneral[pairIdx], // Pasamos la clasificación general
                            onScoreTap: nil,
                            playerScores: playerScoresDict,
                            onPlayerScoreTap: { player in showingScoreInputForPlayer = player }
                        )
                    }
                }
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
                scoringType: localMatch.scoringType,
                isPresented: $showRanking,
                gameMode: localMatch.gameMode,
                course: localMatch.course
            )
        }
    }
    // --- Helpers ---
    private func scoreKey(_ player: QuickMatch.Player, _ holeIndex: Int) -> String {
        "\(player.id)-\(holeIndex)"
    }

    private func initializeScores() {
        for player in players {
            let key = scoreKey(player, selectedHoleIndex)
            if let playerScores = player.scores {
                let scoreKey = String(selectedHoleIndex + 1)
                if let score = playerScores[scoreKey] {
                    scores[key] = score
                }
            }
        }
    }

    private func getPlayerScore(_ player: QuickMatch.Player, _ holeIndex: Int) -> Int {
        let key = scoreKey(player, holeIndex)
        if let savedScore = scores[key] {
            return savedScore
        }
        if let playerScores = player.scores {
            let scoreKey = String(holeIndex + 1)
            return playerScores[scoreKey] ?? 0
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
                        let scoreKey = String(selectedHoleIndex + 1)
                        player.scores![scoreKey] = score
                        playersArray[idx] = player
                    }
                }
                localMatch.players = playersArray
            }

            // Guardar en la base de datos
            if var playersArray = localMatch.players, let course = localMatch.course, let scoringType = localMatch.scoringType {
                for (idx, var player) in playersArray.enumerated() {
                    let hcj = HandicapCalculator.calculateHCJ(for: player, course: course, mode: localMatch.gameMode)
                    let scoresDict = player.scores ?? [:]
                    // Calcular total_score
                    player.totalScore = scoresDict.values.reduce(0, +)
                    // Calcular puntos stableford y netos SIEMPRE
                    var stablefordPoints: [String: Int] = [:]
                    var totalStableford = 0
                    var netScores: [String: Int] = [:]
                    var totalNet = 0
                    for (holeKey, score) in scoresDict {
                        if let holeNumber = Int(holeKey), let holes = course.holes, holes.indices.contains(holeNumber - 1) {
                            let hole = holes[holeNumber - 1]
                            let extra = ScoringService.shared.calculateExtraStrokes(handicap: Int(hcj), holeIndex: hole.handicapIndex)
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
                    // Guardar en la base de datos
                    let playerUpdate = SupabaseService.QuickMatchPlayerUpdate(
                        scores: Array(scoresDict.values),
                        total_score: player.totalScore ?? 0,
                        stableford_points: Array(stablefordPoints.values),
                        net_scores: Array(netScores.values),
                        total_stableford: player.totalStableford ?? 0,
                        total_net: player.totalNet ?? 0
                    )
                    try? await SupabaseService.shared.updateQuickMatchPlayer(id: player.id, playerData: playerUpdate)
                    playersArray[idx] = player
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