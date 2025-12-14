import SwiftUI
import Charts

struct PlayerStatsView: View {
    let userId: String
    @StateObject private var viewModel = PlayerStatsViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header con avatar y nombre
                if let user = viewModel.user {
                    HStack(spacing: 16) {
                        if let imageUrl = user.profileImageUrl, let url = URL(string: imageUrl) {
                            AsyncImage(url: url) { image in
                                image.resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 60, height: 60)
                                    .clipShape(Circle())
                            } placeholder: {
                                Circle()
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(width: 60, height: 60)
                            }
                        } else {
                            Circle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 60, height: 60)
                                .overlay(
                                    Image(systemName: "person.fill")
                                        .font(.title)
                                        .foregroundColor(.gray)
                                )
                        }
                        VStack(alignment: .leading) {
                            Text(user.name)
                                .font(.title2)
                                .fontWeight(.bold)
                            Text(user.email)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                    }
                    .padding(.horizontal)
                }
                // Resumen de estadísticas principales
                VStack(spacing: 15) {
                    Text("Resumen")
                        .font(.title2)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                    HStack(spacing: 15) {
                        StatsCardView(
                            title: "Partidos",
                            value: "\(viewModel.totalMatches)",
                            icon: "figure.golf"
                        )
                        StatsCardView(
                            title: "Promedio Stableford",
                            value: String(format: "%.1f", viewModel.averageStableford ?? 0),
                            icon: "chart.bar"
                        )
                    }
                    .padding(.horizontal)
                    HStack(spacing: 15) {
                        StatsCardView(
                            title: "Mejor Stableford",
                            value: "\(viewModel.bestScore ?? 0)",
                            icon: "trophy"
                        )
                        StatsCardView(
                            title: "Handicap",
                            value: String(format: "%.1f", viewModel.currentHandicap ?? 0),
                            icon: "number"
                        )
                    }
                    .padding(.horizontal)
                }
                // Sección de logros (placeholder)
                VStack(alignment: .leading, spacing: 10) {
                    Text("Logros")
                        .font(.headline)
                        .padding(.horizontal)
                    // Aquí se mostrarán los iconos de logros desbloqueados
                    HStack(spacing: 12) {
                        // Ejemplo de icono de logro
                        Image(systemName: "star.fill").foregroundColor(.yellow)
                        // ...otros logros
                    }
                    .padding(.horizontal)
                }
                // Sección de comparativa con la comunidad (placeholder)
                VStack(alignment: .leading, spacing: 10) {
                    Text("Comparativa con la comunidad")
                        .font(.headline)
                        .padding(.horizontal)
                    // Aquí se mostrará la comparativa, por ejemplo: "Mejor que el 60% de usuarios"
                    Text("Próximamente: tu posición respecto a la comunidad")
                        .foregroundColor(.gray)
                        .padding(.horizontal)
                }
                // Sección de tendencia reciente (placeholder)
                VStack(alignment: .leading, spacing: 10) {
                    Text("Tendencia reciente")
                        .font(.headline)
                        .padding(.horizontal)
                    // Aquí se mostrará una flecha o mini gráfico de tendencia
                    Text("Próximamente: tendencia de tus últimos partidos")
                        .foregroundColor(.gray)
                        .padding(.horizontal)
                }
                // Sección de últimos partidos (placeholder)
                VStack(alignment: .leading, spacing: 10) {
                    Text("Últimos partidos")
                        .font(.headline)
                        .padding(.horizontal)
                    // Aquí se mostrará una lista compacta de los últimos partidos
                    Text("Próximamente: detalle de tus últimos partidos")
                        .foregroundColor(.gray)
                        .padding(.horizontal)
                }
                // Gráfico de puntuaciones
                VStack(alignment: .leading, spacing: 10) {
                    Text("Puntuaciones")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                    if let scoreData = viewModel.scoreHistory, !scoreData.isEmpty {
                        Chart(scoreData) { data in
                            BarMark(
                                x: .value("Fecha", data.date),
                                y: .value("Score", data.value)
                            )
                            .foregroundStyle(AppColors.primary)
                        }
                        .frame(height: 220)
                        .padding()
                    } else {
                        Text("No hay datos disponibles")
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Estadísticas")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            Task {
                await viewModel.loadStats(for: userId)
            }
        }
    }
}

struct StatsCardView: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(AppColors.primary)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// Modelo para los datos del gráfico
struct HandicapData: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
}

struct ScoreData: Identifiable {
    let id = UUID()
    let date: Date
    let value: Int
}

// ViewModel para manejar la lógica de las estadísticas
class PlayerStatsViewModel: ObservableObject {
    @Published var totalMatches: Int = 0
    @Published var bestScore: Int?
    @Published var averageStableford: Double?
    @Published var currentHandicap: Double?
    @Published var scoreHistory: [ScoreData]?
    @Published var isLoading: Bool = false
    @Published var user: AppUser? = nil
    private let supabaseService = SupabaseService.shared
    
    func loadStats(for userId: String) async {
        await MainActor.run { self.isLoading = true }
        do {
            let matches = try await supabaseService.fetchQuickMatchesForUser(userId: userId)
            // Filtrar solo partidos completados
            let completedMatches = matches.filter { $0.status == .completed }
            // Obtener los datos del jugador en cada partido completado
            let playerMatches: [(stableford: Int, date: Date)] = completedMatches.compactMap { match in
                guard let player = match.players?.first(where: { $0.userId == userId }),
                      let stableford = player.totalStableford else { return nil }
                return (stableford, match.date)
            }
            let totalMatches = playerMatches.count
            // Calcular promedio de stableford
            let stablefordScores = playerMatches.map { $0.stableford }
            let averageStableford = stablefordScores.isEmpty ? nil : Double(stablefordScores.reduce(0, +)) / Double(stablefordScores.count)
            // El mejor stableford (máximo)
            let bestScore = stablefordScores.max()
            let user = try await supabaseService.fetchUser(id: userId)
            let currentHandicap = user.handicap
            let scoreHistory: [ScoreData] = playerMatches.map { ScoreData(date: $0.date, value: $0.stableford) }
            await MainActor.run {
                self.totalMatches = totalMatches
                self.bestScore = bestScore
                self.averageStableford = averageStableford
                self.currentHandicap = currentHandicap
                self.scoreHistory = scoreHistory
                self.user = user
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.isLoading = false
            }
        }
    }
} 