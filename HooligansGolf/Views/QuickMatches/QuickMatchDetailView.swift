import SwiftUI

// --- Helpers globales para Foursome ---
private func calculateFoursomePairHandicap(player1: QuickMatch.Player, player2: QuickMatch.Player, course: GolfCourse?, gameMode: GameMode?) -> Int {
    guard let course = course else { return 0 }
    let hcj1 = HandicapCalculator.calculateHCJ(for: player1, course: course, mode: nil)
    let hcj2 = HandicapCalculator.calculateHCJ(for: player2, course: course, mode: nil)
    let sum = Double(hcj1 + hcj2)
    return Int(round(sum * 0.5))
}

// Extraer la vista de cabecera a un componente separado
struct MatchHeaderView: View {
    let match: QuickMatch
    
    var body: some View {
        VStack(spacing: 10) {
            if let imageUrl = match.course?.imageUrl {
                AsyncImage(url: URL(string: imageUrl)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(height: 200)
                .clipped()
            }
            
            VStack(spacing: 5) {
                Text(match.course?.name ?? "Campo no disponible")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(match.date.formatted(date: .long, time: .shortened))
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .padding()
        }
    }
}

// Extraer la vista de información del partido a un componente separado
struct MatchInfoView: View {
    let match: QuickMatch
    
    var body: some View {
        VStack(spacing: 15) {
            InfoCard(title: "Modo de Juego", value: match.gameMode?.displayName ?? "Modo desconocido", icon: "figure.golf")
            InfoCard(title: "Tipo de Puntuación", value: match.scoringType?.displayName ?? "Puntuación desconocida", icon: "list.number")
            if let location = match.location {
                InfoCard(title: "Ubicación", value: location, icon: "mappin.circle")
            }
        }
        .padding(.horizontal)
    }
}

// Extraer la vista de jugadores a un componente separado
struct PlayersView: View {
    let match: QuickMatch
    let onPlayerSelected: (QuickMatch.Player) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Jugadores")
                .font(.headline)
                .padding(.horizontal)
            
            if match.gameMode?.name.lowercased() == "fourball" {
                FourballPlayersView(match: match, onPlayerSelected: onPlayerSelected)
            } else if match.gameMode?.name.lowercased() == "foursome" {
                FoursomePlayersView(match: match, onPlayerSelected: onPlayerSelected)
            } else if match.gameMode?.name.lowercased() == "greensome" {
                GreensomePlayersView(match: match, onPlayerSelected: onPlayerSelected)
            } else if (match.gameMode?.name.lowercased().replacingOccurrences(of: "-", with: " ").replacingOccurrences(of: "_", with: " ").contains("greensome") == true && match.gameMode?.name.lowercased().contains("chapman") == true) {
                GreensomeChapmanPlayersView(match: match, onPlayerSelected: onPlayerSelected)
            } else if match.gameMode?.name.lowercased() == "scramble" {
                ScramblePlayersView(match: match, onPlayerSelected: onPlayerSelected)
            } else {
                IndividualPlayersView(match: match, onPlayerSelected: onPlayerSelected)
            }
        }
    }
}

// Vista para jugadores individuales
struct IndividualPlayersView: View {
    let match: QuickMatch
    let onPlayerSelected: (QuickMatch.Player) -> Void
    
    var body: some View {
        ForEach(match.players ?? []) { player in
            PlayerCard(
                player: player,
                course: match.course,
                gameMode: match.gameMode,
                onTap: { onPlayerSelected(player) },
                isFourball: false
            )
        }
    }
}

// Vista para jugadores en modo fourball
struct FourballPlayersView: View {
    let match: QuickMatch
    let onPlayerSelected: (QuickMatch.Player) -> Void
    
    var body: some View {
        let players = match.players ?? []
        ForEach(Array(stride(from: 0, to: players.count, by: 2)), id: \.self) { idx in
            let pair = Array(players.dropFirst(idx).prefix(2))
            VStack(alignment: .leading, spacing: 12) {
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
                VStack(spacing: 10) {
                    ForEach(pair, id: \.id) { player in
                        PlayerCard(
                            player: player,
                            course: match.course,
                            gameMode: match.gameMode,
                            onTap: { onPlayerSelected(player) },
                            isFourball: true
                        )
                    }
                }
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(18)
            .shadow(color: Color.black.opacity(0.08), radius: 8, y: 2)
            .padding(.horizontal)
        }
    }
}

// Vista para jugadores en modo foursome
struct FoursomePlayersView: View {
    let match: QuickMatch
    let onPlayerSelected: (QuickMatch.Player) -> Void
    
    var body: some View {
        let players = match.players ?? []
        ForEach(Array(stride(from: 0, to: players.count, by: 2)), id: \.self) { idx in
            let pair = Array(players.dropFirst(idx).prefix(2))
            let hcjPareja = calculateFoursomePairHandicap(
                player1: pair[0],
                player2: pair[1],
                course: match.course,
                gameMode: match.gameMode
            )
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(pair.map { $0.name }.joined(separator: " / "))
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.primary)
                        .padding(.vertical, 4)
                        .padding(.horizontal, 10)
                        .background(Color.gray.opacity(0.10))
                        .cornerRadius(8)
                    if let course = match.course {
                        Text("HCJ Pareja: \(hcjPareja)")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.gray)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.gray.opacity(0.13))
                            .cornerRadius(8)
                    }
                    Spacer()
                }
                VStack(spacing: 10) {
                    ForEach(pair, id: \.id) { player in
                        PlayerCard(
                            player: player,
                            course: match.course,
                            gameMode: match.gameMode,
                            onTap: { onPlayerSelected(player) },
                            isFourball: false
                        )
                    }
                }
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(18)
            .shadow(color: Color.black.opacity(0.08), radius: 8, y: 2)
            .padding(.horizontal)
        }
    }
}

// Vista para jugadores en modo greensome
struct GreensomePlayersView: View {
    let match: QuickMatch
    let onPlayerSelected: (QuickMatch.Player) -> Void
    
    // Cálculo oficial del HCJ de pareja en Greensome
    private func calculateGreensomePairHandicap(player1: QuickMatch.Player, player2: QuickMatch.Player, course: GolfCourse?) -> Int {
        guard let course = course else { return 0 }
        let hcj1 = HandicapCalculator.calculateHCJ(for: player1, course: course, mode: nil)
        let hcj2 = HandicapCalculator.calculateHCJ(for: player2, course: course, mode: nil)
        let menor = min(hcj1, hcj2)
        let mayor = max(hcj1, hcj2)
        let hcj = 0.6 * Double(menor) + 0.4 * Double(mayor)
        return Int(round(hcj))
    }
    
    var body: some View {
        let players = match.players ?? []
        let pairs = stride(from: 0, to: players.count, by: 2).map { idx in
            Array(players.dropFirst(idx).prefix(2))
        }
        
        ForEach(Array(pairs.enumerated()), id: \.offset) { _, pair in
            let hcjPareja = calculateGreensomePairHandicap(
                player1: pair[0],
                player2: pair[1],
                course: match.course
            )
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(pair.map { $0.name }.joined(separator: " / "))
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.primary)
                        .padding(.vertical, 4)
                        .padding(.horizontal, 10)
                        .background(Color.gray.opacity(0.10))
                        .cornerRadius(8)
                    if let course = match.course {
                        Text("HCJ Pareja: \(hcjPareja)")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.gray)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.gray.opacity(0.13))
                            .cornerRadius(8)
                    }
                    Spacer()
                }
                VStack(spacing: 10) {
                    ForEach(pair, id: \.id) { player in
                        PlayerCard(
                            player: player,
                            course: match.course,
                            gameMode: match.gameMode,
                            onTap: { onPlayerSelected(player) },
                            isFourball: false
                        )
                    }
                }
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(18)
            .shadow(color: Color.black.opacity(0.08), radius: 8, y: 2)
            .padding(.horizontal)
        }
    }
}

// Vista para jugadores en modo greensome chapman
struct GreensomeChapmanPlayersView: View {
    let match: QuickMatch
    let onPlayerSelected: (QuickMatch.Player) -> Void
    
    // Cálculo HCJ pareja Chapman: 50% de la suma
    private func calculateChapmanPairHandicap(player1: QuickMatch.Player, player2: QuickMatch.Player, course: GolfCourse?) -> Int {
        guard let course = course else { return 0 }
        let hcj1 = HandicapCalculator.calculateHCJ(for: player1, course: course, mode: nil)
        let hcj2 = HandicapCalculator.calculateHCJ(for: player2, course: course, mode: nil)
        return Int(round(Double(hcj1 + hcj2) * 0.5))
    }
    
    var body: some View {
        let players = match.players ?? []
        let pairs = stride(from: 0, to: players.count, by: 2).map { idx in
            Array(players.dropFirst(idx).prefix(2))
        }
        ForEach(Array(pairs.enumerated()), id: \.offset) { _, pair in
            let hcjPareja = calculateChapmanPairHandicap(
                player1: pair[0],
                player2: pair[1],
                course: match.course
            )
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(pair.map { $0.name }.joined(separator: " / "))
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.primary)
                        .padding(.vertical, 4)
                        .padding(.horizontal, 10)
                        .background(Color.gray.opacity(0.10))
                        .cornerRadius(8)
                    if let course = match.course {
                        Text("HCJ Pareja: \(hcjPareja)")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.gray)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.gray.opacity(0.13))
                            .cornerRadius(8)
                    }
                    Spacer()
                }
                VStack(spacing: 10) {
                    ForEach(pair, id: \.id) { player in
                        PlayerCard(
                            player: player,
                            course: match.course,
                            gameMode: match.gameMode,
                            onTap: { onPlayerSelected(player) },
                            isFourball: false
                        )
                    }
                }
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(18)
            .shadow(color: Color.black.opacity(0.08), radius: 8, y: 2)
            .padding(.horizontal)
        }
    }
}

// Vista para jugadores en modo Scramble
struct ScramblePlayersView: View {
    let match: QuickMatch
    let onPlayerSelected: (QuickMatch.Player) -> Void
    
    var body: some View {
        let players = match.players ?? []
        let pairs = stride(from: 0, to: players.count, by: 2).map { idx in
            Array(players.dropFirst(idx).prefix(2))
        }
        
        ForEach(Array(pairs.enumerated()), id: \.offset) { _, pair in
            if pair.count == 2, let course = match.course {
                let hcjPareja = ScoringService.shared.calculateAdjustedPairHandicap(
                    pair: pair,
                    course: course,
                    mode: match.gameMode
                )
                
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(pair.map { $0.name }.joined(separator: " / "))
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.primary)
                            .padding(.vertical, 4)
                            .padding(.horizontal, 10)
                            .background(Color.gray.opacity(0.10))
                            .cornerRadius(8)
                        
                        Text("HCJ Pareja: \(hcjPareja)")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.gray)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.gray.opacity(0.13))
                            .cornerRadius(8)
                        
                        Spacer()
                    }
                    
                    VStack(spacing: 10) {
                        ForEach(pair, id: \.id) { player in
                            PlayerCard(
                                player: player,
                                course: match.course,
                                gameMode: match.gameMode,
                                onTap: { onPlayerSelected(player) },
                                isFourball: false // No es relevante para Scramble
                            )
                        }
                    }
                }
                .padding(16)
                .background(Color.white)
                .cornerRadius(18)
                .shadow(color: Color.black.opacity(0.08), radius: 8, y: 2)
                .padding(.horizontal)
            }
        }
    }
}

struct QuickMatchDetailView: View {
    @Binding var match: QuickMatch
    @Binding var isScoringActive: Bool
    @StateObject private var viewModel: QuickMatchDetailViewModel
    @State private var showingScorecard = false
    @State private var selectedPlayer: QuickMatch.Player?
    @State private var showingEditMatch = false
    @State private var showingDeleteAlert = false
    @Environment(\.presentationMode) var presentationMode
    @State private var showingLiveScoring = false
    @State private var showFinalRanking = false
    @State private var showStartErrorAlert = false
    @State private var startErrorMessage = ""
    // --- NUEVO: Determinar si el usuario es participante ---
    private var isCurrentUserParticipant: Bool {
        guard let currentUserId = SupabaseService.shared.currentUserId else { return false }
        return match.players?.contains(where: { $0.userId?.lowercased() == currentUserId.lowercased() }) ?? false
    }
    
    init(match: Binding<QuickMatch>, isScoringActive: Binding<Bool>) {
        _match = match
        _isScoringActive = isScoringActive
        _viewModel = StateObject(wrappedValue: QuickMatchDetailViewModel(match: match.wrappedValue))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                MatchHeaderView(match: match)
                
                HStack {
                    StatusBadge(status: match.status.rawValue)
                    Spacer()
                }
                .padding(.horizontal)
                
                MatchInfoView(match: match)
                
                PlayersView(match: match) { player in
                    selectedPlayer = player
                    showingScorecard = true
                }
                
                ActionButtonsView()
            }
            .padding(.vertical)
        }
        .navigationTitle("Detalle del Partido")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingScorecard) {
            if let player = selectedPlayer, let course = match.course {
                ScorecardView(
                    participant: Tournament.Participant(
                        id: player.id,
                        userId: player.userId,
                        name: player.name,
                        handicap: player.handicap,
                        gender: player.gender,
                        teeColor: player.teeColor,
                        scores: player.scores,
                        totalScore: player.totalScore,
                        position: nil
                    ),
                    course: course,
                    isEditable: false,
                    scoringType: match.scoringType
                )
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if (match.status == .upcoming || match.status == .pending) && isCurrentUserParticipant {
                    Menu {
                        Button("Editar") {
                            showingEditMatch = true
                        }
                        Button("Eliminar", role: .destructive) {
                            showingDeleteAlert = true
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
        .sheet(isPresented: $showingEditMatch) {
            EditMatchView(
                match: $match,
                onDismiss: { showingEditMatch = false }
            )
        }
        .alert("¿Eliminar Partido?", isPresented: $showingDeleteAlert) {
            Button("Cancelar", role: .cancel) { }
            Button("Eliminar", role: .destructive) {
                Task {
                    await viewModel.deleteMatch()
                    presentationMode.wrappedValue.dismiss()
                }
            }
        } message: {
            Text("Esta acción no se puede deshacer. ¿Estás seguro de que quieres eliminar este partido?")
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .background(
            NavigationLink(
                destination: LiveScoringView(
                    match: match,
                    onFinish: { updatedMatch in
                        match = updatedMatch
                    }
                ),
                isActive: Binding(
                    get: { showingLiveScoring && isCurrentUserParticipant },
                    set: { showingLiveScoring = $0 }
                )
            ) { EmptyView() }
            .hidden()
        )
        .safeAreaInset(edge: .bottom) {
            if match.status == .inProgress && isCurrentUserParticipant {
                Button(action: {
                    showingLiveScoring = true
                }) {
                    Text("Scoring en vivo")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.primary)
                        .cornerRadius(10)
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                }
            }
        }
        .onAppear {
            // (Eliminar todos los prints y logs de debug de estado de partido, usuario actual, jugadores y cambios de showingLiveScoring)
        }
        .onChange(of: showingLiveScoring) { newValue in
            // (Eliminar todos los prints y logs de debug de estado de partido, usuario actual, jugadores y cambios de showingLiveScoring)
        }
        .sheet(isPresented: $showFinalRanking) {
            FinalRankingModal(players: match.players ?? [], scoringType: match.scoringType, isPresented: $showFinalRanking, gameMode: match.gameMode, course: match.course)
        }
    }
    
    @ViewBuilder
    private func ActionButtonsView() -> some View {
        if (match.status == .upcoming || match.status == .pending) && isCurrentUserParticipant {
            Button(action: {
                if !isCurrentUserParticipant {
                    startErrorMessage = "No eres participante de este partido."
                    showStartErrorAlert = true
                    return
                }
                if match.status != .upcoming && match.status != .pending {
                    startErrorMessage = "El partido no está en estado 'upcoming' o 'pending'."
                    showStartErrorAlert = true
                    return
                }
                Task {
                    await viewModel.startMatch()
                    if let updatedMatch = viewModel.updatedMatch {
                        match = updatedMatch
                        showingLiveScoring = true
                    } else if let errorMsg = viewModel.errorMessage {
                        startErrorMessage = "Error al iniciar partido: \(errorMsg)"
                        showStartErrorAlert = true
                    } else {
                        startErrorMessage = "Error desconocido al iniciar el partido."
                        showStartErrorAlert = true
                    }
                }
            }) {
                Text("Iniciar Partido")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(AppColors.primary)
                    .cornerRadius(10)
            }
            .padding(.horizontal)
            .alert(isPresented: $showStartErrorAlert) {
                Alert(title: Text("No se pudo iniciar el partido"), message: Text(startErrorMessage), dismissButton: .default(Text("OK")))
            }
        }
        
        if match.status == .completed {
            Button(action: { showFinalRanking = true }) {
                Text("Ver Clasificación Final")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(AppColors.accent)
                    .cornerRadius(10)
            }
            .padding(.horizontal)
        }
    }
}



struct InfoCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(AppColors.primary)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                Text(value)
                    .font(.headline)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct PlayerCard: View {
    let player: QuickMatch.Player
    let course: GolfCourse?
    let gameMode: GameMode?
    let onTap: () -> Void
    let isFourball: Bool

    // Función para mapear el color del tee a un Color de SwiftUI
    func colorForTee(_ color: String) -> Color {
        switch color.lowercased() {
        case "amarillas": return Color.yellow.opacity(0.55)
        case "blancas": return Color.white.opacity(0.95)
        case "azules": return Color.blue.opacity(0.28)
        case "rojas": return Color.red.opacity(0.28)
        case "negras": return Color.black.opacity(0.28)
        case "verdes": return Color.green.opacity(0.28)
        default: return Color(.systemGray5)
        }
    }

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            // Avatar circular verde con inicial
            ZStack {
                Circle()
                    .fill(AppColors.primary)
                    .frame(width: 36, height: 36)
                Text(String(player.name.prefix(1)).uppercased())
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }
            // Info principal
            VStack(alignment: .leading, spacing: 6) {
                // Nombre en mayúsculas y negrita
                Text(player.name.uppercased())
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.black)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .layoutPriority(1)
                // Fila de badges compactos
                HStack(spacing: 6) {
                    // Badge género + color tee
                    HStack(spacing: 4) {
                        Image(systemName: player.gender.rawValue.lowercased() == "femenino" ? "person.fill" : "person.fill")
                            .font(.system(size: 11))
                            .foregroundColor(.white)
                        Circle()
                            .fill(colorForTee(player.teeColor ?? ""))
                            .frame(width: 11, height: 11)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 1)
                            )
                    }
                    .frame(minWidth: 38)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.gray)
                    .cornerRadius(6)
                    // Badge HCE compacto
                    if let handicap = player.handicap as Double? {
                        HStack(spacing: 2) {
                            Text("HCE:")
                                .font(.caption2)
                                .foregroundColor(.white)
                            Text(String(format: "%.1f", handicap))
                                .font(.caption2)
                                .foregroundColor(.white)
                        }
                        .frame(minWidth: 44)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.gray)
                        .cornerRadius(6)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                    }
                    // Badge HCJ compacto
                    if let course = course {
                        let hcj = HandicapCalculator.calculateHCJ(for: player, course: course, mode: gameMode)
                        HStack(spacing: 2) {
                            Text("HCJ:")
                                .font(.caption2)
                                .foregroundColor(.white)
                            Text("\(hcj)")
                                .font(.caption2)
                                .foregroundColor(.white)
                        }
                        .frame(minWidth: 44)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.gray)
                        .cornerRadius(6)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                    }
                }
            }
            Spacer(minLength: 4)
            // Puntuación total (si existe)
            if let totalScore = player.totalScore {
                Text("\(totalScore)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.primary)
            }
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 8)
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 1)
        .onTapGesture { onTap() }
        .padding(.horizontal)
    }
}

class QuickMatchDetailViewModel: ObservableObject {
    @Published var showError = false
    @Published var errorMessage: String? = nil
    @Published var updatedMatch: QuickMatch?
    
    private let match: QuickMatch
    private let supabaseService = SupabaseService.shared
    
    init(match: QuickMatch) {
        self.match = match
    }
    
    func startMatch() async {
        do {
            try await supabaseService.updateQuickMatchStatus(match.id, status: .inProgress)
            await MainActor.run {
                var updated = match
                updated.status = .inProgress
                self.updatedMatch = updated
                // Forzar una actualización de la vista
                objectWillChange.send()
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                showError = true
            }
        }
    }

    func deleteMatch() async {
        do {
            try await supabaseService.deleteQuickMatch(id: match.id)
            await MainActor.run {
                self.updatedMatch = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                showError = true
            }
        }
    }
}

// NUEVA VISTA: EditMatchView
struct EditMatchView: View {
    @Binding var match: QuickMatch
    var onDismiss: () -> Void
    @Environment(\.presentationMode) var presentationMode

    // Estados locales para edición
    @State private var editedPlayers: [QuickMatch.Player] = []
    @State private var editedTees: [String] = []
    @State private var editedGameModeId: String?
    @State private var editedScoringTypeId: String?
    @State private var isSaving = false
    @State private var showDeleteAlert = false
    @State private var availableGameModes: [GameMode] = []
    @State private var availableScoringTypes: [ScoringType] = []

    // Método para cargar datos de referencia
    private func loadReferenceData() async {
        do {
            let gameModes = try await SupabaseService.shared.fetchGameModes()
            let scoringTypes = try await SupabaseService.shared.fetchScoringTypes()
            await MainActor.run {
                self.availableGameModes = gameModes
                self.availableScoringTypes = scoringTypes
            }
        } catch {
            print("❌ [ERROR] Error al cargar datos de referencia:", error)
        }
    }

    // Método para guardar cambios en Supabase
    private func saveChanges() async {
        await MainActor.run { isSaving = true }
        
        do {
            print("🔍 [DEBUG] Guardando cambios en partido \(match.id)")
            print("  - Modo de juego: \(editedGameModeId)")
            print("  - Tipo de puntuación: \(editedScoringTypeId)")
            
            // Actualizar el partido en Supabase
            let matchData: [String: String?] = [
                "game_mode_id": editedGameModeId,
                "scoring_type_id": editedScoringTypeId
            ]
            try await SupabaseService.shared.updateQuickMatch(id: match.id, matchData: matchData)

            // Actualizar jugadores en Supabase
            print("  - Actualizando datos de jugadores:")
            for player in editedPlayers {
                print("    * Jugador: \(player.name)")
                print("      - Tee: \(player.teeColor ?? "nil")")
                print("      - HCE: \(player.handicap)")
                print("      - Género: \(player.gender.rawValue)")
                
                let playerData: [String: String?] = [
                    "tee_color": player.teeColor
                ]
                try await SupabaseService.shared.updateQuickMatchPlayerField(id: player.id, data: playerData)
            }

            // Actualizar el binding local
            match.players = editedPlayers
            match.gameModeId = editedGameModeId
            match.scoringTypeId = editedScoringTypeId

            print("✅ [DEBUG] Cambios guardados correctamente")
            await MainActor.run { isSaving = false }
            presentationMode.wrappedValue.dismiss()
            onDismiss()
        } catch {
            print("❌ [ERROR] Error al guardar cambios:", error)
            await MainActor.run { isSaving = false }
        }
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Jugadores")) {
                    ForEach(editedPlayers.indices, id: \.self) { idx in
                        HStack {
                            Text(editedPlayers[idx].name)
                            Spacer()
                            if let tees = match.course?.tees {
                                Picker("Tee", selection: $editedPlayers[idx].teeColor) {
                                    ForEach(tees, id: \.id) { tee in
                                        Text(tee.color.uppercased()).tag(Optional(tee.color))
                                    }
                                }
                                .pickerStyle(MenuPickerStyle())
                                .frame(width: 100)
                            }
                            Button(action: {
                                editedPlayers.remove(at: idx)
                            }) {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                            }
                        }
                    }
                }
                Section(header: Text("Modo de Juego")) {
                    Picker("Modo de Juego", selection: $editedGameModeId) {
                        ForEach(availableGameModes) { mode in
                            Text(mode.displayName).tag(Optional(mode.id))
                        }
                    }
                }
                Section(header: Text("Tipo de Puntuación")) {
                    Picker("Tipo de Puntuación", selection: $editedScoringTypeId) {
                        ForEach(availableScoringTypes) { type in
                            Text(type.displayName).tag(Optional(type.id))
                        }
                    }
                }
            }
            .navigationTitle("Editar Partido")
            .navigationBarItems(
                leading: Button("Cancelar") {
                    presentationMode.wrappedValue.dismiss()
                    onDismiss()
                },
                trailing: Button(isSaving ? "Guardando..." : "Guardar") {
                    Task {
                        await saveChanges()
                    }
                }.disabled(isSaving || editedPlayers.isEmpty)
            )
            .onAppear {
                self.editedPlayers = (match.players ?? []).map { player in
                    var p = player
                    if let tees = match.course?.tees {
                        p.teeColor = GolfCourse.Tee.getAppropriateTee(for: p.gender.rawValue, tees: tees)
                    }
                    return p
                }
                self.editedTees = match.players?.compactMap { $0.teeColor ?? "" } ?? []
                self.editedGameModeId = match.gameModeId
                self.editedScoringTypeId = match.scoringTypeId
                Task {
                    await loadReferenceData()
                }
            }
        }
    }
}

// Modal de clasificación final
struct FinalRankingModal: View {
    let players: [QuickMatch.Player]
    let scoringType: ScoringType?
    @Binding var isPresented: Bool
    let gameMode: GameMode?
    let course: GolfCourse?

    private var isFoursome: Bool {
        guard let name = gameMode?.name.lowercased().replacingOccurrences(of: "_", with: "-") else { return false }
        return name == "foursome" || name == "greensome-chapman" || name == "chapman" || name == "greensomechapman"
    }
    private var pairs: [[QuickMatch.Player]] {
        stride(from: 0, to: players.count, by: 2).map { idx in
            Array(players.dropFirst(idx).prefix(2))
        }
    }
    private var totalHoyos: Int {
        players.first?.scores?.count ?? 0
    }
    private func hcjPareja(_ pair: [QuickMatch.Player], course: GolfCourse?) -> Int {
        guard let course = course, pair.count == 2 else { return 0 }
        let hcj1 = HandicapCalculator.calculateHCJ(for: pair[0], course: course, mode: nil)
        let hcj2 = HandicapCalculator.calculateHCJ(for: pair[1], course: course, mode: nil)
        return Int(round(Double(hcj1 + hcj2) * 0.5))
    }
    private func totalGolpes(_ pair: [QuickMatch.Player]) -> Int {
        // En Foursome, ambos jugadores tienen el mismo score por hoyo
        // porque juegan la misma bola
        guard let scoresCount = pair.first?.scores?.count else { return 0 }
        var total = 0
        for h in 0..<scoresCount {
            // Tomamos el score del primer jugador de la pareja
            // ya que ambos tienen el mismo score
            if let score = pair.first?.scores?[String(h + 1)], score > 0 {
                total += score
            }
        }
        return total
    }
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                VStack {
                    Text("Clasificación Final")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.top, 30)
                        .padding(.bottom, 16)
                }
                .frame(maxWidth: .infinity)
                .background(AppColors.primary)
                ScrollView {
                    VStack(spacing: 16) {
                        if isFoursome, course != nil {
                            // CLASIFICACIÓN POR PAREJAS
                            let sortedPairs = pairs.enumerated().map { (idx, pair) in
                                let hcj = hcjPareja(pair, course: course)
                                let golpes = totalGolpes(pair)
                                
                                // Calcular puntuación según el tipo de scoring
                                var puntos: Int = 0
                                var neto: Int = 0
                                
                                if let scoringType = scoringType {
                                    switch scoringType.name.lowercased() {
                                    case "stableford":
                                        // Calcular puntos stableford por pareja
                                        if let scores = pair.first?.scores {
                                            for (holeKey, score) in scores {
                                                if score > 0, let holeNumber = Int(holeKey), let holes = course?.holes, holes.indices.contains(holeNumber - 1) {
                                                    let hole = holes[holeNumber - 1]
                                                    let extra = ScoringService.shared.calculateExtraStrokes(handicap: hcj, holeIndex: hole.handicapIndex)
                                                    let netScore = score - extra
                                                    let points = ScoreCalculation.calculateStablefordScore(par: hole.par, strokes: netScore)
                                                    puntos += points
                                                }
                                            }
                                        }
                                    case "matchplay":
                                        // Para match play, usar golpes brutos (se calcula por hoyos ganados)
                                        neto = golpes
                                    default:
                                        // Stroke play - calcular neto
                                        if let scores = pair.first?.scores {
                                            for (holeKey, score) in scores {
                                                if score > 0, let holeNumber = Int(holeKey), let holes = course?.holes, holes.indices.contains(holeNumber - 1) {
                                                    let hole = holes[holeNumber - 1]
                                                    let extra = ScoringService.shared.calculateExtraStrokes(handicap: hcj, holeIndex: hole.handicapIndex)
                                                    let netScore = score - extra - hole.par
                                                    neto += netScore
                                                }
                                            }
                                        }
                                    }
                                }
                                
                                return (idx: idx, pair: pair, golpes: golpes, hcj: hcj, puntos: puntos, neto: neto)
                            }
                            // ORDENACIÓN FUERA DEL VIEWBUILDER
                            let sortedPairsFinal: [(idx: Int, pair: [QuickMatch.Player], golpes: Int, hcj: Int, puntos: Int, neto: Int)] = {
                                if let scoringType = scoringType {
                                    switch scoringType.name.lowercased() {
                                    case "stableford":
                                        return sortedPairs.sorted { $0.puntos > $1.puntos }
                                    case "matchplay":
                                        return sortedPairs.sorted { $0.golpes < $1.golpes }
                                    default:
                                        return sortedPairs.sorted { $0.neto < $1.neto }
                                    }
                                } else {
                                    return sortedPairs.sorted { $0.golpes < $1.golpes }
                                }
                            }()
                            ForEach(Array(sortedPairsFinal.enumerated()), id: \.element.idx) { rank, item in
                                VStack(spacing: 12) {
                                    HStack(spacing: 16) {
                                        Text("#\(rank+1)")
                                            .font(.title2)
                                            .fontWeight(.bold)
                                            .foregroundColor(rank == 0 ? .yellow : AppColors.primary)
                                            .frame(width: 38)
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Pareja \(rank+1)")
                                                .font(.headline)
                                                .fontWeight(rank == 0 ? .bold : .regular)
                                                .foregroundColor(rank == 0 ? AppColors.accent : AppColors.primary)
                                            Text(item.pair.map { $0.name }.joined(separator: " + "))
                                                .font(.subheadline)
                                                .foregroundColor(.gray)
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        VStack(alignment: .trailing, spacing: 4) {
                                            if let scoringType = scoringType {
                                                switch scoringType.name.lowercased() {
                                                case "stableford":
                                                    Text("\(item.puntos) ptos")
                                                        .font(.title3)
                                                        .fontWeight(.bold)
                                                        .foregroundColor(AppColors.accent)
                                                case "matchplay":
                                                    Text("\(item.golpes) golpes")
                                                        .font(.title3)
                                                        .fontWeight(.bold)
                                                        .foregroundColor(AppColors.accent)
                                                default:
                                                    Text("\(item.neto)")
                                                        .font(.title3)
                                                        .fontWeight(.bold)
                                                        .foregroundColor(AppColors.accent)
                                                }
                                            } else {
                                                Text("\(item.golpes) golpes")
                                                    .font(.title3)
                                                    .fontWeight(.bold)
                                                    .foregroundColor(AppColors.accent)
                                            }
                                            Text("HCJ: \(item.hcj)")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                    }
                                    if rank == 0 {
                                        Text("¡Pareja Ganadora!")
                                            .font(.caption)
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 4)
                                            .background(AppColors.success)
                                            .cornerRadius(8)
                                    }
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(rank == 0 ? AppColors.primary.opacity(0.08) : Color.white)
                                        .shadow(color: AppColors.primary.opacity(0.07), radius: 4, x: 0, y: 2)
                                )
                            }
                        } else if let type = scoringType {
                            // --- CLASIFICACIÓN INDIVIDUAL (actual) ---
                            let ranking = calculateFinalRanking(type: type)
                            if ranking.isEmpty {
                                Text("No hay datos para mostrar la clasificación.")
                                    .foregroundColor(.gray)
                                    .padding()
                            } else {
                                ForEach(ranking.indices, id: \ .self) { idx in
                                    let item = ranking[idx]
                                    HStack(spacing: 16) {
                                        // Puesto
                                        Text("#\(idx+1)")
                                            .font(.title2)
                                            .fontWeight(.bold)
                                            .foregroundColor(idx == 0 ? .yellow : AppColors.primary)
                                            .frame(width: 38)
                                        // Nombre
                                        Text(item.player.name)
                                            .font(.headline)
                                            .fontWeight(idx == 0 ? .bold : .regular)
                                            .foregroundColor(idx == 0 ? AppColors.accent : AppColors.primary)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        // Puntos/neto
                                        if type.name.lowercased() == "stableford" {
                                            Text("\(item.points) ptos")
                                                .font(.title3)
                                                .fontWeight(.bold)
                                                .foregroundColor(AppColors.accent)
                                        } else {
                                            Text("\(item.neto)")
                                                .font(.title3)
                                                .fontWeight(.bold)
                                                .foregroundColor(AppColors.accent)
                                        }
                                        // HCE
                                        Text("HCE: \(item.player.handicap, specifier: "%.1f")")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(idx == 0 ? AppColors.primary.opacity(0.08) : Color.white)
                                            .shadow(color: AppColors.primary.opacity(0.07), radius: 4, x: 0, y: 2)
                                    )
                                }
                            }
                        } else {
                            Text("No hay datos suficientes para mostrar la clasificación.")
                                .foregroundColor(.gray)
                                .padding()
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 18)
                }
                Spacer()
                Button("Cerrar") {
                    isPresented = false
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
            .background(AppColors.background.ignoresSafeArea())
        }
    }
    // Cálculo de ranking final con desempate por mejor handicap
    func calculateFinalRanking(type: ScoringType) -> [RankingItem] {
        if type.name.lowercased() == "stableford" {
            let items = players.map { player in
                RankingItem(player: player, points: player.totalStableford ?? 0, neto: 0)
            }
            // Ordenar por puntos descendente, desempate por menor handicap
            return items.sorted { ($0.points, -$0.player.handicap) > ($1.points, -$1.player.handicap) }
        } else {
            let items = players.map { player in
                RankingItem(player: player, points: 0, neto: player.totalNet ?? 0)
            }
            // Ordenar por neto ascendente, desempate por menor handicap
            return items.sorted { ($0.neto, -$0.player.handicap) < ($1.neto, -$1.player.handicap) }
        }
    }
    struct RankingItem {
        let player: QuickMatch.Player
        let points: Int
        let neto: Int
    }
} 
