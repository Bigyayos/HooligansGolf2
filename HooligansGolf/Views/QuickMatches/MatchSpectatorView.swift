import SwiftUI

struct MatchSpectatorView: View {
    let matchId: String
    @State private var match: QuickMatch?
    @State private var isLoading = true
    @State private var error: String?
    @State private var timer: Timer?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                HeaderView()
                ContentView()
            }
        }
        .navigationTitle("Espectador")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            fetchMatch()
            startTimer()
        }
        .onDisappear {
            stopTimer()
        }
    }
    
    @ViewBuilder
    private func HeaderView() -> some View {
        VStack {
            Text("Espectador del Partido")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.top, 30)
                .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity)
        .background(AppColors.primary)
    }
    
    @ViewBuilder
    private func ContentView() -> some View {
        if isLoading {
            Spacer()
            ProgressView("Cargando partido...")
                .foregroundColor(AppColors.primary)
            Spacer()
        } else if let error = error {
            Spacer()
            VStack {
                Image(systemName: "exclamationmark.triangle")
                    .font(.largeTitle)
                    .foregroundColor(.orange)
                Text("Error")
                    .font(.headline)
                    .foregroundColor(AppColors.text)
                Text(error)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            Spacer()
        } else if let match = match {
            ScrollView {
                VStack(spacing: 20) {
                    MatchInfoSection(match: match)
                    PlayersSection(match: match)
                    ScorecardSection(match: match)
                }
                .padding()
            }
        }
    }
    
    @ViewBuilder
    private func MatchInfoSection(match: QuickMatch) -> some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(match.course?.name ?? "Campo no disponible")
                        .font(.headline)
                        .foregroundColor(AppColors.text)
                    Text("Fecha: \(match.date, style: .date)")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 10) {
                        StatusBadge(status: match.status.rawValue)
                        Text("Modo espectador")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    Text("Actualizado: \(lastUpdateTime)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
    
    @ViewBuilder
    private func PlayersSection(match: QuickMatch) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Clasificación")
                .font(.headline)
                .foregroundColor(AppColors.text)
            
            if let players = match.players {
                SpectatorRankingView(
                    players: players,
                    scoringType: match.scoringType,
                    gameMode: match.gameMode
                )
            } else {
                Text("No hay jugadores registrados")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
    }
    
    @ViewBuilder
    private func ScorecardSection(match: QuickMatch) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Scorecard")
                .font(.headline)
                .foregroundColor(AppColors.text)
            
            if let players = match.players, let course = match.course {
                SpectatorScorecardView(players: players, course: course)
            } else {
                Text("Scorecard no disponible")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
    }
    
    private func fetchMatch() {
        isLoading = true
        Task {
            do {
                let matches = try await SupabaseService.shared.fetchQuickMatches()
                if let found = matches.first(where: { $0.id == matchId }) {
                    self.match = found
                    self.error = nil
                } else {
                    self.error = "Partido no encontrado."
                }
            } catch {
                self.error = error.localizedDescription
            }
            isLoading = false
        }
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { _ in
            fetchMatch()
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
    }
    
    private var lastUpdateTime: String {
        guard let match = match, let updatedAt = match.updatedAt else { return "Nunca" }
        return updatedAt.formatted(date: .abbreviated, time: .shortened)
    }
}

// Vista de clasificación solo lectura
struct SpectatorRankingView: View {
    let players: [QuickMatch.Player]
    let scoringType: ScoringType?
    let gameMode: GameMode?
    var body: some View {
        VStack(spacing: 8) {
            ForEach(players.sorted { ($0.totalScore ?? 9999) < ($1.totalScore ?? 9999) }.enumerated().map { $0 }, id: \ .element.id) { idx, player in
                HStack {
                    Text("\(idx + 1)")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.primary)
                        .frame(width: 22)
                    Text(player.name)
                        .font(.subheadline)
                        .foregroundColor(AppColors.text)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Spacer()
                    if let score = player.totalScore {
                        Text("\(score)")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.primary)
                            .frame(width: 32)
                    }
                }
                .padding(.vertical, 4)
                .background(idx % 2 == 0 ? Color(.systemGray6) : Color.white)
                .cornerRadius(8)
            }
        }
    }
}

// Vista de scorecard solo lectura
struct SpectatorScorecardView: View {
    let players: [QuickMatch.Player]
    let course: GolfCourse
    
    private var holes: [GolfCourse.Hole] {
        course.holes ?? []
    }
    
    private func getPlayerScore(_ player: QuickMatch.Player, holeIndex: Int) -> Int? {
        guard let scores = player.scores else { return nil }
        return scores[String(holeIndex + 1)]
    }
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 6) {
                HeaderRow()
                PlayerRows()
            }
        }
        .frame(maxHeight: 220)
    }
    
    @ViewBuilder
    private func HeaderRow() -> some View {
        HStack {
            Text("Jugador")
                .fontWeight(.bold)
                .frame(width: 90, alignment: .leading)
            ForEach(holes, id: \.id) { hole in
                Text("H\(hole.holeNumber)")
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .frame(width: 32)
            }
        }
    }
    
    @ViewBuilder
    private func PlayerRows() -> some View {
        ForEach(players) { player in
            PlayerRow(player: player)
        }
    }
    
    @ViewBuilder
    private func PlayerRow(player: QuickMatch.Player) -> some View {
        HStack {
            Text(player.name)
                .font(.caption)
                .frame(width: 90, alignment: .leading)
            ForEach(0..<holes.count, id: \.self) { idx in
                let score = getPlayerScore(player, holeIndex: idx)
                Text(score != nil ? "\(score!)" : "-")
                    .font(.caption2)
                    .frame(width: 32)
                    .foregroundColor(score != nil ? AppColors.primary : .gray)
                    .background(Color(.systemGray6))
                    .cornerRadius(4)
            }
        }
        .padding(.vertical, 2)
    }
} 