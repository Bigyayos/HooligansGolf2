//
//  TournamentsView.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import SwiftUI

struct TournamentsView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = TournamentViewModel()
    @State private var showingCreateTournament = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Cabecera con filtros
                VStack {
                    SearchBar(text: $viewModel.searchText, placeholder: "Buscar torneos...")
                        .padding(.horizontal)
                    
                    // Picker para filtrar por estado
                    Picker("Filtro", selection: $viewModel.selectedFilter) {
                        ForEach(TournamentViewModel.TournamentStatus.allCases, id: \.self) { filter in
                            Text(filter.rawValue).tag(filter)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    .padding(.bottom)
                }
                .background(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                
                if viewModel.isLoading {
                    // Estado de carga
                    VStack {
                        Spacer()
                        ProgressView()
                            .scaleEffect(1.5)
                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.primary))
                        Text("Cargando torneos...")
                            .font(.subheadline)
                            .foregroundColor(AppColors.text.opacity(0.7))
                            .padding(.top)
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppColors.background)
                } else if let errorMessage = viewModel.errorMessage {
                    // Estado de error
                    VStack(spacing: 20) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 50))
                            .foregroundColor(AppColors.error)
                        
                        Text("Error al cargar torneos")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                        
                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundColor(AppColors.text.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button(action: {
                            Task {
                                await viewModel.fetchTournaments()
                            }
                        }) {
                            Text("Reintentar")
                                .font(.headline)
                                .padding()
                                .background(AppColors.primary)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppColors.background)
                } else if viewModel.filteredTournaments.isEmpty {
                    // Lista vacía
                    VStack(spacing: 20) {
                        Image(systemName: "trophy")
                            .font(.system(size: 50))
                            .foregroundColor(AppColors.secondary)
                        
                        Text("No hay torneos \(viewModel.selectedFilter.rawValue.lowercased())")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                        
                        Button(action: {
                            showingCreateTournament = true
                        }) {
                            Text("Crear nuevo torneo")
                                .font(.headline)
                                .padding()
                                .background(AppColors.primary)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppColors.background)
                } else {
                    // Lista de torneos
                    ScrollView {
                        LazyVStack(spacing: 15) {
                            ForEach(viewModel.filteredTournaments) { tournament in
                                NavigationLink(destination: TournamentDetailPreview(tournament: tournament)) {
                                    TournamentListItem(tournament: tournament)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding()
                    }
                    .background(AppColors.background)
                }
            }
            .navigationTitle("Torneos")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: {
                        showingCreateTournament = true
                    }) {
                        Image(systemName: "plus")
                            .foregroundColor(AppColors.primary)
                    }
                }
            }
            .sheet(isPresented: $showingCreateTournament) {
                CreateTournamentView(viewModel: viewModel, userId: authViewModel.currentUser?.id ?? "")
            }
            .onAppear {
                if viewModel.tournaments.isEmpty {
                    Task {
                        await viewModel.fetchTournaments()
                    }
                }
            }
        }
    }
}

struct TournamentListItem: View {
    var tournament: Tournament
    
    var body: some View {
        HStack(spacing: 15) {
            // Icono de trofeo
            ZStack {
                Circle()
                    .fill(AppColors.primary.opacity(0.1))
                    .frame(width: 50, height: 50)
                
                Image(systemName: "trophy.fill")
                    .foregroundColor(AppColors.primary)
            }
            
            // Información del torneo
            VStack(alignment: .leading, spacing: 4) {
                Text(tournament.name)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.text)
                
                Text(tournament.course?.name ?? "Campo sin confirmar")
                    .font(.subheadline)
                    .foregroundColor(AppColors.text.opacity(0.7))
                
                HStack(spacing: 15) {
                    Label(formatDate(tournament.date), systemImage: "calendar")
                        .font(.caption)
                        .foregroundColor(AppColors.text.opacity(0.6))
                    
                    Label("\(tournament.participants?.count ?? 0) jugadores", systemImage: "person.3")
                        .font(.caption)
                        .foregroundColor(AppColors.text.opacity(0.6))
                }
            }
            
            Spacer()
            
            // Indicador de estado
            StatusIndicator(status: tournament.status)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.string(from: date)
    }
}

struct StatusIndicator: View {
    var status: Tournament.TournamentStatus
    
    var body: some View {
        Text(statusText)
            .font(.caption)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor.opacity(0.2))
            .foregroundColor(statusColor)
            .cornerRadius(8)
    }
    
    private var statusText: String {
        switch status {
        case .upcoming: return "Próximo"
        case .inProgress: return "En curso"
        case .completed: return "Finalizado"
        case .cancelled: return "Cancelado"
        }
    }
    
    private var statusColor: Color {
        switch status {
        case .upcoming: return AppColors.accent
        case .inProgress: return AppColors.primary
        case .completed: return AppColors.secondary
        case .cancelled: return AppColors.error
        }
    }
}

// Vista de detalle de torneo (simplemente como placeholder, se implementaría completamente en un archivo separado)
struct TournamentDetailPreview: View {
    var tournament: Tournament
    
    var body: some View {
        Text("Detalle del torneo: \(tournament.name)")
            .navigationTitle(tournament.name)
    }
}

// Vista de creación de torneo (simplemente como placeholder, se implementaría completamente en un archivo separado)
struct CreateTournamentView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var viewModel: TournamentViewModel
    var userId: String
    
    @State private var name = ""
    @State private var courseId = ""
    @State private var date = Date()
    @State private var format = Tournament.GameFormat.medalPlay.rawValue
    @State private var location = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Información del Torneo")) {
                    TextField("Nombre del torneo", text: $name)
                    TextField("Ubicación", text: $location)
                    DatePicker("Fecha", selection: $date, displayedComponents: [.date, .hourAndMinute])
                    Picker("Formato", selection: $format) {
                        Text("Medal Play").tag(Tournament.GameFormat.medalPlay.rawValue)
                        Text("Stableford").tag(Tournament.GameFormat.stableford.rawValue)
                        Text("Match Play").tag(Tournament.GameFormat.matchPlay.rawValue)
                    }
                }
            }
            .navigationTitle("Nuevo Torneo")
            .navigationBarItems(
                leading: Button("Cancelar") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Crear") {
                    createTournament()
                }
            )
        }
    }
    
    private func createTournament() {
        let tournament = Tournament(
            id: UUID().uuidString,
            name: name,
            courseId: courseId,
            course: nil,
            date: date,
            format: format,
            status: .upcoming,
            creatorId: userId,
            participants: []
        )
        
        Task {
            do {
                _ = try await viewModel.createTournament(tournament)
                presentationMode.wrappedValue.dismiss()
            } catch {
                // El error ya se maneja en el viewModel
                print("Error al crear el torneo: \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    TournamentsView()
        .environmentObject(AuthViewModel())
} 