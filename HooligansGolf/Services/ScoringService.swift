import Foundation

class ScoringService {
    static let shared = ScoringService()
    
    private init() {}
    
    // MARK: - Handicap Adjustments
    
    func calculatePlayingHandicap(handicap: Double, isCompetition: Bool = true) -> Int {
        // Por defecto usamos 95% para competición
        let handicapPercentage = isCompetition ? 0.95 : 1.0
        return Int(round(handicap * handicapPercentage))
    }
    
    func calculateMatchPlayHandicapDifference(playerHandicap: Double, opponentHandicap: Double) -> Int {
        // En Match Play, el jugador con handicap más alto recibe el 100% de la diferencia
        return Int(round(max(playerHandicap - opponentHandicap, 0)))
    }
    
    // MARK: - Stableford Scoring
    
    func calculateStablefordPoints(
        grossScore: Int,
        par: Int,
        holeHandicapIndex: Int,
        playerHandicap: Int
    ) -> Int {
        // Calcular puntos extra por hándicap para este hoyo
        let extraStrokes = calculateExtraStrokes(
            handicap: playerHandicap,
            holeIndex: holeHandicapIndex
        )
        
        // Calcular el score neto (gross - extras por hándicap)
        let netScore = grossScore - extraStrokes
        
        // Calcular diferencia con respecto al par
        let scoreToPar = netScore - par
        
        // Asignar puntos según tabla Stableford
        switch scoreToPar {
        case ...(-3): return 5 // Albatros o mejor
        case -2: return 4      // Eagle
        case -1: return 3      // Birdie
        case 0: return 2       // Par
        case 1: return 1       // Bogey
        default: return 0      // Doble bogey o peor
        }
    }
    
    // MARK: - Contra Par Scoring
    
    func calculateContraParPoints(
        grossScore: Int,
        par: Int,
        holeHandicapIndex: Int,
        playerHandicap: Int
    ) -> Int {
        let extraStrokes = calculateExtraStrokes(
            handicap: playerHandicap,
            holeIndex: holeHandicapIndex
        )
        let netScore = grossScore - extraStrokes
        let scoreToPar = netScore - par
        
        switch scoreToPar {
        case ..<0: return 1    // Bajo par
        case 0: return 0       // Par
        default: return -1     // Sobre par
        }
    }
    
    // MARK: - Helper Methods
    
    func calculateExtraStrokes(handicap: Int, holeIndex: Int) -> Int {
        // Si el hándicap es 18 o menos, se da un golpe extra en los hoyos
        // con índice de hándicap menor o igual al hándicap del jugador
        if handicap <= 18 {
            return holeIndex <= handicap ? 1 : 0
        }
        
        // Para hándicaps mayores de 18, primero se da un golpe en cada hoyo
        // y luego se reparte un golpe adicional según el mismo criterio
        let extraStrokes = handicap - 18
        let baseStrokes = 1
        let additionalStrokes = holeIndex <= extraStrokes ? 1 : 0
        
        return baseStrokes + additionalStrokes
    }
    
    /// Calcula el hándicap de juego ajustado para una pareja según la modalidad.
    /// - Parameters:
    ///   - pair: Un array con los dos jugadores de la pareja.
    ///   - course: El campo de golf donde se juega.
    ///   - mode: El modo de juego.
    /// - Returns: El hándicap de la pareja, ajustado según las reglas de la modalidad.
    func calculateAdjustedPairHandicap(pair: [QuickMatch.Player], course: GolfCourse, mode: GameMode?) -> Int {
        guard pair.count == 2, let modeName = mode?.name.lowercased().replacingOccurrences(of: "_", with: "-") else {
            return 0
        }

        // 1. Calcular el HCJ individual (100%) para cada jugador.
        let hcj1 = HandicapCalculator.calculateHCJ(for: pair[0], course: course)
        let hcj2 = HandicapCalculator.calculateHCJ(for: pair[1], course: course)

        // 2. Aplicar la fórmula específica de la modalidad.
        switch modeName {
        case "foursome":
            // 50% de la suma de los HCJ individuales.
            return Int(round((Double(hcj1) + Double(hcj2)) * 0.5))
        
        case "greensome":
            // 60% del HCJ más bajo + 40% del más alto.
            let menor = min(hcj1, hcj2)
            let mayor = max(hcj1, hcj2)
            return Int(round(Double(menor) * 0.6 + Double(mayor) * 0.4))
            
        case "greensome-chapman", "chapman", "greensomechapman":
            // La regla es la misma que para Greensome.
            let menor = min(hcj1, hcj2)
            let mayor = max(hcj1, hcj2)
            return Int(round(Double(menor) * 0.6 + Double(mayor) * 0.4))
            
        case "scramble":
            // En Scramble, se usa el 35% del hándicap más bajo + 15% del más alto
            let menor = min(hcj1, hcj2)
            let mayor = max(hcj1, hcj2)
            return Int(round(Double(menor) * 0.35 + Double(mayor) * 0.15))

        default:
            // Para otras modalidades (como Fourball o Individual), el handicap no se combina.
            // Esta función devuelve 0, ya que el handicap se calcula por jugador.
            return 0
        }
    }
    
    // MARK: - Total Scoring
    
    func calculateTotalStablefordPoints(
        scores: [Int?],
        course: GolfCourse,
        playerHandicap: Int
    ) -> Int {
        var total = 0
        
        for (index, score) in scores.enumerated() {
            guard let score = score,
                  let hole = course.holes?.first(where: { $0.id == String(index + 1) }) else {
                continue
            }
            
            let points = calculateStablefordPoints(
                grossScore: score,
                par: hole.par,
                holeHandicapIndex: hole.handicapIndex,
                playerHandicap: playerHandicap
            )
            
            total += points
        }
        
        return total
    }

    // MARK: - Generic Score Saving for Pair-based Matches

    static func savePairScoresAndFinalizeMatch(
        localMatch: QuickMatch,
        scores: [String: Int],
        selectedHoleIndex: Int,
        pairs: [[QuickMatch.Player]]
    ) async throws -> QuickMatch {
        guard var playersArray = localMatch.players, let course = localMatch.course else {
            throw APIError.serverError(message: "Datos del partido incompletos.")
        }

        print("🔍 [DEBUG] savePairScoresAndFinalizeMatch - Iniciando guardado")
        print("  - Partido ID: \(localMatch.id)")
        print("  - Hoyo seleccionado: \(selectedHoleIndex)")
        print("  - Total hoyos: \(course.holes?.count ?? 18)")
        print("  - Pairs: \(pairs.count)")

        // 1. Guardar el score del hoyo actual para ambos jugadores de cada pareja
        for (pairIdx, pair) in pairs.enumerated() {
            let pairScoreKey = "\(pairIdx)-\(selectedHoleIndex)"
            guard let score = scores[pairScoreKey], score > 0 else { 
                print("  - Pair \(pairIdx): Score no válido o faltante")
                continue 
            }

            print("  - Pair \(pairIdx): Score \(score) para hoyo \(selectedHoleIndex)")

            for player in pair {
                if let playerIndex = playersArray.firstIndex(where: { $0.id == player.id }) {
                    var mutablePlayer = playersArray[playerIndex]
                    if mutablePlayer.scores == nil {
                        mutablePlayer.scores = [:]
                    }
                    let scoreKey = String(selectedHoleIndex + 1)
                    mutablePlayer.scores![scoreKey] = score
                    print("    * Jugador \(mutablePlayer.name): Score \(score) guardado en hoyo \(scoreKey)")
                    playersArray[playerIndex] = mutablePlayer
                }
            }
        }

        // 2. Crear una copia actualizada del localMatch
        var updatedMatch = localMatch
        updatedMatch.players = playersArray

        // 3. Actualizar la base de datos usando los scores actualizados
        for player in playersArray {
            let playerScores = player.scores ?? [:]
            print("  - Jugador \(player.name): Scores actuales: \(playerScores)")
            
            // Calcular puntuación según el tipo de scoring
            var stablefordPoints: [Int] = []
            var totalStableford = 0
            var netScores: [Int] = []
            var totalNet = 0
            
            if let scoringType = localMatch.scoringType, let course = localMatch.course {
                for (holeKey, score) in playerScores {
                    if score > 0, let holeNumber = Int(holeKey), let holes = course.holes, holes.indices.contains(holeNumber - 1) {
                        let hole = holes[holeNumber - 1]
                        
                        // En modalidades por parejas, usar el HCJ de la pareja
                        let hcj: Int
                        if let pair = pairs.first(where: { $0.contains(where: { $0.id == player.id }) }) {
                            hcj = ScoringService.shared.calculateAdjustedPairHandicap(
                                pair: pair,
                                course: course,
                                mode: localMatch.gameMode
                            )
                        } else {
                            hcj = HandicapCalculator.calculateHCJ(for: player, course: course, mode: localMatch.gameMode)
                        }
                        
                        let extra = ScoringService.shared.calculateExtraStrokes(handicap: hcj, holeIndex: hole.handicapIndex)
                        
                        switch scoringType.name.lowercased() {
                        case "stableford":
                            let netScore = score - extra
                            let points = ScoreCalculation.calculateStablefordScore(par: hole.par, strokes: netScore)
                            stablefordPoints.append(points)
                            totalStableford += points
                            
                            // También calcular neto para compatibilidad
                            let netScoreForNet = score - extra - hole.par
                            netScores.append(netScoreForNet)
                            totalNet += netScoreForNet
                            
                        case "matchplay":
                            // Para match play, usar golpes brutos
                            stablefordPoints.append(0)
                            netScores.append(score - hole.par)
                            totalNet += (score - hole.par)
                            
                        default:
                            // Stroke play
                            let netScoreForNet = score - extra - hole.par
                            netScores.append(netScoreForNet)
                            totalNet += netScoreForNet
                            stablefordPoints.append(0)
                        }
                    } else {
                        stablefordPoints.append(0)
                        netScores.append(0)
                    }
                }
            }
            
            let totalScore = playerScores.values.reduce(0, +)
            print("  - Jugador \(player.name): Total score calculado: \(totalScore)")
            
            let playerUpdate = SupabaseService.QuickMatchPlayerUpdate(
                scores: Array(playerScores.values),
                total_score: totalScore,
                stableford_points: stablefordPoints,
                net_scores: netScores,
                total_stableford: totalStableford,
                total_net: totalNet
            )
            try await SupabaseService.shared.updateQuickMatchPlayer(id: player.id, playerData: playerUpdate)
            print("  - Jugador \(player.name): Datos actualizados en BD")
        }

        // 4. Comprobar si el partido está completo (solo para logging)
        let totalHoles = course.holes?.count ?? 18
        let allCompleted = playersArray.allSatisfy { player in
            let playerScores = player.scores ?? [:]
            let hasCompleteScores = playerScores.count == totalHoles
            let hasValidScores = !playerScores.values.contains(0)
            print("  - Jugador \(player.name): \(playerScores.count)/\(totalHoles) hoyos, válidos: \(hasValidScores)")
            return hasCompleteScores && hasValidScores
        }

        print("  - Todos completados: \(allCompleted)")
        print("⚠️ [DEBUG] Partido NO se finaliza automáticamente - Usuario debe finalizar manualmente")
        
        return updatedMatch
    }
    
    // MARK: - Manual Match Finalization
    
    static func finalizeMatch(match: QuickMatch) async throws {
        guard let players = match.players, let course = match.course else {
            throw APIError.serverError(message: "Datos del partido incompletos.")
        }
        
        print("🔍 [DEBUG] finalizeMatch - Finalizando partido manualmente")
        print("  - Partido ID: \(match.id)")
        
        // Verificar que todos los jugadores tengan scores completos
        let totalHoles = course.holes?.count ?? 18
        let allCompleted = players.allSatisfy { player in
            let playerScores = player.scores ?? [:]
            let hasCompleteScores = playerScores.count == totalHoles
            let hasValidScores = !playerScores.values.contains(0)
            print("  - Jugador \(player.name): \(playerScores.count)/\(totalHoles) hoyos, válidos: \(hasValidScores)")
            return hasCompleteScores && hasValidScores
        }
        
        guard allCompleted else {
            throw APIError.serverError(message: "No se puede finalizar el partido: faltan scores por completar.")
        }
        
        // Marcar el partido como completado
        try await SupabaseService.shared.updateQuickMatchStatus(match.id, status: .completed)
        print("✅ [DEBUG] Estado actualizado a 'completed'")
        
        // Incrementar contadores de partidos jugados
        for player in players {
            if let userId = player.userId {
                try await SupabaseService.shared.incrementUserCounter(userId: userId, field: "quick_matches_played")
                print("✅ [DEBUG] Contador incrementado para \(player.name)")
            }
        }
        
        print("✅ [DEBUG] Partido finalizado exitosamente")
    }
    
    // MARK: - Check if Match is Ready to Finalize
    
    static func isMatchReadyToFinalize(match: QuickMatch) -> Bool {
        guard let players = match.players, let course = match.course else {
            return false
        }
        
        let totalHoles = course.holes?.count ?? 18
        return players.allSatisfy { player in
            let playerScores = player.scores ?? [:]
            let hasCompleteScores = playerScores.count == totalHoles
            let hasValidScores = !playerScores.values.contains(0)
            return hasCompleteScores && hasValidScores
        }
    }
} 