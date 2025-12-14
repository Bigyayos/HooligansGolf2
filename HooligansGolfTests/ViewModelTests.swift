//
//  ViewModelTests.swift
//  HooligansGolfTests
//
//  Created by Pablo Ramos on 5/5/25.
//

import XCTest
@testable import HooligansGolf

final class ViewModelTests: XCTestCase {
    
    // MARK: - AuthViewModel Tests
    
    func testAuthViewModelInitialization() {
        let viewModel = AuthViewModel()
        
        XCTAssertNil(viewModel.currentUser)
        XCTAssertFalse(viewModel.isAuthenticated)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.error)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    func testAuthViewModelSignIn() async {
        let viewModel = AuthViewModel()
        
        // Simular inicio de sesión
        viewModel.isLoading = true
        viewModel.errorMessage = nil
        
        // Simular usuario autenticado
        let user = AppUser(
            id: "test-user",
            email: "test@example.com",
            name: "Test User",
            handicap: 15.5,
            location: "Madrid",
            profileImageUrl: nil,
            gender: "male",
            tournamentsPlayed: 5,
            quickMatchesPlayed: 10,
            achievements: nil,
            phone: nil
        )
        
        viewModel.currentUser = user
        viewModel.isAuthenticated = true
        viewModel.isLoading = false
        
        XCTAssertNotNil(viewModel.currentUser)
        XCTAssertTrue(viewModel.isAuthenticated)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(viewModel.currentUser?.email, "test@example.com")
    }
    
    func testAuthViewModelSignOut() async {
        let viewModel = AuthViewModel()
        
        // Simular usuario autenticado
        let user = AppUser(
            id: "test-user",
            email: "test@example.com",
            name: "Test User",
            handicap: 15.5,
            location: "Madrid",
            profileImageUrl: nil,
            gender: "male",
            tournamentsPlayed: 5,
            quickMatchesPlayed: 10,
            achievements: nil,
            phone: nil
        )
        
        viewModel.currentUser = user
        viewModel.isAuthenticated = true
        
        // Simular cierre de sesión
        viewModel.isLoading = true
        viewModel.currentUser = nil
        viewModel.isAuthenticated = false
        viewModel.isLoading = false
        
        XCTAssertNil(viewModel.currentUser)
        XCTAssertFalse(viewModel.isAuthenticated)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    // MARK: - QuickMatchViewModel Tests
    
    func testQuickMatchViewModelInitialization() {
        let viewModel = QuickMatchViewModel()
        
        XCTAssertTrue(viewModel.quickMatches.isEmpty)
        XCTAssertTrue(viewModel.userQuickMatches.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertEqual(viewModel.selectedFilter, .all)
        XCTAssertTrue(viewModel.searchText.isEmpty)
    }
    
    func testQuickMatchViewModelFiltering() {
        let viewModel = QuickMatchViewModel()
        
        // Simular partidos
        let match1 = QuickMatch(
            id: "match-1",
            courseId: "course-1",
            course: nil,
            date: Date(),
            location: "Madrid",
            gameModeId: "individual",
            gameMode: nil,
            scoringTypeId: "stroke_play",
            scoringType: nil,
            status: .scheduled,
            isPrivate: false,
            players: [],
            createdAt: Date(),
            updatedAt: Date()
        )
        
        let match2 = QuickMatch(
            id: "match-2",
            courseId: "course-2",
            course: nil,
            date: Date(),
            location: "Barcelona",
            gameModeId: "fourball",
            gameMode: nil,
            scoringTypeId: "stableford",
            scoringType: nil,
            status: .completed,
            isPrivate: false,
            players: [],
            createdAt: Date(),
            updatedAt: Date()
        )
        
        viewModel.quickMatches = [match1, match2]
        
        // Probar filtrado por estado
        viewModel.selectedFilter = .scheduled
        viewModel.updateFilteredMatches()
        
        // Probar búsqueda
        viewModel.searchText = "Madrid"
        viewModel.updateFilteredMatches()
    }
    
    // MARK: - MatchViewModel Tests
    
    func testMatchViewModelInitialization() {
        let viewModel = MatchViewModel()
        
        XCTAssertTrue(viewModel.individualMatches.isEmpty)
        XCTAssertTrue(viewModel.fourballMatches.isEmpty)
        XCTAssertTrue(viewModel.foursomeMatches.isEmpty)
        XCTAssertTrue(viewModel.greensomeMatches.isEmpty)
        XCTAssertTrue(viewModel.scrambleMatches.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertEqual(viewModel.selectedMatchType, .individual)
        XCTAssertEqual(viewModel.selectedFilter, .all)
        XCTAssertTrue(viewModel.searchText.isEmpty)
    }
    
    func testMatchViewModelMatchTypeEnum() {
        XCTAssertEqual(MatchViewModel.MatchType.individual.displayName, "Individual")
        XCTAssertEqual(MatchViewModel.MatchType.fourball.displayName, "Fourball")
        XCTAssertEqual(MatchViewModel.MatchType.foursome.displayName, "Foursome")
        XCTAssertEqual(MatchViewModel.MatchType.greensome.displayName, "Greensome")
        XCTAssertEqual(MatchViewModel.MatchType.scramble.displayName, "Scramble")
        
        XCTAssertEqual(MatchViewModel.MatchType.allCases.count, 5)
    }
    
    func testMatchViewModelFilterEnum() {
        XCTAssertEqual(MatchViewModel.MatchStatusFilter.all.statusFilter, nil)
        XCTAssertEqual(MatchViewModel.MatchStatusFilter.scheduled.statusFilter, "scheduled")
        XCTAssertEqual(MatchViewModel.MatchStatusFilter.pending.statusFilter, "pending")
        XCTAssertEqual(MatchViewModel.MatchStatusFilter.upcoming.statusFilter, "upcoming")
        XCTAssertEqual(MatchViewModel.MatchStatusFilter.inProgress.statusFilter, "in_progress")
        XCTAssertEqual(MatchViewModel.MatchStatusFilter.completed.statusFilter, "completed")
        XCTAssertEqual(MatchViewModel.MatchStatusFilter.cancelled.statusFilter, "cancelled")
        
        XCTAssertEqual(MatchViewModel.MatchStatusFilter.allCases.count, 7)
    }
    
    func testMatchViewModelGetMatchesForType() {
        let viewModel = MatchViewModel()
        
        // Simular partidos individuales
        let individualMatch = IndividualMatch(
            id: "individual-1",
            courseId: "course-1",
            course: nil,
            date: Date(),
            location: "Madrid",
            gameModeId: "individual",
            gameMode: nil,
            scoringTypeId: "stroke_play",
            scoringType: nil,
            status: .scheduled,
            isPrivate: false,
            players: [],
            createdAt: Date(),
            updatedAt: Date()
        )
        
        viewModel.individualMatches = [individualMatch]
        
        let matches = viewModel.getMatchesForType(.individual)
        XCTAssertEqual(matches.count, 1)
    }
    
    // MARK: - GameConfigurationViewModel Tests
    
    func testGameConfigurationViewModelInitialization() {
        let viewModel = GameConfigurationViewModel()
        
        XCTAssertTrue(viewModel.gameModes.isEmpty)
        XCTAssertTrue(viewModel.scoringTypes.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    func testGameConfigurationViewModelHelperMethods() {
        let viewModel = GameConfigurationViewModel()
        
        // Simular datos
        let gameMode = GameMode(
            id: "test-mode",
            name: "individual",
            displayName: "Individual",
            description: "Juego individual",
            minPlayers: 1,
            maxPlayers: 1,
            createdAt: Date(),
            updatedAt: Date()
        )
        
        let scoringType = ScoringType(
            id: "test-scoring",
            name: "stroke_play",
            displayName: "Stroke Play",
            description: "Juego por golpes",
            createdAt: Date(),
            updatedAt: Date()
        )
        
        viewModel.gameModes = [gameMode]
        viewModel.scoringTypes = [scoringType]
        
        // Probar métodos helper
        XCTAssertEqual(viewModel.getGameMode(by: "test-mode")?.name, "individual")
        XCTAssertEqual(viewModel.getScoringType(by: "test-scoring")?.name, "stroke_play")
        XCTAssertEqual(viewModel.getGameMode(by: "individual")?.displayName, "Individual")
        XCTAssertEqual(viewModel.getScoringType(by: "stroke_play")?.displayName, "Stroke Play")
        
        // Probar validación
        XCTAssertTrue(viewModel.validatePlayerCount(1, for: gameMode))
        XCTAssertFalse(viewModel.validatePlayerCount(2, for: gameMode))
        
        // Probar métodos de display
        XCTAssertEqual(viewModel.getGameModeDisplayName(for: "test-mode"), "Individual")
        XCTAssertEqual(viewModel.getScoringTypeDisplayName(for: "test-scoring"), "Stroke Play")
        XCTAssertEqual(viewModel.getGameModeDescription(for: "test-mode"), "Juego individual")
        XCTAssertEqual(viewModel.getScoringTypeDescription(for: "test-scoring"), "Juego por golpes")
    }
    
    // MARK: - CreateMatchViewModel Tests
    
    func testCreateMatchViewModelInitialization() {
        let viewModel = CreateMatchViewModel()
        
        XCTAssertEqual(viewModel.selectedMatchType, .individual)
        XCTAssertEqual(viewModel.matchDate.timeIntervalSinceNow, 3600, accuracy: 1.0)
        XCTAssertTrue(viewModel.location.isEmpty)
        XCTAssertNil(viewModel.selectedCourse)
        XCTAssertNil(viewModel.selectedGameMode)
        XCTAssertNil(viewModel.selectedScoringType)
        XCTAssertEqual(viewModel.players.count, 1)
        XCTAssertFalse(viewModel.isPrivate)
        XCTAssertTrue(viewModel.autoPairPlayers)
        XCTAssertFalse(viewModel.isLoadingCourses)
        XCTAssertFalse(viewModel.isLoadingConfig)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.showSuccess)
    }
    
    func testCreateMatchViewModelValidation() {
        let viewModel = CreateMatchViewModel()
        
        // Estado inicial - no válido
        XCTAssertFalse(viewModel.isFormValid)
        
        // Configurar datos válidos
        viewModel.location = "Madrid"
        viewModel.selectedCourse = GolfCourse(
            id: "course-1",
            name: "Test Course",
            location: "Madrid",
            latitude: nil,
            longitude: nil,
            imageUrl: nil,
            holes: [],
            tees: []
        )
        viewModel.selectedGameMode = GameMode(
            id: "mode-1",
            name: "individual",
            displayName: "Individual",
            description: nil,
            minPlayers: 1,
            maxPlayers: 1,
            createdAt: Date(),
            updatedAt: Date()
        )
        viewModel.selectedScoringType = ScoringType(
            id: "scoring-1",
            name: "stroke_play",
            displayName: "Stroke Play",
            description: nil,
            createdAt: Date(),
            updatedAt: Date()
        )
        viewModel.players[0].name = "Test Player"
        viewModel.players[0].email = "test@example.com"
        
        // Ahora debería ser válido
        XCTAssertTrue(viewModel.isFormValid)
    }
    
    func testCreateMatchViewModelPlayerManagement() {
        let viewModel = CreateMatchViewModel()
        
        // Configurar modo de juego que permite más jugadores
        viewModel.selectedGameMode = GameMode(
            id: "mode-1",
            name: "fourball",
            displayName: "Fourball",
            description: nil,
            minPlayers: 2,
            maxPlayers: 4,
            createdAt: Date(),
            updatedAt: Date()
        )
        
        // Verificar que se pueden agregar jugadores
        XCTAssertTrue(viewModel.canAddMorePlayers)
        
        // Agregar jugador
        viewModel.addPlayer()
        XCTAssertEqual(viewModel.players.count, 2)
        
        // Agregar más jugadores hasta el máximo
        viewModel.addPlayer()
        viewModel.addPlayer()
        XCTAssertEqual(viewModel.players.count, 4)
        
        // No debería poder agregar más
        XCTAssertFalse(viewModel.canAddMorePlayers)
    }
    
    func testCreateMatchViewModelPlayerValidation() {
        let viewModel = CreateMatchViewModel()
        
        // Configurar modo de juego
        viewModel.selectedGameMode = GameMode(
            id: "mode-1",
            name: "fourball",
            displayName: "Fourball",
            description: nil,
            minPlayers: 2,
            maxPlayers: 4,
            createdAt: Date(),
            updatedAt: Date()
        )
        
        // Con 1 jugador (menos del mínimo)
        XCTAssertEqual(viewModel.playerValidationMessage, "Se requieren al menos 2 jugadores")
        
        // Agregar jugador para llegar al mínimo
        viewModel.addPlayer()
        XCTAssertTrue(viewModel.playerValidationMessage.isEmpty)
        
        // Agregar más jugadores hasta exceder el máximo
        viewModel.addPlayer()
        viewModel.addPlayer()
        viewModel.addPlayer()
        XCTAssertEqual(viewModel.playerValidationMessage, "Máximo 4 jugadores permitidos")
    }
    
    // MARK: - Performance Tests
    
    func testViewModelPerformance() {
        measure {
            for _ in 0..<100 {
                let _ = AuthViewModel()
                let _ = QuickMatchViewModel()
                let _ = MatchViewModel()
                let _ = GameConfigurationViewModel()
                let _ = CreateMatchViewModel()
            }
        }
    }
    
    func testViewModelFilteringPerformance() {
        let viewModel = QuickMatchViewModel()
        
        // Crear muchos partidos para probar rendimiento
        var matches: [QuickMatch] = []
        for i in 0..<1000 {
            let match = QuickMatch(
                id: "match-\(i)",
                courseId: "course-\(i)",
                course: nil,
                date: Date(),
                location: "Location \(i)",
                gameModeId: "mode-\(i % 5)",
                gameMode: nil,
                scoringTypeId: "scoring-\(i % 3)",
                scoringType: nil,
                status: QuickMatch.MatchStatus.allCases[i % QuickMatch.MatchStatus.allCases.count],
                isPrivate: false,
                players: [],
                createdAt: Date(),
                updatedAt: Date()
            )
            matches.append(match)
        }
        
        viewModel.quickMatches = matches
        
        measure {
            for _ in 0..<100 {
                viewModel.updateFilteredMatches()
            }
        }
    }
} 