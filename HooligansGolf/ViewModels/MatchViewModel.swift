//
//  MatchViewModel.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import Foundation
import SwiftUI

@MainActor
class MatchViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var individualMatches: [IndividualMatch] = []
    @Published var fourballMatches: [FourballMatch] = []
    @Published var foursomeMatches: [FoursomeMatch] = []
    @Published var greensomeMatches: [GreensomeMatch] = []
    @Published var scrambleMatches: [ScrambleMatch] = []
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedMatchType: MatchType = .individual
    @Published var selectedFilter: MatchStatusFilter = .all
    @Published var searchText = ""
    
    // MARK: - Enums
    enum MatchType: String, CaseIterable {
        case individual = "Individual"
        case fourball = "Fourball"
        case foursome = "Foursome"
        case greensome = "Greensome"
        case scramble = "Scramble"
        
        var displayName: String {
            switch self {
            case .individual: return "Individual"
            case .fourball: return "Fourball"
            case .foursome: return "Foursome"
            case .greensome: return "Greensome"
            case .scramble: return "Scramble"
            }
        }
    }
    
    enum MatchStatusFilter: String, CaseIterable {
        case all = "Todos"
        case scheduled = "Programados"
        case pending = "Pendientes"
        case upcoming = "Próximos"
        case inProgress = "En curso"
        case completed = "Completados"
        case cancelled = "Cancelados"
        
        var statusFilter: String? {
            switch self {
            case .all: return nil
            case .scheduled: return "scheduled"
            case .pending: return "pending"
            case .upcoming: return "upcoming"
            case .inProgress: return "in_progress"
            case .completed: return "completed"
            case .cancelled: return "cancelled"
            }
        }
    }
    
    // MARK: - Private Properties
    private let supabaseService = SupabaseService.shared
    
    // MARK: - Initialization
    init() {
        // Inicialización
    }
    
    // MARK: - Public Methods
    
    func fetchAllMatches() async {
        isLoading = true
        errorMessage = nil
        
        do {
            async let individual = supabaseService.fetchIndividualMatches()
            async let fourball = supabaseService.fetchFourballMatches()
            async let foursome = supabaseService.fetchFoursomeMatches()
            async let greensome = supabaseService.fetchGreensomeMatches()
            async let scramble = supabaseService.fetchScrambleMatches()
            
            let (individualResult, fourballResult, foursomeResult, greensomeResult, scrambleResult) = await (try individual, try fourball, try foursome, try greensome, try scramble)
            
            self.individualMatches = individualResult
            self.fourballMatches = fourballResult
            self.foursomeMatches = foursomeResult
            self.greensomeMatches = greensomeResult
            self.scrambleMatches = scrambleResult
            
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func fetchMatchesByType(_ type: MatchType) async {
        isLoading = true
        errorMessage = nil
        
        do {
            switch type {
            case .individual:
                let matches = try await supabaseService.fetchIndividualMatches()
                self.individualMatches = matches
            case .fourball:
                let matches = try await supabaseService.fetchFourballMatches()
                self.fourballMatches = matches
            case .foursome:
                let matches = try await supabaseService.fetchFoursomeMatches()
                self.foursomeMatches = matches
            case .greensome:
                let matches = try await supabaseService.fetchGreensomeMatches()
                self.greensomeMatches = matches
            case .scramble:
                let matches = try await supabaseService.fetchScrambleMatches()
                self.scrambleMatches = matches
            }
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    // MARK: - Create Methods
    
    func createIndividualMatch(_ match: IndividualMatch) async throws -> IndividualMatch {
        isLoading = true
        errorMessage = nil
        
        do {
            let newMatch = try await supabaseService.createIndividualMatch(match)
            self.individualMatches.append(newMatch)
            isLoading = false
            return newMatch
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    func createFourballMatch(_ match: FourballMatch) async throws -> FourballMatch {
        isLoading = true
        errorMessage = nil
        
        do {
            let newMatch = try await supabaseService.createFourballMatch(match)
            self.fourballMatches.append(newMatch)
            isLoading = false
            return newMatch
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    func createFoursomeMatch(_ match: FoursomeMatch) async throws -> FoursomeMatch {
        isLoading = true
        errorMessage = nil
        
        do {
            let newMatch = try await supabaseService.createFoursomeMatch(match)
            self.foursomeMatches.append(newMatch)
            isLoading = false
            return newMatch
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    func createGreensomeMatch(_ match: GreensomeMatch) async throws -> GreensomeMatch {
        isLoading = true
        errorMessage = nil
        
        do {
            let newMatch = try await supabaseService.createGreensomeMatch(match)
            self.greensomeMatches.append(newMatch)
            isLoading = false
            return newMatch
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    func createScrambleMatch(_ match: ScrambleMatch) async throws -> ScrambleMatch {
        isLoading = true
        errorMessage = nil
        
        do {
            let newMatch = try await supabaseService.createScrambleMatch(match)
            self.scrambleMatches.append(newMatch)
            isLoading = false
            return newMatch
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Update Methods
    
    func updateIndividualMatchStatus(_ matchId: String, status: IndividualMatch.MatchStatus) async {
        do {
            try await supabaseService.updateIndividualMatchStatus(matchId, status: status)
            if let index = individualMatches.firstIndex(where: { $0.id == matchId }) {
                individualMatches[index].status = status
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func updateFourballMatchStatus(_ matchId: String, status: FourballMatch.MatchStatus) async {
        do {
            try await supabaseService.updateFourballMatchStatus(matchId, status: status)
            if let index = fourballMatches.firstIndex(where: { $0.id == matchId }) {
                fourballMatches[index].status = status
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func updateFoursomeMatchStatus(_ matchId: String, status: FoursomeMatch.MatchStatus) async {
        do {
            try await supabaseService.updateFoursomeMatchStatus(matchId, status: status)
            if let index = foursomeMatches.firstIndex(where: { $0.id == matchId }) {
                foursomeMatches[index].status = status
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func updateGreensomeMatchStatus(_ matchId: String, status: GreensomeMatch.MatchStatus) async {
        do {
            try await supabaseService.updateGreensomeMatchStatus(matchId, status: status)
            if let index = greensomeMatches.firstIndex(where: { $0.id == matchId }) {
                greensomeMatches[index].status = status
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func updateScrambleMatchStatus(_ matchId: String, status: ScrambleMatch.MatchStatus) async {
        do {
            try await supabaseService.updateScrambleMatchStatus(matchId, status: status)
            if let index = scrambleMatches.firstIndex(where: { $0.id == matchId }) {
                scrambleMatches[index].status = status
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    // MARK: - Helper Methods
    
    func getMatchesForType(_ type: MatchType) -> [Any] {
        switch type {
        case .individual:
            return individualMatches
        case .fourball:
            return fourballMatches
        case .foursome:
            return foursomeMatches
        case .greensome:
            return greensomeMatches
        case .scramble:
            return scrambleMatches
        }
    }
    
    func getFilteredMatches(for type: MatchType) -> [Any] {
        let matches = getMatchesForType(type)
        return filterMatches(matches: matches, searchText: searchText, filter: selectedFilter)
    }
    
    private func filterMatches(matches: [Any], searchText: String, filter: MatchStatusFilter) -> [Any] {
        return matches.filter { match in
            // Implementar filtrado específico para cada tipo de match
            // Por ahora retornamos todos los matches
            return true
        }
    }
} 