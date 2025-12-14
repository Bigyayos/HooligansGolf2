import SwiftUI

struct MatchIdWrapper: Identifiable {
    let id: String
}

struct QuickMatchesView: View {
    @StateObject private var viewModel = QuickMatchViewModel()
    @State private var showingCreateMatch = false
    @State private var spectatorMatchId: MatchIdWrapper? = nil
    @State private var selectedMatch: QuickMatch? = nil
    
    private func isCurrentUserParticipant(match: QuickMatch) -> Bool {
        guard let currentUserId = SupabaseService.shared.currentUserId else { return false }
        return match.players?.contains(where: { $0.userId?.lowercased() == currentUserId.lowercased() }) ?? false
    }
    
    var body: some View {
        NavigationView {
            QuickMatchesContentView(
                viewModel: viewModel,
                showingCreateMatch: $showingCreateMatch,
                spectatorMatchId: $spectatorMatchId,
                selectedMatch: $selectedMatch,
                isCurrentUserParticipant: isCurrentUserParticipant
            )
        }
        .task {
            await viewModel.fetchQuickMatches()
        }
    }
}

struct QuickMatchesContentView: View {
    @ObservedObject var viewModel: QuickMatchViewModel
    @Binding var showingCreateMatch: Bool
    @Binding var spectatorMatchId: MatchIdWrapper?
    @Binding var selectedMatch: QuickMatch?
    let isCurrentUserParticipant: (QuickMatch) -> Bool
    
    var body: some View {
        QuickMatchesMainContent(
            viewModel: viewModel,
            showingCreateMatch: $showingCreateMatch,
            spectatorMatchId: $spectatorMatchId,
            selectedMatch: $selectedMatch,
            isCurrentUserParticipant: isCurrentUserParticipant
        )
        .navigationTitle("Partidos")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: {
                    showingCreateMatch = true
                }) {
                    Image(systemName: "plus")
                }
            }
        }
    }
}

struct QuickMatchesMainContent: View {
    @ObservedObject var viewModel: QuickMatchViewModel
    @Binding var showingCreateMatch: Bool
    @Binding var spectatorMatchId: MatchIdWrapper?
    @Binding var selectedMatch: QuickMatch?
    let isCurrentUserParticipant: (QuickMatch) -> Bool
    
    var body: some View {
        Group {
            if viewModel.isLoading {
                LoadingView()
            } else if viewModel.quickMatches.isEmpty {
                QuickMatchesEmptyStateView(showingCreateMatch: $showingCreateMatch)
            } else {
                MatchesListView(
                    viewModel: viewModel,
                    spectatorMatchId: $spectatorMatchId,
                    selectedMatch: $selectedMatch,
                    isCurrentUserParticipant: isCurrentUserParticipant
                )
            }
        }
        .sheet(isPresented: $showingCreateMatch) {
            CreateMatchView(matchType: .individual)
                .onDisappear {
                    Task {
                        await viewModel.fetchQuickMatches()
                    }
                }
        }
        .background(
            NavigationLink(
                destination: selectedMatch.map { match in
                    QuickMatchDetailView(match: .constant(match), isScoringActive: .constant(false))
                },
                isActive: Binding(
                    get: { selectedMatch != nil },
                    set: { if !$0 { selectedMatch = nil } }
                )
            ) { EmptyView() }
            .hidden()
        )
        .sheet(item: $spectatorMatchId) { matchIdWrapper in
            MatchSpectatorView(matchId: matchIdWrapper.id)
        }
        .refreshable {
            await viewModel.fetchQuickMatches()
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK", role: .cancel) { 
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}

struct LoadingView: View {
    var body: some View {
        ProgressView("Cargando partidos...")
    }
}

struct QuickMatchesEmptyStateView: View {
    @Binding var showingCreateMatch: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "figure.golf")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("No hay partidos programados")
                .font(.title2)
                .foregroundColor(.gray)
            Button(action: {
                showingCreateMatch = true
            }) {
                Text("Crear Partido")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(AppColors.primary)
                    .cornerRadius(10)
            }
        }
    }
}

struct MatchesListView: View {
    @ObservedObject var viewModel: QuickMatchViewModel
    @Binding var spectatorMatchId: MatchIdWrapper?
    @Binding var selectedMatch: QuickMatch?
    let isCurrentUserParticipant: (QuickMatch) -> Bool
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 15) {
                ForEach($viewModel.quickMatches) { $match in
                    MatchRowView(
                        match: match,
                        spectatorMatchId: $spectatorMatchId,
                        selectedMatch: $selectedMatch,
                        isCurrentUserParticipant: isCurrentUserParticipant
                    )
                }
            }
            .padding()
        }
    }
}

struct MatchRowView: View {
    let match: QuickMatch
    @Binding var spectatorMatchId: MatchIdWrapper?
    @Binding var selectedMatch: QuickMatch?
    let isCurrentUserParticipant: (QuickMatch) -> Bool
    
    var body: some View {
        VStack {
            Button(action: {
                if isCurrentUserParticipant(match) {
                    selectedMatch = match
                } else {
                    spectatorMatchId = MatchIdWrapper(id: match.id)
                }
            }) {
                QuickMatchCard(match: match)
            }
            .buttonStyle(PlainButtonStyle())
            Button(action: { spectatorMatchId = MatchIdWrapper(id: match.id) }) {
                Text("Ver como espectador")
                    .font(.caption)
                    .foregroundColor(.blue)
                    .padding(.top, 2)
            }
        }
    }
}

struct QuickMatchCard: View {
    let match: QuickMatch
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Cabecera con imagen del campo
            if let imageUrl = match.course?.imageUrl {
                AsyncImage(url: URL(string: imageUrl)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(height: 120)
                .clipped()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                // Nombre del campo y fecha
                HStack {
                    Text(match.course?.name ?? "Campo no disponible")
                        .font(.headline)
                    Spacer()
                    Text(match.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                // Modo de juego y tipo de puntuación
                HStack {
                    Label(match.gameMode?.displayName ?? "Modo desconocido", systemImage: "figure.golf")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Spacer()
                    Label(match.scoringType?.displayName ?? "Puntuación desconocida", systemImage: "list.number")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                // Estado del partido
                HStack {
                    StatusBadge(status: match.status.rawValue)
                    Spacer()
                }
                
                // Jugadores
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(match.players ?? []) { player in
                            PlayerChip(player: player)
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct PlayerChip: View {
    let player: QuickMatch.Player
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(Color.blue.opacity(0.2))
                .frame(width: 20, height: 20)
                .overlay(
                    Text(String(player.name.prefix(1)).uppercased())
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                )
            
            Text(player.name)
                .font(.caption)
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}



 