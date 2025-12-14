//
//  TournamentDetailView.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import SwiftUI

struct TournamentDetailView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = TournamentDetailViewModel()
    var tournament: Tournament
    
    @State private var showingAddParticipants = false
    @State private var showingScorecard = false
    @State private var selectedParticipant: Tournament.Participant?
    
    var isCreator: Bool {
        tournament.creatorId == authViewModel.currentUser?.id
    }
    
    var isParticipant: Bool {
        guard let userId = authViewModel.currentUser?.id else { return false }
        return tournament.participants?.contains { $0.userId == userId } ?? false
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                TournamentHeaderView()
                ParticipantsSectionView()
                LeaderboardSectionView()
            }
        }
        .navigationTitle("Detalle del Torneo")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddParticipants) {
            AddParticipantsView(tournament: tournament, viewModel: viewModel as! TournamentViewModel)
        }
    }
    
    @ViewBuilder
    private func TournamentHeaderView() -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text(tournament.name)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.text)
                    
                    Text(tournament.course?.name ?? "Campo no especificado")
                        .font(.headline)
                        .foregroundColor(AppColors.text.opacity(0.8))
                }
                
                Spacer()
                
                TournamentStatusIndicator(status: tournament.status)
            }
            
            Divider()
            
            TournamentDetailsView()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private func TournamentDetailsView() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            TournamentInfoRow(icon: "calendar", label: "Fecha", value: formatDate(tournament.date))
            
            TournamentInfoRow(icon: "flag.fill", label: "Formato", value: tournament.format.rawValue)
            
            TournamentInfoRow(icon: "person.3", label: "Participantes", value: "\(tournament.participants?.count ?? 0)")
            
            TournamentActionButtonsView()
        }
    }
    
    @ViewBuilder
    private func TournamentActionButtonsView() -> some View {
        if isCreator && tournament.status == .upcoming {
            Button(action: {
                viewModel.startTournament(tournamentId: tournament.id)
            }) {
                Text("Iniciar Torneo")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(AppColors.primary)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .disabled(tournament.participants?.isEmpty ?? true)
        } else if !isParticipant && tournament.status == .upcoming {
            Button(action: {
                viewModel.joinTournament(tournamentId: tournament.id, userId: authViewModel.currentUser?.id ?? "")
            }) {
                Text("Unirse al Torneo")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(AppColors.primary)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
    }
    
    @ViewBuilder
    private func ParticipantsSectionView() -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ParticipantsHeaderView()
            
            if tournament.participants?.isEmpty ?? true {
                EmptyParticipantsView()
            } else {
                ParticipantsListView()
            }
        }
    }
    
    @ViewBuilder
    private func ParticipantsHeaderView() -> some View {
        HStack {
            Text("Participantes")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(AppColors.text)
            
            Spacer()
            
            if isCreator && tournament.status == .upcoming {
                Button(action: {
                    showingAddParticipants = true
                }) {
                    Label("Añadir", systemImage: "person.badge.plus")
                        .font(.subheadline)
                        .foregroundColor(AppColors.primary)
                }
            }
        }
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private func EmptyParticipantsView() -> some View {
        HStack {
            Spacer()
            Text("No hay participantes aún")
                .font(.subheadline)
                .foregroundColor(AppColors.text.opacity(0.6))
                .padding()
            Spacer()
        }
    }
    
    @ViewBuilder
    private func ParticipantsListView() -> some View {
        ForEach(tournament.participants ?? []) { participant in
            ParticipantRowView(participant: participant)
        }
    }
    
    @ViewBuilder
    private func LeaderboardSectionView() -> some View {
        if tournament.status == .inProgress || tournament.status == .completed {
            VStack(alignment: .leading, spacing: 10) {
                Text("Clasificación")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.text)
                    .padding(.horizontal)
                
                LeaderboardView()
            }
        }
    }
    
    @ViewBuilder
    private func LeaderboardView() -> some View {
        if let participants = tournament.participants, !participants.isEmpty {
            VStack(spacing: 8) {
                ForEach(Array(participants.enumerated()), id: \.element.id) { index, participant in
                    LeaderboardRowView(participant: participant, rank: index + 1)
                }
            }
            .padding(.horizontal)
        }
    }
    
    @ViewBuilder
    private func ParticipantRowView(participant: Tournament.Participant) -> some View {
        ParticipantRow(
            participant: participant,
            showScores: tournament.status != .upcoming,
            isSelected: selectedParticipant?.id == participant.id
        )
        .contentShape(Rectangle())
        .onTapGesture {
            if tournament.status != .upcoming {
                selectedParticipant = participant
                showingScorecard = true
            }
        }
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private func LeaderboardRowView(participant: Tournament.Participant, rank: Int) -> some View {
        HStack {
            Text("\(rank)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(AppColors.primary)
                .frame(width: 30)
            
            Text(participant.name)
                .font(.subheadline)
                .foregroundColor(AppColors.text)
            
            Spacer()
            
            if let score = participant.totalScore {
                Text("\(score)")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.primary)
            }
        }
        .padding()
        .background(rank % 2 == 0 ? Color(.systemGray6) : Color.white)
        .cornerRadius(8)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func isBetterScore(_ score1: Int, _ score2: Int, format: String) -> Bool {
        // En Medal Play, menor puntuación es mejor
        // En Stableford, mayor puntuación es mejor
        return format == Tournament.GameFormat.medalPlay.rawValue ? score1 < score2 : score1 > score2
    }
}

// Vista para añadir participantes
struct AddParticipantsView: View {
    let tournament: Tournament
    let viewModel: TournamentViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedUsers: [AppUser] = []
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Añadir Participantes")
                    .font(.headline)
                    .padding()
                
                Spacer()
                
                Text("Funcionalidad en desarrollo")
                    .foregroundColor(.gray)
                
                Spacer()
            }
            .navigationBarItems(
                leading: Button("Cancelar") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Añadir") {
                    // Implementar lógica para añadir participantes
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }
}

// Vista de fila de participante
struct ParticipantRow: View {
    let participant: Tournament.Participant
    let showScores: Bool
    let isSelected: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(participant.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(AppColors.text)
                
                if showScores, let score = participant.totalScore {
                    Text("Puntuación: \(score)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(AppColors.primary)
            }
        }
        .padding()
        .background(isSelected ? AppColors.primary.opacity(0.1) : Color(.systemGray6))
        .cornerRadius(8)
    }
}

// Vista de indicador de estado
struct TournamentStatusIndicator: View {
    let status: Tournament.TournamentStatus
    
    var body: some View {
        Text(status.rawValue.capitalized)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor.opacity(0.2))
            .foregroundColor(statusColor)
            .cornerRadius(8)
    }
    
    private var statusColor: Color {
        switch status {
        case .upcoming:
            return .blue
        case .inProgress:
            return .green
        case .completed:
            return .orange
        case .cancelled:
            return .red
        }
    }
}

// Vista de fila de información del torneo
struct TournamentInfoRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(AppColors.primary)
                .frame(width: 20)
            
            Text(label)
                .font(.subheadline)
                .foregroundColor(AppColors.text.opacity(0.8))
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(AppColors.text)
        }
    }
}

// ViewModel para la vista de detalle del torneo
class TournamentDetailViewModel: ObservableObject {
    @Published var tournament: Tournament?
    @Published var isLoading = false
    @Published var error: IdentifiableError?
    
    private let supabaseService = SupabaseService.shared
    
    func loadTournamentDetails(tournamentId: String) {
        // Implementar carga de detalles del torneo
        // En un proyecto real, harías una llamada a la API
    }
    
    func startTournament(tournamentId: String) {
        // Implementar inicio del torneo
        // En un proyecto real, actualizarías el estado del torneo a 'inProgress'
    }
    
    func joinTournament(tournamentId: String, userId: String) {
        // Implementar unirse a un torneo
        // En un proyecto real, añadirías al usuario como participante
    }
}

#Preview {
    NavigationView {
        TournamentDetailView(
            tournament: Tournament(
                id: "1",
                name: "Torneo Primavera",
                courseId: "1",
                course: GolfCourse(id: "1", name: "Club de Golf La Moraleja", location: "Madrid", latitude: nil, longitude: nil, imageUrl: nil, holes: [], tees: []),
                date: Date().addingTimeInterval(86400 * 3),
                format: Tournament.GameFormat.medalPlay.rawValue,
                status: .upcoming,
                creatorId: "user123",
                participants: [
                    Tournament.Participant(
                        id: "p1",
                        userId: "user1",
                        name: "Carlos García",
                        handicap: 12.5,
                        gender: "male",
                        teeColor: "Amarillo",
                        scores: nil as [String: Int]?,
                        totalScore: nil as Int?,
                        position: nil as Int?
                    ),
                    Tournament.Participant(
                        id: "p2",
                        userId: "user2",
                        name: "Laura Martínez",
                        handicap: 18.3,
                        gender: "female",
                        teeColor: "Rojo",
                        scores: nil as [String: Int]?,
                        totalScore: nil as Int?,
                        position: nil as Int?
                    )
                ]
            )
        )
        .environmentObject(AuthViewModel())
    }
} 
