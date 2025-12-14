//
//  TournamentViewModel.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import Foundation
import SwiftUI

class TournamentViewModel: ObservableObject {
    @Published var tournaments: [Tournament] = []
    @Published var filteredTournaments: [Tournament] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedFilter: TournamentStatus = .upcoming
    @Published var searchText = ""
    
    enum TournamentStatus: String, CaseIterable {
        case upcoming = "Próximos"
        case inProgress = "En curso"
        case completed = "Finalizados"
        
        var statusFilter: Tournament.TournamentStatus {
            switch self {
            case .upcoming: return .upcoming
            case .inProgress: return .inProgress
            case .completed: return .completed
            }
        }
    }
    
    private let supabaseService = SupabaseService.shared
    
    init() {
        // Inicialización
        Task {
            await fetchTournaments()
        }
    }
    
    func updateFilteredTournaments() {
        filteredTournaments = filterTournaments(searchText: searchText, filter: selectedFilter, tournaments: tournaments)
    }
    
    @MainActor
    func fetchTournaments() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedTournaments = try await supabaseService.fetchTournaments()
            self.tournaments = fetchedTournaments
            updateFilteredTournaments()
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    @MainActor
    func createTournament(_ tournament: Tournament) async throws -> Tournament {
        isLoading = true
        errorMessage = nil
        
        do {
            let newTournament = try await supabaseService.createTournament(tournament)
            self.tournaments.append(newTournament)
            updateFilteredTournaments()
            isLoading = false
            return newTournament
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    private func filterTournaments(searchText: String, filter: TournamentStatus, tournaments: [Tournament]) -> [Tournament] {
        tournaments.filter { tournament in
            let matchesFilter = tournament.status == filter.statusFilter
            let matchesSearch = searchText.isEmpty || 
                               tournament.name.localizedCaseInsensitiveContains(searchText) || 
                               tournament.course?.name.localizedCaseInsensitiveContains(searchText) ?? false
            return matchesFilter && matchesSearch
        }
    }
} 