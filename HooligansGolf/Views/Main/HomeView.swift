//
//  HomeView.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var searchText = ""
    
    // Datos de ejemplo
    private let upcomingTournaments = [
        Tournament(id: "1", name: "Torneo Primavera", courseId: "1", course: nil, date: Date().addingTimeInterval(86400 * 3), format: Tournament.GameFormat.medalPlay.rawValue, status: .upcoming, creatorId: "user123", participants: []),
        Tournament(id: "2", name: "Copa Verano", courseId: "2", course: nil, date: Date().addingTimeInterval(86400 * 7), format: Tournament.GameFormat.stableford.rawValue, status: .upcoming, creatorId: "user456", participants: [])
    ]
    
    private let nearbyCourses = [
        GolfCourse(id: "1", name: "Club de Golf La Moraleja", location: "Madrid", latitude: nil, longitude: nil, imageUrl: nil, holes: [], tees: []),
        GolfCourse(id: "2", name: "Real Club de Golf La Herrería", location: "San Lorenzo del Escorial", latitude: nil, longitude: nil, imageUrl: nil, holes: [], tees: [])
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Buscador
                    SearchBar(text: $searchText, placeholder: "Buscar torneos, campos, jugadores...")
                        .padding(.horizontal)
                    
                    // Cabecera de bienvenida y estadísticas
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Bienvenid@,")
                            .font(.headline)
                            .foregroundColor(AppColors.text.opacity(0.7))
                        
                        Text(authViewModel.currentUser?.name ?? "Golfista")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.text)
                    }
                    .padding(.horizontal)
                    
                    // Tarjeta de estadísticas
                    StatsCard(handicap: authViewModel.currentUser?.handicap ?? 0,
                             tournamentsPlayed: authViewModel.currentUser?.tournamentsPlayed ?? 0,
                             quickMatchesPlayed: authViewModel.currentUser?.quickMatchesPlayed ?? 0)
                    .padding(.horizontal)
                    
                    // Torneos próximos
                    SectionHeader(title: "Torneos Próximos", actionLabel: "Ver todos")
                        .padding(.horizontal)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(upcomingTournaments) { tournament in
                                TournamentCard(tournament: tournament)
                                    .frame(width: 280, height: 150)
                            }
                            
                            Button(action: {
                                // Navegar a crear torneo
                            }) {
                                VStack {
                                    Image(systemName: "plus.circle")
                                        .font(.system(size: 30))
                                    Text("Crear torneo")
                                }
                                .frame(width: 150, height: 150)
                                .background(AppColors.primary.opacity(0.1))
                                .cornerRadius(15)
                                .foregroundColor(AppColors.primary)
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Campos cercanos
                    SectionHeader(title: "Campos cercanos", actionLabel: "Ver todos")
                        .padding(.horizontal)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(nearbyCourses) { course in
                                GolfCourseCard(course: course)
                                    .frame(width: 280, height: 180)
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 80)
                }
                .padding(.vertical)
            }
            .background(AppColors.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: {
                        // Acción para acceder a configuración
                    }) {
                        Image(systemName: "gearshape")
                            .foregroundColor(AppColors.primary)
                    }
                }
            }
        }
    }
}

// Componentes reutilizables
struct SearchBar: View {
    @Binding var text: String
    var placeholder: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(AppColors.text.opacity(0.5))
            
            TextField(placeholder, text: $text)
                .foregroundColor(AppColors.text)
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(AppColors.text.opacity(0.5))
                }
            }
        }
        .padding(10)
        .background(Color.white)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(AppColors.secondary.opacity(0.3), lineWidth: 1)
        )
    }
}

struct StatsCard: View {
    var handicap: Double
    var tournamentsPlayed: Int
    var quickMatchesPlayed: Int
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("Tu Hándicap")
                    .font(.subheadline)
                    .foregroundColor(AppColors.text.opacity(0.7))
                
                Text(String(format: "%.1f", handicap))
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.primary)
            }
            
            Spacer()
            
            VStack(alignment: .center, spacing: 5) {
                Text("\(tournamentsPlayed)")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.primary)
                
                Text("Torneos")
                    .font(.caption)
                    .foregroundColor(AppColors.text.opacity(0.7))
            }
            
            Spacer()
            
            VStack(alignment: .center, spacing: 5) {
                Text("\(quickMatchesPlayed)")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.primary)
                
                Text("Partidos")
                    .font(.caption)
                    .foregroundColor(AppColors.text.opacity(0.7))
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct SectionHeader: View {
    var title: String
    var actionLabel: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(AppColors.text)
            
            Spacer()
            
            Button(action: {
                // Acción para ver todos
            }) {
                Text(actionLabel)
                    .font(.subheadline)
                    .foregroundColor(AppColors.primary)
            }
        }
    }
}

struct TournamentCard: View {
    var tournament: Tournament
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(tournament.name)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.text)
                    
                    Text(tournament.course?.name ?? "Campo por confirmar")
                        .font(.subheadline)
                        .foregroundColor(AppColors.text.opacity(0.7))
                }
                
                Spacer()
                
                Text(tournament.format.rawValue)
                    .font(.caption)
                    .padding(5)
                    .background(AppColors.secondary.opacity(0.2))
                    .foregroundColor(AppColors.secondary)
                    .cornerRadius(5)
            }
            
            Divider()
            
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(AppColors.primary)
                
                Text(formatDate(tournament.date))
                    .font(.subheadline)
                    .foregroundColor(AppColors.text)
            }
            
            HStack {
                Image(systemName: "person.3")
                    .foregroundColor(AppColors.primary)
                
                Text("\(tournament.participants?.count ?? 0) participantes")
                    .font(.subheadline)
                    .foregroundColor(AppColors.text)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.string(from: date)
    }
}

struct GolfCourseCard: View {
    var course: GolfCourse
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Imagen del campo
            ZStack(alignment: .bottomLeading) {
                Rectangle()
                    .fill(AppColors.accent.opacity(0.3))
                    .frame(height: 120)
                    .cornerRadius(10)
                
                Text(course.name)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(10)
                    .shadow(radius: 1)
            }
            
            HStack {
                Image(systemName: "mappin.and.ellipse")
                    .foregroundColor(AppColors.primary)
                
                Text(course.location)
                    .font(.subheadline)
                    .foregroundColor(AppColors.text)
            }
        }
        .padding(.bottom)
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    HomeView()
        .environmentObject(AuthViewModel())
} 
