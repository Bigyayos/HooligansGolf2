//
//  QuickMatchViewModel.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import Foundation
import SwiftUI

@MainActor
class QuickMatchViewModel: ObservableObject {
    @Published var quickMatches: [QuickMatch] = []
    @Published var userQuickMatches: [QuickMatch] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedFilter: MatchStatusFilter = .all
    @Published var searchText = ""
    
    enum MatchStatusFilter: String, CaseIterable {
        case all = "Todos"
        case scheduled = "Programados"
        case pending = "Pendientes"
        case upcoming = "Próximos"
        case inProgress = "En curso"
        case completed = "Completados"
        case cancelled = "Cancelados"
        
        var statusFilter: QuickMatch.MatchStatus? {
            switch self {
            case .all: return nil
            case .scheduled: return .scheduled
            case .pending: return .pending
            case .upcoming: return .upcoming
            case .inProgress: return .inProgress
            case .completed: return .completed
            case .cancelled: return .cancelled
            }
        }
    }
    
    private let supabaseService = SupabaseService.shared
    
    init() {
        // Inicialización
    }
    
    func updateFilteredMatches() {
        _ = filterMatches(searchText: searchText, filter: selectedFilter, matches: quickMatches)
        // Aquí podrías actualizar una propiedad @Published para los matches filtrados
    }
    
    func fetchQuickMatches() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let matches = try await supabaseService.fetchQuickMatches()
            self.quickMatches = matches
            updateFilteredMatches()
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func fetchUserQuickMatches(userId: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let matches = try await supabaseService.fetchQuickMatchesForUser(userId: userId)
            self.userQuickMatches = matches
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func createQuickMatch(_ match: QuickMatch) async throws -> QuickMatch {
        isLoading = true
        errorMessage = nil
        
        do {
            let newMatchDB = try await supabaseService.createQuickMatch(match)
            // Convertir QuickMatchDB a QuickMatch
            // QuickMatchDB solo contiene el id, así que usamos los datos originales del match
            let newMatch = QuickMatch(
                id: newMatchDB.id,
                courseId: match.courseId,
                course: match.course,
                date: match.date,
                format: match.format,
                status: match.status,
                creatorId: match.creatorId,
                createdAt: match.createdAt,
                updatedAt: match.updatedAt,
                gameModeId: match.gameModeId,
                scoringTypeId: match.scoringTypeId,
                gameMode: match.gameMode,
                scoringType: match.scoringType,
                players: match.players,
                location: match.location,
                imageUrl: match.imageUrl
            )
            self.quickMatches.append(newMatch)
            updateFilteredMatches()
            isLoading = false
            return newMatch
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    func updateQuickMatchStatus(_ matchId: String, status: QuickMatch.MatchStatus) async {
        do {
            try await supabaseService.updateQuickMatchStatus(matchId, status: status)
            // Actualizar el match local
            if let index = quickMatches.firstIndex(where: { $0.id == matchId }) {
                quickMatches[index].status = status
            }
            updateFilteredMatches()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func updateQuickMatchPlayer(id: String, playerData: SupabaseService.QuickMatchPlayerUpdate) async {
        do {
            try await supabaseService.updateQuickMatchPlayer(id: id, playerData: playerData)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func deleteQuickMatch(id: String) async {
        do {
            try await supabaseService.deleteQuickMatch(id: id)
            // Remover el match de la lista local
            quickMatches.removeAll { $0.id == id }
            updateFilteredMatches()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func filterMatches(searchText: String, filter: MatchStatusFilter, matches: [QuickMatch]) -> [QuickMatch] {
        matches.filter { match in
            let matchesFilter = filter.statusFilter == nil || match.status == filter.statusFilter
            let matchesSearch = searchText.isEmpty || 
                               match.course?.name.localizedCaseInsensitiveContains(searchText) ?? false ||
                               match.location?.localizedCaseInsensitiveContains(searchText) ?? false
            return matchesFilter && matchesSearch
        }
    }
} 