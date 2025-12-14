//
//  LiveScoringService.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import Foundation
import Combine

@MainActor
class LiveScoringService: ObservableObject {
    static let shared = LiveScoringService()
    
    @Published var activeMatches: [String: LiveMatch] = [:]
    @Published var currentMatch: LiveMatch?
    @Published var isConnected = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    private let supabaseService = SupabaseService.shared
    private var updateTimer: Timer?
    
    private init() {
        setupRealtimeUpdates()
    }
    
    // MARK: - Public Methods
    
    func joinMatch(_ matchId: String, matchType: MatchViewModel.MatchType) async {
        do {
            let match = try await loadMatch(matchId: matchId, type: matchType)
            activeMatches[matchId] = match
            currentMatch = match
            startUpdateTimer()
        } catch {
            errorMessage = "Error al unirse al partido: \(error.localizedDescription)"
        }
    }
    
    func leaveMatch(_ matchId: String) {
        activeMatches.removeValue(forKey: matchId)
        if currentMatch?.id == matchId {
            currentMatch = nil
        }
        stopUpdateTimer()
    }
    
    func updateScore(matchId: String, playerId: String, holeNumber: Int, score: Int) async {
        guard let match = activeMatches[matchId] else { return }
        
        do {
            switch match.type {
            case .individual:
                try await updateIndividualScore(matchId: matchId, playerId: playerId, holeNumber: holeNumber, score: score)
            case .fourball:
                try await updateFourballScore(matchId: matchId, playerId: playerId, holeNumber: holeNumber, score: score)
            case .foursome:
                try await updateFoursomeScore(matchId: matchId, playerId: playerId, holeNumber: holeNumber, score: score)
            case .greensome:
                try await updateGreensomeScore(matchId: matchId, playerId: playerId, holeNumber: holeNumber, score: score)
            case .scramble:
                try await updateScrambleScore(matchId: matchId, playerId: playerId, holeNumber: holeNumber, score: score)
            }
            
            // Actualizar el match local
            await refreshMatch(matchId: matchId, type: match.type)
        } catch {
            errorMessage = "Error al actualizar puntuación: \(error.localizedDescription)"
        }
    }
    
    func updateStablefordPoints(matchId: String, playerId: String, holeNumber: Int, points: Int) async {
        guard let match = activeMatches[matchId] else { return }
        
        do {
            switch match.type {
            case .individual:
                try await updateIndividualStableford(matchId: matchId, playerId: playerId, holeNumber: holeNumber, points: points)
            case .fourball:
                try await updateFourballStableford(matchId: matchId, playerId: playerId, holeNumber: holeNumber, points: points)
            default:
                break
            }
            
            await refreshMatch(matchId: matchId, type: match.type)
        } catch {
            errorMessage = "Error al actualizar puntos Stableford: \(error.localizedDescription)"
        }
    }
    
    func finishHole(matchId: String, holeNumber: Int) async {
        guard let match = activeMatches[matchId] else { return }
        
        // Marcar el hoyo como completado
        match.completedHoles.insert(holeNumber)
        
        // Si todos los hoyos están completados, finalizar el partido
        if match.completedHoles.count >= 18 {
            await finishMatch(matchId: matchId, type: match.type)
        }
    }
    
    // MARK: - Private Methods
    
    private func setupRealtimeUpdates() {
        // Configurar actualizaciones en tiempo real con Supabase
        // Esto se implementaría con Supabase Realtime
    }
    
    private func startUpdateTimer() {
        updateTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            Task {
                await self?.refreshAllMatches()
            }
        }
    }
    
    private func stopUpdateTimer() {
        updateTimer?.invalidate()
        updateTimer = nil
    }
    
    private func loadMatch(matchId: String, type: MatchViewModel.MatchType) async throws -> LiveMatch {
        switch type {
        case .individual:
            let matches = try await supabaseService.fetchIndividualMatches()
            guard let match = matches.first(where: { $0.id == matchId }) else {
                throw SupabaseError.dataError
            }
            return LiveMatch(from: match)
            
        case .fourball:
            let matches = try await supabaseService.fetchFourballMatches()
            guard let match = matches.first(where: { $0.id == matchId }) else {
                throw SupabaseError.dataError
            }
            return LiveMatch(from: match)
            
        case .foursome:
            let matches = try await supabaseService.fetchFoursomeMatches()
            guard let match = matches.first(where: { $0.id == matchId }) else {
                throw SupabaseError.dataError
            }
            return LiveMatch(from: match)
            
        case .greensome:
            let matches = try await supabaseService.fetchGreensomeMatches()
            guard let match = matches.first(where: { $0.id == matchId }) else {
                throw SupabaseError.dataError
            }
            return LiveMatch(from: match)
            
        case .scramble:
            let matches = try await supabaseService.fetchScrambleMatches()
            guard let match = matches.first(where: { $0.id == matchId }) else {
                throw SupabaseError.dataError
            }
            return LiveMatch(from: match)
        }
    }
    
    private func refreshMatch(matchId: String, type: MatchViewModel.MatchType) async {
        do {
            let updatedMatch = try await loadMatch(matchId: matchId, type: type)
            activeMatches[matchId] = updatedMatch
            if currentMatch?.id == matchId {
                currentMatch = updatedMatch
            }
        } catch {
            errorMessage = "Error al actualizar partido: \(error.localizedDescription)"
        }
    }
    
    private func refreshAllMatches() async {
        for (matchId, match) in activeMatches {
            await refreshMatch(matchId: matchId, type: match.type)
        }
    }
    
    private func updateIndividualScore(matchId: String, playerId: String, holeNumber: Int, score: Int) async throws {
        // Actualizar puntuación en individual_matches
        // Esto requeriría una función específica en SupabaseService
    }
    
    private func updateFourballScore(matchId: String, playerId: String, holeNumber: Int, score: Int) async throws {
        // Actualizar puntuación en fourball_matches
    }
    
    private func updateFoursomeScore(matchId: String, playerId: String, holeNumber: Int, score: Int) async throws {
        // Actualizar puntuación en foursome_matches
    }
    
    private func updateGreensomeScore(matchId: String, playerId: String, holeNumber: Int, score: Int) async throws {
        // Actualizar puntuación en greensome_matches
    }
    
    private func updateScrambleScore(matchId: String, playerId: String, holeNumber: Int, score: Int) async throws {
        // Actualizar puntuación en scramble_matches
    }
    
    private func updateIndividualStableford(matchId: String, playerId: String, holeNumber: Int, points: Int) async throws {
        // Actualizar puntos Stableford en individual_matches
    }
    
    private func updateFourballStableford(matchId: String, playerId: String, holeNumber: Int, points: Int) async throws {
        // Actualizar puntos Stableford en fourball_matches
    }
    
    private func finishMatch(matchId: String, type: MatchViewModel.MatchType) async {
        do {
            switch type {
            case .individual:
                try await supabaseService.updateIndividualMatchStatus(matchId, status: .completed)
            case .fourball:
                try await supabaseService.updateFourballMatchStatus(matchId, status: .completed)
            case .foursome:
                try await supabaseService.updateFoursomeMatchStatus(matchId, status: .completed)
            case .greensome:
                try await supabaseService.updateGreensomeMatchStatus(matchId, status: .completed)
            case .scramble:
                try await supabaseService.updateScrambleMatchStatus(matchId, status: .completed)
            }
            
            // Remover del match activo
            leaveMatch(matchId)
        } catch {
            errorMessage = "Error al finalizar partido: \(error.localizedDescription)"
        }
    }
}

// MARK: - Live Match Model

class LiveMatch: ObservableObject {
    let id: String
    let type: MatchViewModel.MatchType
    let course: GolfCourse?
    let date: Date
    let location: String?
    
    @Published var players: [LivePlayer] = []
    @Published var pairs: [LivePair] = []
    @Published var currentHole: Int = 1
    @Published var completedHoles: Set<Int> = []
    @Published var status: String = "in_progress"
    @Published var lastUpdate: Date = Date()
    
    init(id: String, type: MatchViewModel.MatchType, course: GolfCourse?, date: Date, location: String?) {
        self.id = id
        self.type = type
        self.course = course
        self.date = date
        self.location = location
    }
    
    convenience init(from individualMatch: IndividualMatch) {
        self.init(
            id: individualMatch.id,
            type: .individual,
            course: individualMatch.course,
            date: individualMatch.date,
            location: individualMatch.location
        )
        
        // IndividualMatch no tiene players, se inicializa vacío
        self.players = []
        self.status = individualMatch.status.rawValue
    }
    
    convenience init(from fourballMatch: FourballMatch) {
        self.init(
            id: fourballMatch.id,
            type: .fourball,
            course: fourballMatch.course,
            date: fourballMatch.date,
            location: fourballMatch.location
        )
        
        // FourballMatch no tiene players, se inicializa vacío
        self.players = []
        self.status = fourballMatch.status.rawValue
    }
    
    convenience init(from foursomeMatch: FoursomeMatch) {
        self.init(
            id: foursomeMatch.id,
            type: .foursome,
            course: foursomeMatch.course,
            date: foursomeMatch.date,
            location: foursomeMatch.location
        )
        
        // FoursomeMatch no tiene players ni pairs, se inicializa vacío
        self.players = []
        self.pairs = []
        self.status = foursomeMatch.status.rawValue
    }
    
    convenience init(from greensomeMatch: GreensomeMatch) {
        self.init(
            id: greensomeMatch.id,
            type: .greensome,
            course: greensomeMatch.course,
            date: greensomeMatch.date,
            location: greensomeMatch.location
        )
        
        // GreensomeMatch no tiene players ni pairs, se inicializa vacío
        self.players = []
        self.pairs = []
        self.status = greensomeMatch.status.rawValue
    }
    
    convenience init(from scrambleMatch: ScrambleMatch) {
        self.init(
            id: scrambleMatch.id,
            type: .scramble,
            course: scrambleMatch.course,
            date: scrambleMatch.date,
            location: scrambleMatch.location
        )
        
        // ScrambleMatch no tiene players ni pairs, se inicializa vacío
        self.players = []
        self.pairs = []
        self.status = scrambleMatch.status.rawValue
    }
}

// MARK: - Live Player Model

class LivePlayer: ObservableObject, Identifiable {
    let id: String
    let name: String
    let email: String
    let handicap: Double
    
    @Published var scores: [Int: Int] = [:]
    @Published var stablefordPoints: [Int: Int] = [:]
    @Published var netScores: [Int: Int] = [:]
    @Published var totalScore: Int = 0
    @Published var totalStableford: Int = 0
    
    init(id: String, name: String, email: String, handicap: Double) {
        self.id = id
        self.name = name
        self.email = email
        self.handicap = handicap
    }
    
    convenience init(from individualPlayer: IndividualMatch.Player) {
        self.init(
            id: individualPlayer.id,
            name: individualPlayer.name,
            email: "", // IndividualMatch.Player no tiene email
            handicap: individualPlayer.handicap
        )
        
        // Convertir [String: Int] a [Int: Int]
        if let scores = individualPlayer.scores {
            self.scores = Dictionary(uniqueKeysWithValues: scores.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        if let stablefordPoints = individualPlayer.stablefordPoints {
            self.stablefordPoints = Dictionary(uniqueKeysWithValues: stablefordPoints.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        if let netScores = individualPlayer.netScores {
            self.netScores = Dictionary(uniqueKeysWithValues: netScores.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        self.updateTotals()
    }
    
    convenience init(from fourballPlayer: FourballMatch.Player) {
        self.init(
            id: fourballPlayer.id,
            name: fourballPlayer.name,
            email: "", // FourballMatch.Player no tiene email
            handicap: fourballPlayer.handicap
        )
        
        // Convertir [String: Int] a [Int: Int]
        if let scores = fourballPlayer.scores {
            self.scores = Dictionary(uniqueKeysWithValues: scores.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        if let stablefordPoints = fourballPlayer.stablefordPoints {
            self.stablefordPoints = Dictionary(uniqueKeysWithValues: stablefordPoints.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        if let netScores = fourballPlayer.netScores {
            self.netScores = Dictionary(uniqueKeysWithValues: netScores.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        self.updateTotals()
    }
    
    convenience init(from foursomePlayer: FoursomeMatch.Player) {
        self.init(
            id: foursomePlayer.id,
            name: foursomePlayer.name,
            email: "", // FoursomeMatch.Player no tiene email
            handicap: foursomePlayer.handicap
        )
    }
    
    convenience init(from greensomePlayer: GreensomeMatch.Player) {
        self.init(
            id: greensomePlayer.id,
            name: greensomePlayer.name,
            email: "", // GreensomeMatch.Player no tiene email
            handicap: greensomePlayer.handicap
        )
    }
    
    convenience init(from scramblePlayer: ScrambleMatch.Player) {
        self.init(
            id: scramblePlayer.id,
            name: scramblePlayer.name,
            email: "", // ScrambleMatch.Player no tiene email
            handicap: scramblePlayer.handicap
        )
    }
    
    func updateScore(holeNumber: Int, score: Int) {
        scores[holeNumber] = score
        updateTotals()
    }
    
    func updateStablefordPoints(holeNumber: Int, points: Int) {
        stablefordPoints[holeNumber] = points
        updateTotals()
    }
    
    private func updateTotals() {
        totalScore = scores.values.reduce(0, +)
        totalStableford = stablefordPoints.values.reduce(0, +)
    }
}

// MARK: - Live Pair Model

class LivePair: ObservableObject, Identifiable {
    let id: String
    let pairName: String
    let player1Id: String
    let player2Id: String
    
    @Published var scores: [Int: Int] = [:]
    @Published var stablefordPoints: [Int: Int] = [:]
    @Published var netScores: [Int: Int] = [:]
    @Published var totalScore: Int = 0
    @Published var totalStableford: Int = 0
    
    init(id: String, pairName: String, player1Id: String, player2Id: String) {
        self.id = id
        self.pairName = pairName
        self.player1Id = player1Id
        self.player2Id = player2Id
    }
    
    convenience init(from foursomePair: FoursomeMatch.Pair) {
        self.init(
            id: foursomePair.id,
            pairName: foursomePair.pairName,
            player1Id: foursomePair.player1Name, // Usar player1Name como ID
            player2Id: foursomePair.player2Name  // Usar player2Name como ID
        )
        
        // Convertir [String: Int] a [Int: Int]
        if let scores = foursomePair.scores {
            self.scores = Dictionary(uniqueKeysWithValues: scores.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        if let stablefordPoints = foursomePair.stablefordPoints {
            self.stablefordPoints = Dictionary(uniqueKeysWithValues: stablefordPoints.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        if let netScores = foursomePair.netScores {
            self.netScores = Dictionary(uniqueKeysWithValues: netScores.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        self.updateTotals()
    }
    
    convenience init(from greensomePair: GreensomeMatch.Pair) {
        self.init(
            id: greensomePair.id,
            pairName: greensomePair.pairName,
            player1Id: greensomePair.player1Name, // Usar player1Name como ID
            player2Id: greensomePair.player2Name  // Usar player2Name como ID
        )
        
        // Convertir [String: Int] a [Int: Int]
        if let scores = greensomePair.scores {
            self.scores = Dictionary(uniqueKeysWithValues: scores.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        if let stablefordPoints = greensomePair.stablefordPoints {
            self.stablefordPoints = Dictionary(uniqueKeysWithValues: stablefordPoints.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        if let netScores = greensomePair.netScores {
            self.netScores = Dictionary(uniqueKeysWithValues: netScores.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        self.updateTotals()
    }
    
    convenience init(from scramblePair: ScrambleMatch.Pair) {
        self.init(
            id: scramblePair.id,
            pairName: scramblePair.pairName,
            player1Id: scramblePair.player1Name, // Usar player1Name como ID
            player2Id: scramblePair.player2Name  // Usar player2Name como ID
        )
        
        // Convertir [String: Int] a [Int: Int]
        if let scores = scramblePair.scores {
            self.scores = Dictionary(uniqueKeysWithValues: scores.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        if let stablefordPoints = scramblePair.stablefordPoints {
            self.stablefordPoints = Dictionary(uniqueKeysWithValues: stablefordPoints.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        if let netScores = scramblePair.netScores {
            self.netScores = Dictionary(uniqueKeysWithValues: netScores.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
        }
        
        self.updateTotals()
    }
    
    func updateScore(holeNumber: Int, score: Int) {
        scores[holeNumber] = score
        updateTotals()
    }
    
    func updateStablefordPoints(holeNumber: Int, points: Int) {
        stablefordPoints[holeNumber] = points
        updateTotals()
    }
    
    private func updateTotals() {
        totalScore = scores.values.reduce(0, +)
        totalStableford = stablefordPoints.values.reduce(0, +)
    }
} 