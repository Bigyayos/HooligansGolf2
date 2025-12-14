//
//  ScorecardView.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import SwiftUI

struct ScorecardView: View {
    var participant: Tournament.Participant
    var course: GolfCourse
    var isEditable: Bool
    var scoringType: ScoringType?
    
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var viewModel = ScorecardViewModel()
    
    // Datos temporales para desarrollo
    // En la implementación final, estos datos vendrían del campo de golf
    let holePars = [4, 5, 3, 4, 4, 5, 3, 4, 5, 4, 3, 4, 5, 3, 4, 5, 4, 4]
    let holeHandicaps = [7, 1, 15, 9, 5, 3, 17, 11, 13, 8, 16, 2, 6, 18, 14, 4, 10, 12]
    
    // Devuelve el array de pares de los hoyos del campo
    private var realHolePars: [Int] {
        course.holes?.sorted(by: { $0.holeNumber < $1.holeNumber }).map { $0.par } ?? holePars
    }
    // Devuelve el array de handicaps de los hoyos del campo
    private var realHoleHandicaps: [Int] {
        course.holes?.sorted(by: { $0.holeNumber < $1.holeNumber }).map { $0.handicapIndex } ?? holeHandicaps
    }
    
    // Helper para obtener scores de forma segura
    private func getScoresForRange(start: Int, end: Int) -> [Int?] {
        let targetCount = end - start
        let scores = viewModel.scores
        
        if scores.isEmpty {
            return Array(repeating: nil, count: targetCount)
        }
        
        // Asegurar que tenemos suficientes elementos
        if scores.count < end {
            // Si no hay suficientes scores, rellenar con nil
            var result = Array(scores[start..<min(scores.count, end)])
            while result.count < targetCount {
                result.append(nil)
            }
            return result
        } else {
            return Array(scores[start..<end])
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Encabezado con información del jugador
                PlayerHeaderView(participant: participant, hcj: HandicapCalculator.calculateHCJ(for: participant.toQuickMatchPlayer(), course: course, mode: nil))
                
                // Sección de tarjeta de puntuación (primera vuelta)
                ScoreGridView(
                    title: "Primera Vuelta",
                    holes: Array(1...9),
                    pars: Array(realHolePars.prefix(9)),
                    handicaps: Array(realHoleHandicaps.prefix(9)),
                    scores: getScoresForRange(start: 0, end: 9),
                    isEditable: isEditable,
                    onScoreChange: { holeIndex, newScore in
                        viewModel.updateScore(at: holeIndex, newScore: newScore)
                    },
                    playerHandicap: HandicapCalculator.calculateHCJ(for: participant.toQuickMatchPlayer(), course: course, mode: nil),
                    scoringType: scoringType
                )
                
                // Sección de tarjeta de puntuación (segunda vuelta)
                ScoreGridView(
                    title: "Segunda Vuelta",
                    holes: Array(10...18),
                    pars: Array(realHolePars.suffix(9)),
                    handicaps: Array(realHoleHandicaps.suffix(9)),
                    scores: getScoresForRange(start: 9, end: 18),
                    isEditable: isEditable,
                    onScoreChange: { holeIndex, newScore in
                        viewModel.updateScore(at: holeIndex + 9, newScore: newScore)
                    },
                    playerHandicap: HandicapCalculator.calculateHCJ(for: participant.toQuickMatchPlayer(), course: course, mode: nil),
                    scoringType: scoringType
                )
                
                // Resumen total
                ScorecardSummaryView(
                    totalPar: realHolePars.reduce(0, +),
                    totalScore: viewModel.totalScore,
                    scoreDifference: viewModel.scoreDifference
                )
                
                if isEditable {
                    // Botón para guardar
                    Button(action: {
                        viewModel.saveScores(participantId: participant.id, tournamentId: "")
                    }) {
                        Text("Guardar Puntuación")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppColors.primary)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal)
                    .disabled(viewModel.isLoading)
                    .opacity(viewModel.isLoading ? 0.7 : 1)
                    
                    if viewModel.isLoading {
                        ProgressView()
                            .padding(.top, 10)
                    }
                }
                
                Spacer(minLength: 50)
            }
            .padding()
            .navigationTitle("Tarjeta de Puntuación")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Cerrar") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .alert(item: $viewModel.error) { error in
                Alert(
                    title: Text("Error"),
                    message: Text(error.localizedDescription),
                    dismissButton: .default(Text("OK"))
                )
            }
            .onAppear {
                // Convertir [String: Int] a [Int] para la función loadScores
                let scoresArray = (1...18).map { holeNumber in
                    participant.scores?[String(holeNumber)] ?? 0
                }
                viewModel.loadScores(participantId: participant.id, initialScores: scoresArray)
            }
        }
    }
}

// Vista del encabezado del jugador
struct PlayerHeaderView: View {
    var participant: Tournament.Participant
    var hcj: Int
    
    var body: some View {
        VStack(spacing: 10) {
            HStack {
                // Avatar o inicial
                ZStack {
                    Circle()
                        .fill(AppColors.primary.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Text(String(participant.name.prefix(1)))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.primary)
                }
                
                VStack(alignment: .leading, spacing: 3) {
                    Text(participant.name)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.text)
                    
                    Text("HCJ: \(hcj)")
                        .font(.subheadline)
                        .foregroundColor(AppColors.text.opacity(0.7))
                }
                
                Spacer()
                
                if let teeColor = participant.teeColor {
                    VStack(alignment: .trailing, spacing: 3) {
                        Text("Tee:")
                            .font(.caption)
                            .foregroundColor(AppColors.text.opacity(0.7))
                        
                        HStack(spacing: 5) {
                            Circle()
                                .fill(teeColorToColor(teeColor))
                                .frame(width: 10, height: 10)
                            
                            Text(teeColor)
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(AppColors.text)
                        }
                    }
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(10)
            .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
        }
    }
    
    private func teeColorToColor(_ color: String) -> Color {
        switch color.lowercased() {
        case "azul": return .blue
        case "blanco": return .white
        case "amarillo": return .yellow
        case "rojo": return .red
        case "negro": return .black
        default: return .gray
        }
    }
}

// Vista de la tabla de puntuación
struct ScoreGridView: View {
    var title: String
    var holes: [Int]
    var pars: [Int]
    var handicaps: [Int]
    var scores: [Int?]
    var isEditable: Bool
    var onScoreChange: (Int, Int) -> Void
    var playerHandicap: Int
    var scoringType: ScoringType?

    // Calcula los golpes extra por hoyo según el HCJ
    private func extraStrokesByHole(hcp: Int) -> [Int: Int] {
        var result: [Int: Int] = [:]
        if hcp <= 0 { return result }
        if hcp <= 18 {
            // Un golpe extra en los hoyos con handicapIndex <= hcp
            for (i, idx) in handicaps.enumerated() {
                if idx > 0 && idx <= hcp {
                    result[holes[i]] = 1
                }
            }
        } else {
            // Un golpe extra en todos los hoyos
            for hole in holes { result[hole] = 1 }
            // Un segundo golpe extra en los hoyos con handicapIndex <= (hcp - 18)
            let extra = hcp - 18
            for (i, idx) in handicaps.enumerated() {
                if idx > 0 && idx <= extra {
                    result[holes[i]] = 2
                }
            }
        }
        return result
    }

    var body: some View {
        let hcj = playerHandicap
        let extraStrokes = extraStrokesByHole(hcp: hcj)
        VStack(spacing: 0) {
            // Título de la sección
            HStack {
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.text)
                Spacer()
                let totalScore = scores.compactMap({ $0 }).reduce(0, +)
                if totalScore > 0 {
                    let totalPar = pars.reduce(0, +)
                    let diff = totalScore - totalPar
                    Text(diff > 0 ? "+\(diff)" : "\(diff)")
                        .font(.subheadline)
                        .foregroundColor(diff > 0 ? AppColors.error : AppColors.success)
                        .fontWeight(.semibold)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 10)
            // Tabla de puntuación
            VStack(spacing: 0) {
                // Fila de encabezado
                HStack(spacing: 0) {
                    Text("Hoyo")
                        .frame(width: 50)
                        .padding(.vertical, 8)
                        .background(AppColors.primary)
                        .foregroundColor(.white)
                    ForEach(holes.indices, id: \ .self) { index in
                        let holeNumber = holes[index]
                        let nAsteriscos = extraStrokes[holeNumber] ?? 0
                        let asteriscos = nAsteriscos == 0 ? "" : String(repeating: "*", count: nAsteriscos)
                        Text("\(holeNumber)\(asteriscos)")
                            .frame(width: 30)
                            .padding(.vertical, 8)
                            .background(AppColors.primary)
                            .foregroundColor(.white)
                    }
                    Text("T")
                        .frame(width: 40)
                        .padding(.vertical, 8)
                        .background(AppColors.primary)
                        .foregroundColor(.white)
                }
                // Fila de par
                HStack(spacing: 0) {
                    Text("Par")
                        .frame(width: 50)
                        .padding(.vertical, 8)
                        .background(Color.white)
                        .foregroundColor(AppColors.text)
                    
                    ForEach(pars.indices, id: \.self) { index in
                        Text("\(pars[index])")
                            .frame(width: 30)
                            .padding(.vertical, 8)
                            .background(Color.white)
                            .foregroundColor(AppColors.text)
                    }
                    
                    Text("\(pars.reduce(0, +))")
                        .frame(width: 40)
                        .padding(.vertical, 8)
                        .background(Color.white)
                        .foregroundColor(AppColors.text)
                        .fontWeight(.bold)
                }
                
                // Fila de hándicap
                HStack(spacing: 0) {
                    Text("Hcp")
                        .frame(width: 50)
                        .padding(.vertical, 8)
                        .background(Color.gray.opacity(0.1))
                        .foregroundColor(AppColors.text)
                    
                    ForEach(handicaps.indices, id: \.self) { index in
                        Text("\(handicaps[index])")
                            .frame(width: 30)
                            .padding(.vertical, 8)
                            .background(Color.gray.opacity(0.1))
                            .foregroundColor(AppColors.text)
                    }
                    
                    Text("")
                        .frame(width: 40)
                        .padding(.vertical, 8)
                        .background(Color.gray.opacity(0.1))
                }
                
                // Fila de puntuación (Stableford o Neto)
                HStack(spacing: 0) {
                    if let type = scoringType {
                        if type.name.lowercased() == "stableford" {
                            Text("Puntos")
                                .frame(width: 50)
                                .padding(.vertical, 8)
                                .background(Color.white)
                                .foregroundColor(AppColors.text)
                            ForEach(holes.indices, id: \ .self) { index in
                                let score = scores[index]
                                let par = pars[index]
                                let hcp = handicaps[index]
                                let hcj = playerHandicap
                                let puntos = (score != nil && score! > 0) ? ScoringService.shared.calculateStablefordPoints(grossScore: score!, par: par, holeHandicapIndex: hcp, playerHandicap: hcj) : nil
                                Text(puntos != nil ? "\(puntos!)" : "-")
                                    .frame(width: 30)
                                    .padding(.vertical, 8)
                                    .background(Color.white)
                                    .foregroundColor(.blue)
                            }
                            let totalPuntos = holes.indices.reduce(0) { acc, idx in
                                let score = scores[idx]
                                let par = pars[idx]
                                let hcp = handicaps[idx]
                                let hcj = playerHandicap
                                let puntos = (score != nil && score! > 0) ? ScoringService.shared.calculateStablefordPoints(grossScore: score!, par: par, holeHandicapIndex: hcp, playerHandicap: hcj) : 0
                                return acc + puntos
                            }
                            Text(totalPuntos > 0 ? "\(totalPuntos)" : "-")
                                .frame(width: 40)
                                .padding(.vertical, 8)
                                .background(Color.white)
                                .foregroundColor(.blue)
                                .fontWeight(.bold)
                        } else if ["strokeplay", "medalplay"].contains(type.name.lowercased()) {
                            Text("Neto")
                                .frame(width: 50)
                                .padding(.vertical, 8)
                                .background(Color.white)
                                .foregroundColor(AppColors.text)
                            ForEach(holes.indices, id: \ .self) { index in
                                let score = scores[index]
                                let par = pars[index]
                                let hcp = handicaps[index]
                                let hcj = playerHandicap
                                let extraStrokes = ScoringService.shared.calculateExtraStrokes(handicap: hcj, holeIndex: hcp)
                                let neto = (score != nil && score! > 0) ? score! - extraStrokes - par : nil
                                Text(neto != nil ? (neto! > 0 ? "+\(neto!)" : "\(neto!)") : "-")
                                    .frame(width: 30)
                                    .padding(.vertical, 8)
                                    .background(Color.white)
                                    .foregroundColor(neto != nil ? (neto! < 0 ? AppColors.success : (neto! == 0 ? .blue : .black)) : AppColors.text)
                            }
                            let totalNeto = holes.indices.reduce(0) { acc, idx in
                                let score = scores[idx]
                                let par = pars[idx]
                                let hcp = handicaps[idx]
                                let hcj = playerHandicap
                                let extraStrokes = ScoringService.shared.calculateExtraStrokes(handicap: hcj, holeIndex: hcp)
                                let neto = (score != nil && score! > 0) ? score! - extraStrokes - par : 0
                                return acc + neto
                            }
                            Text(totalNeto != 0 ? (totalNeto > 0 ? "+\(totalNeto)" : "\(totalNeto)") : "-")
                                .frame(width: 40)
                                .padding(.vertical, 8)
                                .background(Color.white)
                                .foregroundColor(totalNeto < 0 ? AppColors.success : (totalNeto == 0 ? .blue : .black))
                                .fontWeight(.bold)
                        }
                    }
                }
            }
            .font(.caption)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
    }
    
    private func scoreColor(score: Int?, par: Int) -> Color {
        guard let score = score else { return AppColors.text }
        
        if score < par {
            return AppColors.success
        } else if score > par {
            return AppColors.error
        } else {
            return AppColors.text
        }
    }
}

// Celda de entrada de puntuación
struct ScoreInputCell: View {
    var score: Int?
    var par: Int
    var onScoreChange: (Int) -> Void
    
    @State private var isEditing = false
    @State private var tempScore: String = ""
    
    var body: some View {
        ZStack {
            Button(action: {
                tempScore = score != nil ? "\(score!)" : ""
                isEditing = true
            }) {
                Text(score != nil ? "\(score!)" : "-")
                    .foregroundColor(scoreColor(score: score, par: par))
            }
        }
        .alert("Puntuación", isPresented: $isEditing) {
            TextField("Golpes", text: $tempScore)
                .keyboardType(.numberPad)
            
            Button("Cancelar", role: .cancel) {}
            
            Button("Guardar") {
                if let newScore = Int(tempScore), newScore > 0 {
                    onScoreChange(newScore)
                }
            }
        } message: {
            Text("Introduce el número de golpes para este hoyo:")
        }
    }
    
    private func scoreColor(score: Int?, par: Int) -> Color {
        guard let score = score else { return AppColors.text }
        
        if score < par {
            return AppColors.success
        } else if score > par {
            return AppColors.error
        } else {
            return AppColors.text
        }
    }
}

// Vista de resumen de puntuación
struct ScorecardSummaryView: View {
    var totalPar: Int
    var totalScore: Int
    var scoreDifference: Int
    
    var body: some View {
        VStack(spacing: 15) {
            Text("Resumen")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(AppColors.text)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
            
            HStack(spacing: 20) {
                SummaryCard(title: "Par Total", value: "\(totalPar)")
                
                SummaryCard(title: "Golpes Totales", value: totalScore > 0 ? "\(totalScore)" : "-")
                
                SummaryCard(
                    title: "Diferencia",
                    value: totalScore > 0 ? (scoreDifference > 0 ? "+\(scoreDifference)" : "\(scoreDifference)") : "-",
                    valueColor: valueColor(scoreDifference)
                )
            }
        }
    }
    
    private func valueColor(_ difference: Int) -> Color {
        if difference < 0 {
            return AppColors.success
        } else if difference > 0 {
            return AppColors.error
        } else {
            return AppColors.text
        }
    }
}

// Tarjeta de resumen
struct SummaryCard: View {
    var title: String
    var value: String
    var valueColor: Color = AppColors.text
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(AppColors.text.opacity(0.7))
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(valueColor)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
    }
}

// ViewModel para la vista de puntuación
class ScorecardViewModel: ObservableObject {
    @Published var scores: [Int?] = []
    @Published var isLoading = false
    @Published var error: IdentifiableError?
    
    private let supabaseService = SupabaseService.shared
    
    var totalScore: Int {
        return scores.compactMap { $0 }.reduce(0, +)
    }
    
    var scoreDifference: Int {
        // Este es un cálculo simplificado, en un juego real se calcularía en base al par del campo
        let totalPar = 72 // Par estándar de 18 hoyos
        return totalScore - totalPar
    }
    
    func loadScores(participantId: String, initialScores: [Int]?) {
        if let scores = initialScores {
            // Convertir [Int] a [Int?] y asegurar que tenemos 18 elementos
            self.scores = Array(scores.prefix(18))
            while self.scores.count < 18 {
                self.scores.append(nil)
            }
        } else {
            // Si no hay puntuaciones, inicializar con 18 hoyos vacíos
            self.scores = Array(repeating: nil, count: 18)
        }
    }
    
    func updateScore(at holeIndex: Int, newScore: Int) {
        guard holeIndex >= 0 && holeIndex < 18 else { 
            print("❌ [ERROR] Índice de hoyo inválido: \(holeIndex)")
            return 
        }
        
        // Asegurar que el array tiene el tamaño correcto
        while scores.count <= holeIndex {
            scores.append(nil)
        }
        
        scores[holeIndex] = newScore
        print("✅ [DEBUG] Score actualizado - Hoyo \(holeIndex + 1): \(newScore)")
    }
    
    func getScoreForHole(_ holeIndex: Int) -> Int? {
        guard holeIndex >= 0 && holeIndex < scores.count else { return nil }
        return scores[holeIndex]
    }
    
    func getScoresForRange(start: Int, end: Int) -> [Int?] {
        let targetCount = end - start
        guard start >= 0 && end <= 18 && start < end else {
            print("❌ [ERROR] Rango inválido: \(start)-\(end)")
            return Array(repeating: nil, count: targetCount)
        }
        
        if scores.isEmpty {
            return Array(repeating: nil, count: targetCount)
        }
        
        // Asegurar que tenemos suficientes elementos
        if scores.count < end {
            var result = Array(scores[start..<min(scores.count, end)])
            while result.count < targetCount {
                result.append(nil)
            }
            return result
        } else {
            return Array(scores[start..<end])
        }
    }
    
    func saveScores(participantId: String, tournamentId: String) {
        isLoading = true
        
        // Simular llamada a la API
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.isLoading = false
            // En un proyecto real, actualizarías las puntuaciones en Supabase
            // y manejarías los errores adecuadamente
        }
    }
}

extension Tournament.Participant {
    func toQuickMatchPlayer() -> QuickMatch.Player {
        return QuickMatch.Player(
            id: self.id,
            userId: self.userId,
            name: self.name,
            handicap: self.handicap,
            gender: self.gender,
            teeColor: self.teeColor,
            scores: self.scores,
            totalScore: self.totalScore
        )
    }
}

#Preview {
    NavigationView {
        ScorecardView(
            participant: Tournament.Participant(
                id: "p1",
                userId: "user1",
                name: "Carlos García",
                handicap: 12.5,
                gender: "male",
                teeColor: "Amarillo",
                scores: ["1": 4, "2": 5, "3": 3, "4": 4, "5": 5, "6": 6, "7": 3, "8": 4, "9": 5, "10": 4, "11": 3, "12": 5, "13": 6, "14": 3, "15": 4, "16": 5, "17": 4, "18": 5],
                totalScore: 78
            ),
            course: GolfCourse(
                id: "1",
                name: "Club de Golf La Moraleja",
                location: "Madrid",
                latitude: nil,
                longitude: nil,
                imageUrl: nil,
                holes: [],
                tees: []
            ),
            isEditable: true,
            scoringType: nil
        )
    }
} 