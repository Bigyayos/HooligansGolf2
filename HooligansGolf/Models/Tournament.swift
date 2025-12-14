//
//  Tournament.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import Foundation

struct Tournament: Identifiable, Codable {
    var id: String
    var name: String
    var courseId: String?
    var course: GolfCourse?
    var date: Date
    var format: String
    var status: TournamentStatus
    var creatorId: String?
    var createdAt: Date?
    var updatedAt: Date?
    var participants: [Participant]? = []
    var groups: [Group]? = []
    
    // Inicializador personalizado
    init(id: String, name: String, courseId: String? = nil, course: GolfCourse? = nil, date: Date, format: String, status: TournamentStatus, creatorId: String? = nil, createdAt: Date? = nil, updatedAt: Date? = nil, participants: [Participant]? = [], groups: [Group]? = []) {
        self.id = id
        self.name = name
        self.courseId = courseId
        self.course = course
        self.date = date
        self.format = format
        self.status = status
        self.creatorId = creatorId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.participants = participants
        self.groups = groups
    }
    
    enum CodingKeys: String, CodingKey {
        case id, name
        case courseId = "course_id"
        case course = "course"
        case date, format, status
        case creatorId = "creator_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case participants = "tournament_participants"
        case groups = "tournament_groups"
    }
    
    enum TournamentStatus: String, Codable {
        case upcoming
        case inProgress = "in_progress"
        case completed
        case cancelled
    }
    
    enum GameFormat: String, Codable {
        case medalPlay = "medal_play"
        case stableford = "stableford"
        case matchPlay = "match_play"
    }
    
    struct Participant: Identifiable, Codable, Hashable {
        var id: String
        var tournamentId: String?
        var userId: String?
        var name: String
        var handicap: Double
        var gender: String
        var teeColor: String?
        var scores: [String: Int]?
        var totalScore: Int?
        var position: Int?
        var createdAt: Date?
        var updatedAt: Date?
        
        enum CodingKeys: String, CodingKey {
            case id
            case tournamentId = "tournament_id"
            case userId = "user_id"
            case name
            case handicap
            case gender
            case teeColor = "tee_color"
            case scores
            case totalScore = "total_score"
            case position
            case createdAt = "created_at"
            case updatedAt = "updated_at"
        }
        
        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            id = try container.decode(String.self, forKey: .id)
            tournamentId = try container.decodeIfPresent(String.self, forKey: .tournamentId)
            userId = try container.decodeIfPresent(String.self, forKey: .userId)
            name = try container.decode(String.self, forKey: .name)
            handicap = try container.decode(Double.self, forKey: .handicap)
            gender = try container.decode(String.self, forKey: .gender)
            teeColor = try container.decodeIfPresent(String.self, forKey: .teeColor)
            totalScore = try container.decodeIfPresent(Int.self, forKey: .totalScore)
            position = try container.decodeIfPresent(Int.self, forKey: .position)
            createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt)
            updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt)
            
            // Decodificar scores como JSONB
            if let scoresData = try? container.decodeIfPresent(Data.self, forKey: .scores) {
                if let scoresDict = try? JSONSerialization.jsonObject(with: scoresData) as? [String: Int] {
                    scores = scoresDict
                } else {
                    scores = nil
                }
            } else {
                scores = nil
            }
        }
        
        // Inicializador personalizado para crear participantes
        init(id: String, tournamentId: String? = nil, userId: String? = nil, name: String, handicap: Double, gender: String, teeColor: String? = nil, scores: [String: Int]? = nil, totalScore: Int? = nil, position: Int? = nil, createdAt: Date? = nil, updatedAt: Date? = nil) {
            self.id = id
            self.tournamentId = tournamentId
            self.userId = userId
            self.name = name
            self.handicap = handicap
            self.gender = gender
            self.teeColor = teeColor
            self.scores = scores
            self.totalScore = totalScore
            self.position = position
            self.createdAt = createdAt
            self.updatedAt = updatedAt
        }
        
        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(id, forKey: .id)
            try container.encodeIfPresent(tournamentId, forKey: .tournamentId)
            try container.encodeIfPresent(userId, forKey: .userId)
            try container.encode(name, forKey: .name)
            try container.encode(handicap, forKey: .handicap)
            try container.encode(gender, forKey: .gender)
            try container.encodeIfPresent(teeColor, forKey: .teeColor)
            try container.encodeIfPresent(totalScore, forKey: .totalScore)
            try container.encodeIfPresent(position, forKey: .position)
            try container.encodeIfPresent(createdAt, forKey: .createdAt)
            try container.encodeIfPresent(updatedAt, forKey: .updatedAt)
            
            // Codificar scores como JSONB
            if let scores = scores {
                let scoresData = try JSONSerialization.data(withJSONObject: scores)
                try container.encode(scoresData, forKey: .scores)
            }
        }
    }
    
    struct Group: Identifiable, Codable, Hashable {
        var id: String
        var tournamentId: String?
        var groupNumber: Int
        var participants: [String: String]
        var createdAt: Date?
        var updatedAt: Date?
        
        enum CodingKeys: String, CodingKey {
            case id
            case tournamentId = "tournament_id"
            case groupNumber = "group_number"
            case participants
            case createdAt = "created_at"
            case updatedAt = "updated_at"
        }
        
        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            id = try container.decode(String.self, forKey: .id)
            tournamentId = try container.decodeIfPresent(String.self, forKey: .tournamentId)
            groupNumber = try container.decode(Int.self, forKey: .groupNumber)
            createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt)
            updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt)
            
            // Decodificar participants como JSONB
            if let participantsData = try? container.decodeIfPresent(Data.self, forKey: .participants) {
                if let participantsDict = try? JSONSerialization.jsonObject(with: participantsData) as? [String: String] {
                    participants = participantsDict
                } else {
                    participants = [:]
                }
            } else {
                participants = [:]
            }
        }
        
        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(id, forKey: .id)
            try container.encodeIfPresent(tournamentId, forKey: .tournamentId)
            try container.encode(groupNumber, forKey: .groupNumber)
            try container.encodeIfPresent(createdAt, forKey: .createdAt)
            try container.encodeIfPresent(updatedAt, forKey: .updatedAt)
            
            // Codificar participants como JSONB
            let participantsData = try JSONSerialization.data(withJSONObject: participants)
            try container.encode(participantsData, forKey: .participants)
        }
    }
} 