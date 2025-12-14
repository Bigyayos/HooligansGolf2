//
//  GameConfigurationViewModel.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import Foundation
import SwiftUI

@MainActor
class GameConfigurationViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var gameModes: [GameMode] = []
    @Published var scoringTypes: [ScoringType] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    private let supabaseService = SupabaseService.shared
    
    // MARK: - Initialization
    init() {
        // Inicialización
    }
    
    // MARK: - Public Methods
    
    func fetchGameModes() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let modes = try await supabaseService.fetchGameModes()
            self.gameModes = modes
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func fetchScoringTypes() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let types = try await supabaseService.fetchScoringTypes()
            self.scoringTypes = types
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func fetchAllConfigurations() async {
        isLoading = true
        errorMessage = nil
        
        do {
            async let modes = supabaseService.fetchGameModes()
            async let types = supabaseService.fetchScoringTypes()
            
            let (modesResult, typesResult) = await (try modes, try types)
            
            self.gameModes = modesResult
            self.scoringTypes = typesResult
            
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    // MARK: - Helper Methods
    
    func getGameMode(by id: String) -> GameMode? {
        return gameModes.first { $0.id == id }
    }
    
    func getScoringType(by id: String) -> ScoringType? {
        return scoringTypes.first { $0.id == id }
    }
    

    
    func getGameModes(for playerCount: Int) -> [GameMode] {
        return gameModes.filter { $0.minPlayers <= playerCount && $0.maxPlayers >= playerCount }
    }
    
    func getDefaultGameMode() -> GameMode? {
        // Retornar el primer modo de juego o uno específico por defecto
        return gameModes.first
    }
    
    func getDefaultScoringType() -> ScoringType? {
        // Retornar el primer tipo de puntuación o uno específico por defecto
        return scoringTypes.first
    }
    
    // MARK: - Validation Methods
    
    func validatePlayerCount(_ count: Int, for gameMode: GameMode) -> Bool {
        return count >= gameMode.minPlayers && count <= gameMode.maxPlayers
    }
    
    func getMinPlayers(for gameMode: GameMode) -> Int {
        return gameMode.minPlayers
    }
    
    func getMaxPlayers(for gameMode: GameMode) -> Int {
        return gameMode.maxPlayers
    }
    
    // MARK: - Display Methods
    
    func getGameModeDisplayName(for id: String) -> String {
        return getGameMode(by: id)?.displayName ?? "Modo de juego desconocido"
    }
    
    func getScoringTypeDisplayName(for id: String) -> String {
        return getScoringType(by: id)?.displayName ?? "Tipo de puntuación desconocido"
    }
    
    func getGameModeDescription(for id: String) -> String? {
        return getGameMode(by: id)?.description
    }
    
    func getScoringTypeDescription(for id: String) -> String? {
        return getScoringType(by: id)?.description
    }
} 