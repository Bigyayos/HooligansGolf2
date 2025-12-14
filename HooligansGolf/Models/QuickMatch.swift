import Foundation

struct QuickMatch: Identifiable, Codable {
    var id: String
    var courseId: String?
    var course: GolfCourse?
    var date: Date
    var format: String
    var status: MatchStatus
    var creatorId: String?
    var createdAt: Date?
    var updatedAt: Date?
    var gameModeId: String?
    var scoringTypeId: String?
    var gameMode: GameMode?
    var scoringType: ScoringType?
    var players: [Player]?
    var location: String?
    var imageUrl: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case courseId = "course_id"
        case course = "course"
        case date
        case format
        case status
        case creatorId = "creator_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case gameModeId = "game_mode_id"
        case scoringTypeId = "scoring_type_id"
        case gameMode = "game_mode"
        case scoringType = "scoring_type"
        case players
        case location
        case imageUrl = "image_url"
    }
    
    // Inicializador personalizado
    init(id: String, courseId: String? = nil, course: GolfCourse? = nil, date: Date, format: String, status: MatchStatus, creatorId: String? = nil, createdAt: Date? = nil, updatedAt: Date? = nil, gameModeId: String? = nil, scoringTypeId: String? = nil, gameMode: GameMode? = nil, scoringType: ScoringType? = nil, players: [Player]? = nil, location: String? = nil, imageUrl: String? = nil) {
        self.id = id
        self.courseId = courseId
        self.course = course
        self.date = date
        self.format = format
        self.status = status
        self.creatorId = creatorId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.gameModeId = gameModeId
        self.scoringTypeId = scoringTypeId
        self.gameMode = gameMode
        self.scoringType = scoringType
        self.players = players
        self.location = location
        self.imageUrl = imageUrl
    }
    
    enum MatchStatus: String, Codable {
        case scheduled
        case pending
        case upcoming
        case inProgress = "in_progress"
        case inProgressAlt = "inProgress"  // Formato alternativo camelCase
        case completed
        case cancelled
    }
    
    struct Player: Identifiable, Codable, Hashable {
        var id: String
        var matchId: String?
        var userId: String?
        var name: String
        var handicap: Double
        var gender: String
        var teeColor: String?
        var scores: [String: Int]?
        var totalScore: Int?
        var createdAt: Date?
        var updatedAt: Date?
        var stablefordPoints: [String: Int]?
        var netScores: [String: Int]?
        var totalStableford: Int?
        var totalNet: Int?
        
        enum CodingKeys: String, CodingKey {
            case id
            case matchId = "match_id"
            case userId = "user_id"
            case name
            case handicap
            case gender
            case teeColor = "tee_color"
            case scores
            case totalScore = "total_score"
            case createdAt = "created_at"
            case updatedAt = "updated_at"
            case stablefordPoints = "stableford_points"
            case netScores = "net_scores"
            case totalStableford = "total_stableford"
            case totalNet = "total_net"
        }
        
        init(id: String, matchId: String? = nil, userId: String? = nil, name: String, handicap: Double, gender: String, teeColor: String? = nil, scores: [String: Int]? = nil, totalScore: Int? = nil, createdAt: Date? = nil, updatedAt: Date? = nil, stablefordPoints: [String: Int]? = nil, netScores: [String: Int]? = nil, totalStableford: Int? = nil, totalNet: Int? = nil) {
            self.id = id
            self.matchId = matchId
            self.userId = userId
            self.name = name
            self.handicap = handicap
            self.gender = gender
            self.teeColor = teeColor
            self.scores = scores
            self.totalScore = totalScore
            self.createdAt = createdAt
            self.updatedAt = updatedAt
            self.stablefordPoints = stablefordPoints
            self.netScores = netScores
            self.totalStableford = totalStableford
            self.totalNet = totalNet
        }
        
        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            id = try container.decode(String.self, forKey: .id)
            matchId = try container.decodeIfPresent(String.self, forKey: .matchId)
            userId = try container.decodeIfPresent(String.self, forKey: .userId)
            name = try container.decode(String.self, forKey: .name)
            handicap = try container.decode(Double.self, forKey: .handicap)
            gender = try container.decode(String.self, forKey: .gender)
            teeColor = try container.decodeIfPresent(String.self, forKey: .teeColor)
            totalScore = try container.decodeIfPresent(Int.self, forKey: .totalScore)
            createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt)
            updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt)
            totalStableford = try container.decodeIfPresent(Int.self, forKey: .totalStableford)
            totalNet = try container.decodeIfPresent(Int.self, forKey: .totalNet)
            
            // Decodificar campos JSONB
            if let scoresData = try? container.decodeIfPresent(Data.self, forKey: .scores) {
                if let scoresDict = try? JSONSerialization.jsonObject(with: scoresData) as? [String: Int] {
                    scores = scoresDict
                } else {
                    scores = nil
                }
            } else {
                scores = nil
            }
            
            if let stablefordData = try? container.decodeIfPresent(Data.self, forKey: .stablefordPoints) {
                if let stablefordDict = try? JSONSerialization.jsonObject(with: stablefordData) as? [String: Int] {
                    stablefordPoints = stablefordDict
                } else {
                    stablefordPoints = nil
                }
            } else {
                stablefordPoints = nil
            }
            
            if let netScoresData = try? container.decodeIfPresent(Data.self, forKey: .netScores) {
                if let netScoresDict = try? JSONSerialization.jsonObject(with: netScoresData) as? [String: Int] {
                    netScores = netScoresDict
                } else {
                    netScores = nil
                }
            } else {
                netScores = nil
            }
        }
        
        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(id, forKey: .id)
            try container.encodeIfPresent(matchId, forKey: .matchId)
            try container.encodeIfPresent(userId, forKey: .userId)
            try container.encode(name, forKey: .name)
            try container.encode(handicap, forKey: .handicap)
            try container.encode(gender, forKey: .gender)
            try container.encodeIfPresent(teeColor, forKey: .teeColor)
            try container.encodeIfPresent(totalScore, forKey: .totalScore)
            try container.encodeIfPresent(createdAt, forKey: .createdAt)
            try container.encodeIfPresent(updatedAt, forKey: .updatedAt)
            try container.encodeIfPresent(totalStableford, forKey: .totalStableford)
            try container.encodeIfPresent(totalNet, forKey: .totalNet)
            
            // Codificar campos JSONB
            if let scores = scores {
                let scoresData = try JSONSerialization.data(withJSONObject: scores)
                try container.encode(scoresData, forKey: .scores)
            }
            
            if let stablefordPoints = stablefordPoints {
                let stablefordData = try JSONSerialization.data(withJSONObject: stablefordPoints)
                try container.encode(stablefordData, forKey: .stablefordPoints)
            }
            
            if let netScores = netScores {
                let netScoresData = try JSONSerialization.data(withJSONObject: netScores)
                try container.encode(netScoresData, forKey: .netScores)
            }
        }
    }
} 