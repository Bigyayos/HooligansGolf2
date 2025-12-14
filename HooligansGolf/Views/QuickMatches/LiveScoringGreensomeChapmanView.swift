import SwiftUI

// Componente para mostrar el jugador individual dentro de una pareja
private struct PlayerRowView: View {
    let player: QuickMatch.Player
    let index: Int
    let course: GolfCourse?
    let isFirstPlayer: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 4) {
                Text(isFirstPlayer ? "A" : "B")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(width: 20, height: 20)
                    .background(AppColors.accent)
                    .clipShape(Circle())
            }
            
            Text(player.name)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Spacer()
            
            if let teeColor = player.teeColor {
                HStack(spacing: 4) {
                    Circle()
                        .fill(colorForTee(teeColor))
                        .frame(width: 12, height: 12)
                    Text(teeColor.capitalized)
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(4)
            }
            
            if let course = course {
                let hcjIndividual = HandicapCalculator.calculateHCJ(for: player, course: course, mode: nil)
                Text("HCJ: \(hcjIndividual)")
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(4)
            }
        }
        .padding(.horizontal, 16)
    }
}

// Componente para mostrar el encabezado de la pareja
private struct PairHeaderView: View {
    let pairIndex: Int
    let pair: [QuickMatch.Player]
    let course: GolfCourse?
    let isWinning: Bool
    
    private var hcjPareja: Int {
        guard let course = course, pair.count == 2 else { return 0 }
        let hcj1 = HandicapCalculator.calculateHCJ(for: pair[0], course: course, mode: nil)
        let hcj2 = HandicapCalculator.calculateHCJ(for: pair[1], course: course, mode: nil)
        let menorHcj = min(hcj1, hcj2)
        let mayorHcj = max(hcj1, hcj2)
        return Int(round(Double(menorHcj) * 0.6 + Double(mayorHcj) * 0.4))
    }
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: "person.2.fill")
                            .font(.headline)
                            .foregroundColor(.white)
                        Text("PAREJA \(pairIndex + 1)")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(AppColors.primary)
                    .cornerRadius(8)
                    
                    if let _ = course {
                        HStack(spacing: 4) {
                            Image(systemName: "flag.fill")
                                .font(.caption)
                                .foregroundColor(AppColors.accent)
                            Text("HCJ Pareja: \(hcjPareja)")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(AppColors.accent)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(AppColors.accent.opacity(0.1))
                        .cornerRadius(6)
                    }
                }
                
                Spacer()
                
                if isWinning {
                    HStack(spacing: 4) {
                        Image(systemName: "crown.fill")
                            .font(.headline)
                            .foregroundColor(.yellow)
                        Text("LIDERANDO")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.success)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(AppColors.success.opacity(0.1))
                    .cornerRadius(8)
                }
            }
            
            if pair.count == 2 {
                Text("\(pair[0].name) y \(pair[1].name)")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.horizontal)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }
}

// Componente para mostrar el score de la pareja
private struct PairScoreView: View {
    let score: Int
    let onScoreTap: () -> Void
    let scoringType: ScoringType?
    let course: GolfCourse?
    let hcjPareja: Int
    let currentHole: GolfCourse.Hole?
    
    private var scoreDisplay: (title: String, value: String, subtitle: String) {
        guard let scoringType = scoringType,
              let currentHole = currentHole else {
            return ("SCORE CONJUNTO", score > 0 ? "\(score)" : "- -", "golpes de la pareja")
        }
        
        switch scoringType.name.lowercased() {
        case "stableford":
            let extraStrokes = ScoringService.shared.calculateExtraStrokes(handicap: hcjPareja, holeIndex: currentHole.handicapIndex)
            let netScore = score - extraStrokes
            let points = ScoreCalculation.calculateStablefordScore(par: currentHole.par, strokes: netScore)
            return ("PUNTOS STABLEFORD", score > 0 ? "\(points)" : "- -", "puntos del hoyo")
        case "matchplay":
            return ("SCORE MATCH PLAY", score > 0 ? "\(score)" : "- -", "golpes brutos")
        default:
            return ("SCORE CONJUNTO", score > 0 ? "\(score)" : "- -", "golpes de la pareja")
        }
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Text(scoreDisplay.title)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundColor(AppColors.primary)
            
            Button(action: onScoreTap) {
                HStack(spacing: 12) {
                    Image(systemName: "person.2.fill")
                        .font(.title2)
                        .foregroundColor(score > 0 ? AppColors.primary : .gray)
                    
                    VStack(spacing: 2) {
                        Text(scoreDisplay.value)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(score > 0 ? AppColors.primary : .gray)
                        
                        Text(scoreDisplay.subtitle)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(score > 0 ? AppColors.primary.opacity(0.1) : Color.gray.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(score > 0 ? AppColors.primary : Color.gray.opacity(0.3), lineWidth: 2)
                        )
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            Text("Toca para ingresar el score conjunto de la pareja")
                .font(.caption2)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// Vista principal del partido Greensome Chapman
struct LiveScoringGreensomeChapmanView: View {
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
        
        for (pairIdx, pair) in pairs.enumerated() {
            let score = getPairScore(for: pairIdx, hole: selectedHoleIndex)
            
            if let scoringType = localMatch.scoringType,
               let course = localMatch.course,
               let currentHole = course.holes?.first(where: { $0.holeNumber == selectedHoleIndex + 1 }) {
                
                let hcjPareja = ScoringService.shared.calculateAdjustedPairHandicap(
                    pair: pair,
                    course: course,
                    mode: localMatch.gameMode
                )
                
                let comparisonScore: Int
                switch scoringType.name.lowercased() {
                case "stableford":
                    let extraStrokes = ScoringService.shared.calculateExtraStrokes(handicap: hcjPareja, holeIndex: currentHole.handicapIndex)
                    let netScore = score - extraStrokes
                    comparisonScore = ScoreCalculation.calculateStablefordScore(par: currentHole.par, strokes: netScore)
                case "matchplay":
                    comparisonScore = score
                default:
                    // Stroke play - usar neto
                    let extraStrokes = ScoringService.shared.calculateExtraStrokes(handicap: hcjPareja, holeIndex: currentHole.handicapIndex)
                    comparisonScore = score - extraStrokes - currentHole.par
                }
                
                if score > 0 {
                    if mejorScore == nil || 
                       (scoringType.name.lowercased() == "stableford" ? comparisonScore > mejorScore! : comparisonScore < mejorScore!) {
                        mejorScore = comparisonScore
                        mejoresPares = [pairIdx]
                    } else if comparisonScore == mejorScore {
                        mejoresPares.append(pairIdx)
                    }
                }
            } else {
                // Fallback a lógica original
                if score > 0 {
                    if mejorScore == nil || score < mejorScore! {
                        mejorScore = score
                        mejoresPares = [pairIdx]
                    } else if score == mejorScore {
                        mejoresPares.append(pairIdx)
                    }
                }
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
            headerView()
            holeSelectorView()
            ScrollView {
                VStack(spacing: 18) {
                    Text("GREENSOME CHAPMAN")
                        .font(.headline)
                        .foregroundColor(AppColors.primary)
                        .padding(.top, 8)
                    
                    ForEach(pairs.indices, id: \.self) { pairIdx in
                        let pair = pairs[pairIdx]
                        let pairScore = getPairScore(for: pairIdx, hole: selectedHoleIndex)
                        let isWinning = ganadores.contains(pairIdx)
                        
                        VStack(spacing: 0) {
                            // Encabezado de la pareja
                            HStack {
                                Text("PAREJA \(pairIdx + 1)")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(AppColors.primary)
                                    .cornerRadius(8)
                                
                                Spacer()
                                
                                if isWinning {
                                    Label("LIDERANDO", systemImage: "crown.fill")
                                        .font(.caption)
                                        .foregroundColor(AppColors.success)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(AppColors.success.opacity(0.1))
                                        .cornerRadius(6)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 12)
                            
                            // Información de los jugadores
                            VStack(spacing: 12) {
                                ForEach(pair, id: \.id) { player in
                                    HStack {
                                        Text(player.name)
                                            .font(.subheadline)
                                        
                                        Spacer()
                                        
                                        if let teeColor = player.teeColor {
                                            Circle()
                                                .fill(colorForTee(teeColor))
                                                .frame(width: 12, height: 12)
                                        }
                                        
                                        if let course = localMatch.course {
                                            Text("HCJ: \(HandicapCalculator.calculateHCJ(for: player, course: course, mode: nil))")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                }
                            }
                            .padding(.vertical, 12)
                            .background(Color.gray.opacity(0.05))
                            
                            // HCJ de la pareja
                            if let course = localMatch.course {
                                let hcj1 = HandicapCalculator.calculateHCJ(for: pair[0], course: course, mode: nil)
                                let hcj2 = HandicapCalculator.calculateHCJ(for: pair[1], course: course, mode: nil)
                                let hcjPareja = Int(round(Double(hcj1 + hcj2) * 0.5))
                                Text("HCJ Pareja: \(hcjPareja)")
                                    .font(.subheadline)
                                    .foregroundColor(AppColors.accent)
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 16)
                            }
                            
                            Divider()
                                .padding(.horizontal, 16)
                            
                            // Score de la pareja
                            if let course = localMatch.course {
                                let hcj1 = HandicapCalculator.calculateHCJ(for: pair[0], course: course, mode: nil)
                                let hcj2 = HandicapCalculator.calculateHCJ(for: pair[1], course: course, mode: nil)
                                let hcjPareja = Int(round(Double(hcj1 + hcj2) * 0.5))
                                
                                PairScoreView(
                                    score: pairScore,
                                    onScoreTap: { showingScoreInputForPair = pairIdx },
                                    scoringType: localMatch.scoringType,
                                    course: localMatch.course,
                                    hcjPareja: hcjPareja,
                                    currentHole: currentHole
                                )
                            } else {
                                PairScoreView(
                                    score: pairScore,
                                    onScoreTap: { showingScoreInputForPair = pairIdx },
                                    scoringType: localMatch.scoringType,
                                    course: localMatch.course,
                                    hcjPareja: 0,
                                    currentHole: currentHole
                                )
                            }
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(isWinning ? AppColors.success.opacity(0.05) : Color(.systemBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(isWinning ? AppColors.success : Color.gray.opacity(0.2), lineWidth: isWinning ? 2 : 1)
                                )
                        )
                        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
            
            // Botones de navegación y guardar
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
                
                if allPairScoresEntered() {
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
        .sheet(item: Binding<IdentifiablePairIndex?>(
            get: { showingScoreInputForPair.map(IdentifiablePairIndex.init) },
            set: { showingScoreInputForPair = $0?.index }
        )) { identifiablePair in
            ScoreInputView(
                initialScore: getPairScore(for: identifiablePair.index, hole: selectedHoleIndex),
                onScoreSelected: { newScore in
                    setPairScore(for: identifiablePair.index, hole: selectedHoleIndex, score: newScore)
                    showingScoreInputForPair = nil
                },
                onCancel: { showingScoreInputForPair = nil }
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
    
    private func scoreKey(_ pairIdx: Int, _ holeIndex: Int) -> String {
        "\(pairIdx)-\(holeIndex)"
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
    
    private func getPairScore(for pairIndex: Int, hole: Int) -> Int {
        let key = scoreKey(pairIndex, hole)
        if let savedScore = scores[key] {
            return savedScore
        }
        if let firstPlayer = pairs[pairIndex].first,
           let playerScores = firstPlayer.scores,
           let score = playerScores[String(hole + 1)] {
            return score
        }
        return 0
    }
    
    private func setPairScore(for pairIndex: Int, hole: Int, score: Int) {
        scores[scoreKey(pairIndex, hole)] = score
    }
    
    private func allPairScoresEntered() -> Bool {
        for idx in 0..<pairs.count {
            if getPairScore(for: idx, hole: selectedHoleIndex) == 0 { return false }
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
    
    struct IdentifiablePairIndex: Identifiable {
        let id = UUID()
        let index: Int
    } 
}
