//
//  ModelTests.swift
//  HooligansGolfTests
//
//  Created by Pablo Ramos on 5/5/25.
//

import XCTest
@testable import HooligansGolf

final class ModelTests: XCTestCase {
    
    // MARK: - AppUser Tests
    
    func testAppUserInitialization() {
        let user = AppUser(
            id: "test-id",
            email: "test@example.com",
            name: "Test User",
            handicap: 15.5,
            location: "Madrid",
            profileImageUrl: "https://example.com/image.jpg",
            gender: "male",
            tournamentsPlayed: 5,
            quickMatchesPlayed: 10,
            achievements: ["first_win"],
            phone: "+34600000000"
        )
        
        XCTAssertEqual(user.id, "test-id")
        XCTAssertEqual(user.email, "test@example.com")
        XCTAssertEqual(user.name, "Test User")
        XCTAssertEqual(user.handicap, 15.5)
        XCTAssertEqual(user.location, "Madrid")
        XCTAssertEqual(user.gender, "male")
        XCTAssertEqual(user.tournamentsPlayed, 5)
        XCTAssertEqual(user.quickMatchesPlayed, 10)
        XCTAssertEqual(user.achievements, ["first_win"])
        XCTAssertEqual(user.phone, "+34600000000")
    }
    
    func testAppUserCoding() throws {
        let originalUser = AppUser(
            id: "test-id",
            email: "test@example.com",
            name: "Test User",
            handicap: 15.5,
            location: "Madrid",
            profileImageUrl: "https://example.com/image.jpg",
            gender: "male",
            tournamentsPlayed: 5,
            quickMatchesPlayed: 10,
            achievements: ["first_win"],
            phone: "+34600000000"
        )
        
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        
        let data = try encoder.encode(originalUser)
        let decodedUser = try decoder.decode(AppUser.self, from: data)
        
        XCTAssertEqual(originalUser.id, decodedUser.id)
        XCTAssertEqual(originalUser.email, decodedUser.email)
        XCTAssertEqual(originalUser.name, decodedUser.name)
        XCTAssertEqual(originalUser.handicap, decodedUser.handicap)
    }
    
    // MARK: - GameMode Tests
    
    func testGameModeInitialization() {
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
        
        XCTAssertEqual(gameMode.id, "test-mode")
        XCTAssertEqual(gameMode.name, "individual")
        XCTAssertEqual(gameMode.displayName, "Individual")
        XCTAssertEqual(gameMode.description, "Juego individual")
        XCTAssertEqual(gameMode.minPlayers, 1)
        XCTAssertEqual(gameMode.maxPlayers, 1)
    }
    
    func testGameModeCoding() throws {
        let originalMode = GameMode(
            id: "test-mode",
            name: "individual",
            displayName: "Individual",
            description: "Juego individual",
            minPlayers: 1,
            maxPlayers: 1,
            createdAt: Date(),
            updatedAt: Date()
        )
        
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        
        let data = try encoder.encode(originalMode)
        let decodedMode = try decoder.decode(GameMode.self, from: data)
        
        XCTAssertEqual(originalMode.id, decodedMode.id)
        XCTAssertEqual(originalMode.name, decodedMode.name)
        XCTAssertEqual(originalMode.displayName, decodedMode.displayName)
    }
    
    // MARK: - ScoringType Tests
    
    func testScoringTypeInitialization() {
        let scoringType = ScoringType(
            id: "test-scoring",
            name: "stroke_play",
            displayName: "Stroke Play",
            description: "Juego por golpes",
            createdAt: Date(),
            updatedAt: Date()
        )
        
        XCTAssertEqual(scoringType.id, "test-scoring")
        XCTAssertEqual(scoringType.name, "stroke_play")
        XCTAssertEqual(scoringType.displayName, "Stroke Play")
        XCTAssertEqual(scoringType.description, "Juego por golpes")
    }
    
    // MARK: - IndividualMatch Tests
    
    func testIndividualMatchInitialization() {
        let player = IndividualMatch.Player(
            id: "player-1",
            matchId: "match-1",
            userId: "user-1",
            name: "Player One",
            email: "player1@example.com",
            handicap: 12.0,
            scores: ["1": 4, "2": 5],
            stablefordPoints: ["1": 2, "2": 1],
            netScores: ["1": 4, "2": 5]
        )
        
        let match = IndividualMatch(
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
            players: [player],
            createdAt: Date(),
            updatedAt: Date()
        )
        
        XCTAssertEqual(match.id, "match-1")
        XCTAssertEqual(match.courseId, "course-1")
        XCTAssertEqual(match.location, "Madrid")
        XCTAssertEqual(match.status, .scheduled)
        XCTAssertFalse(match.isPrivate)
        XCTAssertEqual(match.players?.count, 1)
        XCTAssertEqual(match.players?.first?.name, "Player One")
    }
    
    func testIndividualMatchPlayerCoding() throws {
        let originalPlayer = IndividualMatch.Player(
            id: "player-1",
            matchId: "match-1",
            userId: "user-1",
            name: "Player One",
            email: "player1@example.com",
            handicap: 12.0,
            scores: ["1": 4, "2": 5],
            stablefordPoints: ["1": 2, "2": 1],
            netScores: ["1": 4, "2": 5]
        )
        
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        
        let data = try encoder.encode(originalPlayer)
        let decodedPlayer = try decoder.decode(IndividualMatch.Player.self, from: data)
        
        XCTAssertEqual(originalPlayer.id, decodedPlayer.id)
        XCTAssertEqual(originalPlayer.name, decodedPlayer.name)
        XCTAssertEqual(originalPlayer.scores, decodedPlayer.scores)
        XCTAssertEqual(originalPlayer.stablefordPoints, decodedPlayer.stablefordPoints)
    }
    
    // MARK: - FourballMatch Tests
    
    func testFourballMatchInitialization() {
        let player = FourballMatch.Player(
            id: "player-1",
            matchId: "match-1",
            userId: "user-1",
            name: "Player One",
            email: "player1@example.com",
            handicap: 12.0,
            scores: ["1": 4, "2": 5],
            stablefordPoints: ["1": 2, "2": 1],
            netScores: ["1": 4, "2": 5]
        )
        
        let match = FourballMatch(
            id: "match-1",
            courseId: "course-1",
            course: nil,
            date: Date(),
            location: "Madrid",
            gameModeId: "fourball",
            gameMode: nil,
            scoringTypeId: "stroke_play",
            scoringType: nil,
            status: .scheduled,
            isPrivate: false,
            players: [player],
            createdAt: Date(),
            updatedAt: Date()
        )
        
        XCTAssertEqual(match.id, "match-1")
        XCTAssertEqual(match.players?.count, 1)
        XCTAssertEqual(match.status, .scheduled)
    }
    
    // MARK: - FoursomeMatch Tests
    
    func testFoursomeMatchInitialization() {
        let player = FoursomeMatch.Player(
            id: "player-1",
            matchId: "match-1",
            userId: "user-1",
            name: "Player One",
            email: "player1@example.com",
            handicap: 12.0
        )
        
        let pair = FoursomeMatch.Pair(
            id: "pair-1",
            matchId: "match-1",
            pairName: "Pareja 1",
            player1Id: "player-1",
            player2Id: "player-2",
            scores: ["1": 4, "2": 5],
            stablefordPoints: ["1": 2, "2": 1],
            netScores: ["1": 4, "2": 5]
        )
        
        let match = FoursomeMatch(
            id: "match-1",
            courseId: "course-1",
            course: nil,
            date: Date(),
            location: "Madrid",
            gameModeId: "foursome",
            gameMode: nil,
            scoringTypeId: "stroke_play",
            scoringType: nil,
            status: .scheduled,
            isPrivate: false,
            players: [player],
            pairs: [pair],
            createdAt: Date(),
            updatedAt: Date()
        )
        
        XCTAssertEqual(match.id, "match-1")
        XCTAssertEqual(match.players?.count, 1)
        XCTAssertEqual(match.pairs?.count, 1)
        XCTAssertEqual(match.pairs?.first?.pairName, "Pareja 1")
    }
    
    // MARK: - GolfCourse Tests
    
    func testGolfCourseInitialization() {
        let hole = GolfCourse.Hole(
            id: "hole-1",
            courseId: "course-1",
            holeNumber: 1,
            par: 4,
            handicap: 5,
            createdAt: Date(),
            updatedAt: Date()
        )
        
        let tee = GolfCourse.Tee(
            id: "tee-1",
            courseId: "course-1",
            name: "Blancas",
            color: "white",
            createdAt: Date(),
            updatedAt: Date()
        )
        
        let course = GolfCourse(
            id: "course-1",
            name: "Club de Golf La Moraleja",
            location: "Madrid",
            latitude: 40.4168,
            longitude: -3.7038,
            imageUrl: "https://example.com/course.jpg",
            holes: [hole],
            tees: [tee]
        )
        
        XCTAssertEqual(course.id, "course-1")
        XCTAssertEqual(course.name, "Club de Golf La Moraleja")
        XCTAssertEqual(course.location, "Madrid")
        XCTAssertEqual(course.holes.count, 1)
        XCTAssertEqual(course.tees.count, 1)
        XCTAssertEqual(course.holes.first?.par, 4)
        XCTAssertEqual(course.tees.first?.name, "Blancas")
    }
    
    // MARK: - Tournament Tests
    
    func testTournamentInitialization() {
        let participant = Tournament.Participant(
            id: "participant-1",
            tournamentId: "tournament-1",
            userId: "user-1",
            name: "Player One",
            handicap: 12.0,
            gender: "male",
            scores: nil,
            totalScore: 72,
            position: 1
        )
        
        let tournament = Tournament(
            id: "tournament-1",
            name: "Torneo Primavera",
            courseId: "course-1",
            course: nil,
            date: Date(),
            format: Tournament.GameFormat.medalPlay.rawValue,
            status: .upcoming,
            creatorId: "user-1",
            participants: [participant]
        )
        
        XCTAssertEqual(tournament.id, "tournament-1")
        XCTAssertEqual(tournament.name, "Torneo Primavera")
        XCTAssertEqual(tournament.format, Tournament.GameFormat.medalPlay.rawValue)
        XCTAssertEqual(tournament.status, .upcoming)
        XCTAssertEqual(tournament.participants?.count, 1)
    }
    
    // MARK: - Performance Tests
    
    func testModelPerformance() {
        measure {
            for _ in 0..<1000 {
                let _ = AppUser(
                    id: "test-id",
                    email: "test@example.com",
                    name: "Test User",
                    handicap: 15.5,
                    location: "Madrid",
                    profileImageUrl: "https://example.com/image.jpg",
                    gender: "male",
                    tournamentsPlayed: 5,
                    quickMatchesPlayed: 10,
                    achievements: ["first_win"],
                    phone: "+34600000000"
                )
            }
        }
    }
    
    func testCodingPerformance() throws {
        let user = AppUser(
            id: "test-id",
            email: "test@example.com",
            name: "Test User",
            handicap: 15.5,
            location: "Madrid",
            profileImageUrl: "https://example.com/image.jpg",
            gender: "male",
            tournamentsPlayed: 5,
            quickMatchesPlayed: 10,
            achievements: ["first_win"],
            phone: "+34600000000"
        )
        
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        
        measure {
            for _ in 0..<100 {
                do {
                    let data = try encoder.encode(user)
                    let _ = try decoder.decode(AppUser.self, from: data)
                } catch {
                    XCTFail("Coding failed: \(error)")
                }
            }
        }
    }
} 