//
//  ProfileView.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showEditProfile = false
    @State private var showSettings = false
    @State private var showStats = false
    @State private var showMatches = false
    @State private var showTournaments = false
    @State private var selectedMatch: QuickMatch? = nil
    @State private var selectedTournament: Tournament? = nil
    @StateObject private var viewModel = ProfileViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 25) {
                    profileHeader
                    statsSection
                    tournamentsHistorySection
                    matchesHistorySection
                    logoutButton
                    Spacer(minLength: 80)
                }
            }
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle("Mi Perfil")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showEditProfile) {
                EditProfileView()
            }
            .sheet(isPresented: $showSettings) {
                SettingsDetailView()
            }
            .sheet(isPresented: $showStats) {
                if let userId = authViewModel.currentUser?.id {
                    PlayerStatsView(userId: userId)
                }
            }
            .sheet(isPresented: $showMatches) {
                QuickMatchesView()
            }
            .sheet(isPresented: $showTournaments) {
                TournamentsView()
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
            .background(
                NavigationLink(
                    destination: selectedTournament.map { tournament in
                        TournamentDetailView(tournament: tournament)
                    },
                    isActive: Binding(
                        get: { selectedTournament != nil },
                        set: { if !$0 { selectedTournament = nil } }
                    )
                ) { EmptyView() }
                .hidden()
            )
            .onAppear {
                Task {
                    await viewModel.loadUserHistory()
                }
            }
        }
    }
    
    private var profileHeader: some View {
        VStack(spacing: 20) {
            // Avatar y nombre
            VStack {
                if let imageUrl = authViewModel.currentUser?.profileImageUrl,
                   let url = URL(string: imageUrl) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                                .frame(width: 100, height: 100)
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                                .background(Circle().fill(Color.white))
                                .overlay(
                                    Circle()
                                        .stroke(AppColors.secondary, lineWidth: 3)
                                )
                        case .failure(_):
                            Image(systemName: "person.crop.circle.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 100, height: 100)
                                .foregroundColor(AppColors.primary)
                        @unknown default:
                            EmptyView()
                        }
                    }
                } else {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .foregroundColor(AppColors.primary)
                }
                Text(authViewModel.currentUser?.name ?? "Usuario")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.text)
            }
            // Botones de acción
            HStack(spacing: 20) {
                Button(action: {
                    showEditProfile = true
                }) {
                    Label("Editar Perfil", systemImage: "pencil")
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(AppColors.primary)
                        .cornerRadius(10)
                }
                Button(action: {
                    showSettings = true
                }) {
                    Label("Ajustes", systemImage: "gearshape")
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(AppColors.secondary)
                        .cornerRadius(10)
                }
            }
        }
        .padding(.vertical)
    }
    
    private var statsSection: some View {
        HStack(spacing: 15) {
            StatCard(
                title: "Hándicap",
                value: String(format: "%.1f", authViewModel.currentUser?.handicap ?? 0.0),
                icon: "figure.golf"
            )
            Button(action: { showTournaments = true }) {
                StatCard(
                    title: "Torneos",
                    value: "\(authViewModel.currentUser?.tournamentsPlayed ?? 0)",
                    icon: "trophy"
                )
            }
            .buttonStyle(PlainButtonStyle())
            Button(action: { showMatches = true }) {
                StatCard(
                    title: "Partidos",
                    value: "\(viewModel.matchHistory.count)",
                    icon: "sportscourt"
                )
            }
            .buttonStyle(PlainButtonStyle())
            Button(action: { showStats = true }) {
                StatCard(
                    title: "Estadísticas",
                    value: "",
                    icon: "chart.bar"
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal)
    }
    
    private var tournamentsHistorySection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Historial de Torneos")
                .font(.headline)
                .foregroundColor(AppColors.text)
                .padding(.horizontal)
            if viewModel.tournamentHistory.isEmpty {
                EmptyStateView(
                    message: "Aún no has participado en ningún torneo",
                    icon: "trophy"
                )
                .padding(.horizontal)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 15) {
                        ForEach(viewModel.tournamentHistory) { tournament in
                            Button(action: {
                                Task {
                                    if let userId = authViewModel.currentUser?.id {
                                        let tournaments = try? await SupabaseService.shared.fetchTournamentsForUser(userId: userId)
                                        if let found = tournaments?.first(where: { $0.id == tournament.id }) {
                                            await MainActor.run { selectedTournament = found }
                                        }
                                    }
                                }
                            }) {
                                HistoryItemCard(
                                    title: tournament.name,
                                    subtitle: formatDate(tournament.date),
                                    detail: "Posición \(tournament.position) • \(tournament.score) golpes",
                                    icon: "trophy"
                                )
                                .frame(width: 300)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
    
    private var matchesHistorySection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Historial de Partidos")
                .font(.headline)
                .foregroundColor(AppColors.text)
                .padding(.horizontal)
            if viewModel.matchHistory.isEmpty {
                EmptyStateView(
                    message: "Aún no has jugado ningún partido",
                    icon: "figure.golf"
                )
                .padding(.horizontal)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 15) {
                        ForEach(viewModel.matchHistory) { match in
                            Button(action: {
                                // Buscar el objeto QuickMatch completo (puedes guardar una lista en el viewModel si lo prefieres)
                                Task {
                                    if let userId = authViewModel.currentUser?.id {
                                        let matches = try? await SupabaseService.shared.fetchQuickMatchesForUser(userId: userId)
                                        if let found = matches?.first(where: { $0.id == match.id }) {
                                            await MainActor.run { selectedMatch = found }
                                        }
                                    }
                                }
                            }) {
                                HistoryItemCard(
                                    title: match.courseName,
                                    subtitle: formatDate(match.date),
                                    detail: "\(match.score) golpes",
                                    icon: "figure.golf"
                                )
                                .frame(width: 300)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
    
    private var logoutButton: some View {
        Button(action: {
            Task {
                do {
                    try await authViewModel.signOut()
                } catch {
                    // Handle error
                }
            }
        }) {
            Text("Cerrar Sesión")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(AppColors.error)
                .cornerRadius(10)
        }
        .padding(.horizontal)
        .padding(.top, 10)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.string(from: date)
    }
}

// Vista para cuando no hay elementos en el historial
struct EmptyStateView: View {
    var message: String
    var icon: String
    
    var body: some View {
        HStack {
            Spacer()
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 30))
                    .foregroundColor(AppColors.secondary)
                
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(AppColors.text.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            .padding()
            Spacer()
        }
        .background(Color.white.opacity(0.5))
        .cornerRadius(10)
    }
}

// Tarjeta de estadística
struct StatCard: View {
    var title: String
    var value: String
    var icon: String
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(AppColors.primary)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(AppColors.text)
            
            Text(title)
                .font(.caption)
                .foregroundColor(AppColors.text.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
    }
}

// Tarjeta para elementos del historial
struct HistoryItemCard: View {
    var title: String
    var subtitle: String
    var detail: String
    var icon: String
    
    var body: some View {
        HStack(spacing: 15) {
            // Icono
            ZStack {
                Circle()
                    .fill(AppColors.primary.opacity(0.1))
                    .frame(width: 45, height: 45)
                
                Image(systemName: icon)
                    .foregroundColor(AppColors.primary)
            }
            
            // Información
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(AppColors.text)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(AppColors.text.opacity(0.7))
                
                Text(detail)
                    .font(.caption)
                    .foregroundColor(AppColors.accent)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

// Modelos para los datos de ejemplo
struct TournamentHistoryItem: Identifiable {
    var id: String
    var name: String
    var date: Date
    var score: Int
    var position: Int
}

struct MatchHistoryItem: Identifiable {
    var id: String
    var courseName: String
    var date: Date
    var score: Int
}

// Vista de ajustes (simplemente como placeholder, se implementaría completamente en un archivo separado)
struct SettingsView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            Text("Configuración de la aplicación")
                .navigationTitle("Ajustes")
                .navigationBarItems(
                    trailing: Button("Cerrar") {
                        presentationMode.wrappedValue.dismiss()
                    }
                )
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthViewModel())
} 