//
//  GolfCoursesView.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import SwiftUI

struct GolfCoursesView: View {
    @StateObject private var viewModel = GolfCourseViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Cabecera con buscador
                VStack {
                    SearchBar(text: $viewModel.searchText, placeholder: "Buscar campos de golf...")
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
                        Text("Cargando campos...")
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
                        
                        Text("Error al cargar campos")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                        
                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundColor(AppColors.text.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button(action: {
                            Task {
                                await viewModel.fetchGolfCourses()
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
                } else if viewModel.filteredCourses.isEmpty {
                    // No se encontraron campos
                    VStack(spacing: 20) {
                        Image(systemName: "map")
                            .font(.system(size: 50))
                            .foregroundColor(AppColors.secondary)
                        
                        Text("No se encontraron campos")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppColors.background)
                } else {
                    // Lista de campos
                    ScrollView {
                        LazyVStack(spacing: 15) {
                            ForEach(viewModel.filteredCourses) { course in
                                NavigationLink(destination: GolfCourseDetailView(course: course)) {
                                    GolfCourseListItem(course: course)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding()
                    }
                    .background(AppColors.background)
                }
            }
            .navigationTitle("Campos de Golf")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if viewModel.golfCourses.isEmpty {
                    Task {
                        await viewModel.fetchGolfCourses()
                    }
                }
            }
        }
    }
}

struct GolfCourseListItem: View {
    var course: GolfCourse
    @State private var imageLoadError = false
    
    var body: some View {
        HStack(spacing: 15) {
            // Imagen del campo
            if let imageUrl = course.imageUrl, !imageLoadError {
                AsyncImage(url: URL(string: imageUrl)) { phase in
                    switch phase {
                    case .empty:
                        ZStack {
                            Rectangle()
                                .fill(AppColors.accent.opacity(0.2))
                                .frame(width: 80, height: 80)
                                .cornerRadius(8)
                            
                            ProgressView()
                        }
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 80, height: 80)
                            .clipped()
                            .cornerRadius(8)
                    case .failure(_):
                        ZStack {
                            Rectangle()
                                .fill(AppColors.accent.opacity(0.2))
                                .frame(width: 80, height: 80)
                                .cornerRadius(8)
                            
                            Image(systemName: "flag.fill")
                                .foregroundColor(AppColors.accent)
                                .font(.system(size: 24))
                        }
                        .onAppear { imageLoadError = true }
                    @unknown default:
                        ZStack {
                            Rectangle()
                                .fill(AppColors.accent.opacity(0.2))
                                .frame(width: 80, height: 80)
                                .cornerRadius(8)
                            
                            Image(systemName: "flag.fill")
                                .foregroundColor(AppColors.accent)
                                .font(.system(size: 24))
                        }
                    }
                }
            } else {
                ZStack {
                    Rectangle()
                        .fill(AppColors.accent.opacity(0.2))
                        .frame(width: 80, height: 80)
                        .cornerRadius(8)
                    
                    Image(systemName: "flag.fill")
                        .foregroundColor(AppColors.accent)
                        .font(.system(size: 24))
                }
            }
            
            // Información del campo
            VStack(alignment: .leading, spacing: 5) {
                Text(course.name)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.text)
                    .lineLimit(1)
                
                Label(course.location, systemImage: "mappin.and.ellipse")
                    .font(.subheadline)
                    .foregroundColor(AppColors.text.opacity(0.7))
                
                // Métricas ficticias
                HStack(spacing: 15) {
                    Label("18 hoyos", systemImage: "circle.grid.3x3.fill")
                        .font(.caption)
                        .foregroundColor(AppColors.text.opacity(0.7))
                    
                    Label("Par 72", systemImage: "flag.fill")
                        .font(.caption)
                        .foregroundColor(AppColors.text.opacity(0.7))
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(AppColors.primary.opacity(0.5))
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
    }
}

// MARK: - Componentes de GolfCourseDetailView
struct CourseHeaderImage: View {
    let course: GolfCourse
    let imageUrl: String?
    @Binding var imageLoadError: Bool
    
    var body: some View {
        ZStack(alignment: .bottom) {
            if let imageUrl = imageUrl, !imageLoadError {
                AsyncImage(url: URL(string: imageUrl)) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(height: 200)
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 200)
                            .clipped()
                    case .failure(_):
                        Rectangle()
                            .fill(AppColors.accent.opacity(0.3))
                            .frame(height: 200)
                            .onAppear { imageLoadError = true }
                    @unknown default:
                        Rectangle()
                            .fill(AppColors.accent.opacity(0.3))
                            .frame(height: 200)
                    }
                }
            } else {
                Rectangle()
                    .fill(AppColors.accent.opacity(0.3))
                    .frame(height: 200)
            }
            
            // Overlay con información
            VStack(alignment: .leading, spacing: 5) {
                Text(course.name)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(course.location)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [.black.opacity(0.7), .clear]),
                    startPoint: .bottom,
                    endPoint: .top
                )
            )
        }
    }
}

struct CourseInfoSection: View {
    let course: GolfCourse
    
    private var totalPar: Int {
        course.holes?.reduce(0) { $0 + $1.par } ?? 0
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            // Información básica
            VStack(alignment: .leading, spacing: 10) {
                Text("Información")
                    .font(.headline)
                    .foregroundColor(AppColors.text)
                HStack(spacing: 20) {
                    VStack {
                        Text("\(course.holes?.count ?? 18)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.primary)
                        Text("Hoyos")
                            .font(.caption)
                            .foregroundColor(AppColors.text.opacity(0.7))
                    }
                    VStack {
                        Text("\(totalPar)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.primary)
                        Text("Par")
                            .font(.caption)
                            .foregroundColor(AppColors.text.opacity(0.7))
                    }
                    VStack {
                        Text("\(totalPar)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.primary)
                        Text("Total")
                            .font(.caption)
                            .foregroundColor(AppColors.text.opacity(0.7))
                    }
                }
            }
            
            // Tees disponibles
            if let tees = course.tees, !tees.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Tees Disponibles")
                        .font(.headline)
                        .foregroundColor(AppColors.text)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(tees, id: \.id) { tee in
                                VStack {
                                    Text(tee.color)
                                        .font(.headline)
                                        .foregroundColor(AppColors.primary)
                                    Text("Rating: \(tee.rating, specifier: "%.1f")")
                                        .font(.caption)
                                        .foregroundColor(AppColors.text.opacity(0.7))
                                    Text("Slope: \(tee.slope, specifier: "%.1f")")
                                        .font(.caption)
                                        .foregroundColor(AppColors.text.opacity(0.7))
                                }
                                .padding(.horizontal, 15)
                                .padding(.vertical, 10)
                                .background(AppColors.accent.opacity(0.1))
                                .cornerRadius(8)
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct CourseActionButtons: View {
    @Binding var showingCreateTournament: Bool
    @Binding var showingCreateMatch: Bool
    
    var body: some View {
        HStack(spacing: 15) {
            Button(action: { showingCreateTournament = true }) {
                HStack {
                    Image(systemName: "trophy.fill")
                    Text("Crear Torneo")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(AppColors.primary)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            
            Button(action: { showingCreateMatch = true }) {
                HStack {
                    Image(systemName: "figure.golf")
                    Text("Crear Partido")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(AppColors.secondary)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Vista Principal de Detalle
struct GolfCourseDetailView: View {
    var course: GolfCourse
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showingCreateTournament = false
    @State private var showingCreateMatch = false
    @State private var imageLoadError = false
    @StateObject private var tournamentViewModel = TournamentViewModel()
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                CourseHeaderImage(
                    course: course,
                    imageUrl: course.imageUrl,
                    imageLoadError: $imageLoadError
                )
                
                CourseInfoSection(course: course)
                
                CourseActionButtons(
                    showingCreateTournament: $showingCreateTournament,
                    showingCreateMatch: $showingCreateMatch
                )
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingCreateTournament) {
            if let userId = authViewModel.currentUser?.id {
                CreateTournamentView(viewModel: tournamentViewModel, userId: userId)
            }
        }
        .sheet(isPresented: $showingCreateMatch) {
            CreateMatchView(matchType: .individual)
        }
    }
}

#Preview {
    GolfCoursesView()
} 