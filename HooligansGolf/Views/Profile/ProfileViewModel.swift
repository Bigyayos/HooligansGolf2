import Foundation
import SwiftUI

class ProfileViewModel: ObservableObject {
    @Published var tournamentHistory: [TournamentHistoryItem] = []
    @Published var matchHistory: [MatchHistoryItem] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    private let supabaseService = SupabaseService.shared
    
    func loadUserHistory(userId: String? = nil) async {
        await MainActor.run { self.isLoading = true; self.errorMessage = nil }
        
        // Usar el ID del usuario autenticado si no se proporciona uno
        let actualUserId: String
        if let userId = userId {
            actualUserId = userId
        } else if let currentUserId = supabaseService.currentUserId {
            actualUserId = currentUserId
            print("🔍 [ProfileViewModel] Usando ID del usuario autenticado: \(actualUserId)")
        } else {
            print("❌ [ProfileViewModel] No hay usuario autenticado")
            await MainActor.run {
                self.errorMessage = "No hay usuario autenticado"
                self.isLoading = false
            }
            return
        }
        
        do {
            // Verificar el usuario actual autenticado
            await supabaseService.debugCurrentUser()
            
            // Función de depuración para verificar partidos completados
            await supabaseService.debugCompletedMatchesForUser(userId: actualUserId)
            
            // Nueva función de depuración específica para el problema
            await supabaseService.debugFetchQuickMatchesForUser(userId: actualUserId)
            
            // Cargar torneos
            let tournaments = try await supabaseService.fetchTournamentsForUser(userId: actualUserId)
            let tournamentItems = tournaments.map { t in
                // Buscar el participante del usuario
                let participant = t.participants?.first(where: { $0.userId == actualUserId })
                return TournamentHistoryItem(
                    id: t.id,
                    name: t.name,
                    date: t.date,
                    score: participant?.totalScore ?? 0,
                    position: participant?.position ?? 0
                )
            }
            
            // Cargar partidos
            print("🔍 [ProfileViewModel] Cargando partidos para userId:", actualUserId)
            let matches = try await supabaseService.fetchQuickMatchesForUser(userId: actualUserId)
            print("📊 [ProfileViewModel] Total partidos obtenidos:", matches.count)
            print("📊 [ProfileViewModel] Estados de partidos:", matches.map { $0.status.rawValue })
            
            let completedMatches = matches.filter { $0.status == .completed }
            print("📊 [ProfileViewModel] Partidos completados encontrados:", completedMatches.count)
            
            let matchItems = completedMatches.map { m in
                let player = m.players?.first(where: { $0.userId?.lowercased() == actualUserId.lowercased() })
                print("📊 [ProfileViewModel] Procesando partido \(m.id) - jugador: \(player?.name ?? "no encontrado")")
                return MatchHistoryItem(
                    id: m.id,
                    courseName: m.course?.name ?? "-",
                    date: m.date,
                    score: player?.totalScore ?? 0
                )
            }
            
            print("📊 [ProfileViewModel] Match items creados:", matchItems.count)
            
            await MainActor.run {
                self.tournamentHistory = tournamentItems
                self.matchHistory = matchItems
                self.isLoading = false
            }
        } catch {
            print("❌ [ProfileViewModel] Error al cargar historial:", error)
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
} 