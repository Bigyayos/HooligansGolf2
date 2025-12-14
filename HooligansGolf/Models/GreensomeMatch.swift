import Foundation

struct GreensomeMatch: Identifiable, Codable {
    var id: String
    var courseId: String?
    var course: GolfCourse?
    var date: Date
    var status: MatchStatus
    var creatorId: String?
    var createdAt: Date?
    var updatedAt: Date?
    var scoringTypeId: String?
    var format: String?
    var gameModeId: String?
    var location: String?
    var imageUrl: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case courseId = "course_id"
        case course = "course"
        case date
        case status
        case creatorId = "creator_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case scoringTypeId = "scoring_type_id"
        case format
        case gameModeId = "game_mode_id"
        case location
        case imageUrl = "image_url"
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
    
    struct Pair: Identifiable, Codable, Hashable {
        var id: String
        var matchId: String?
        var pairName: String
        var player1Name: String
        var player1Handicap: Double
        var player1Gender: String
        var player1TeeColor: String?
        var player2Name: String
        var player2Handicap: Double
        var player2Gender: String
        var player2TeeColor: String?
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
            case pairName = "pair_name"
            case player1Name = "player1_name"
            case player1Handicap = "player1_handicap"
            case player1Gender = "player1_gender"
            case player1TeeColor = "player1_tee_color"
            case player2Name = "player2_name"
            case player2Handicap = "player2_handicap"
            case player2Gender = "player2_gender"
            case player2TeeColor = "player2_tee_color"
            case scores
            case totalScore = "total_score"
            case createdAt = "created_at"
            case updatedAt = "updated_at"
            case stablefordPoints = "stableford_points"
            case netScores = "net_scores"
            case totalStableford = "total_stableford"
            case totalNet = "total_net"
        }
        
        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            id = try container.decode(String.self, forKey: .id)
            matchId = try container.decodeIfPresent(String.self, forKey: .matchId)
            pairName = try container.decode(String.self, forKey: .pairName)
            player1Name = try container.decode(String.self, forKey: .player1Name)
            player1Handicap = try container.decode(Double.self, forKey: .player1Handicap)
            player1Gender = try container.decode(String.self, forKey: .player1Gender)
            player1TeeColor = try container.decodeIfPresent(String.self, forKey: .player1TeeColor)
            player2Name = try container.decode(String.self, forKey: .player2Name)
            player2Handicap = try container.decode(Double.self, forKey: .player2Handicap)
            player2Gender = try container.decode(String.self, forKey: .player2Gender)
            player2TeeColor = try container.decodeIfPresent(String.self, forKey: .player2TeeColor)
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
            try container.encode(pairName, forKey: .pairName)
            try container.encode(player1Name, forKey: .player1Name)
            try container.encode(player1Handicap, forKey: .player1Handicap)
            try container.encode(player1Gender, forKey: .player1Gender)
            try container.encodeIfPresent(player1TeeColor, forKey: .player1TeeColor)
            try container.encode(player2Name, forKey: .player2Name)
            try container.encode(player2Handicap, forKey: .player2Handicap)
            try container.encode(player2Gender, forKey: .player2Gender)
            try container.encodeIfPresent(player2TeeColor, forKey: .player2TeeColor)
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
        
        init(id: String, matchId: String? = nil, pairName: String, player1Name: String, player1Handicap: Double, player1Gender: String, player1TeeColor: String? = nil, player2Name: String, player2Handicap: Double, player2Gender: String, player2TeeColor: String? = nil, scores: [String: Int]? = nil, totalScore: Int? = nil, createdAt: Date? = nil, updatedAt: Date? = nil, stablefordPoints: [String: Int]? = nil, netScores: [String: Int]? = nil, totalStableford: Int? = nil, totalNet: Int? = nil) {
            self.id = id
            self.matchId = matchId
            self.pairName = pairName
            self.player1Name = player1Name
            self.player1Handicap = player1Handicap
            self.player1Gender = player1Gender
            self.player1TeeColor = player1TeeColor
            self.player2Name = player2Name
            self.player2Handicap = player2Handicap
            self.player2Gender = player2Gender
            self.player2TeeColor = player2TeeColor
            self.scores = scores
            self.totalScore = totalScore
            self.createdAt = createdAt
            self.updatedAt = updatedAt
            self.stablefordPoints = stablefordPoints
            self.netScores = netScores
            self.totalStableford = totalStableford
            self.totalNet = totalNet
        }
    }
    
    init(id: String, courseId: String? = nil, course: GolfCourse? = nil, date: Date, status: MatchStatus, creatorId: String? = nil, createdAt: Date? = nil, updatedAt: Date? = nil, scoringTypeId: String? = nil, format: String? = nil, gameModeId: String? = nil, location: String? = nil, imageUrl: String? = nil) {
        self.id = id
        self.courseId = courseId
        self.course = course
        self.date = date
        self.status = status
        self.creatorId = creatorId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.scoringTypeId = scoringTypeId
        self.format = format
        self.gameModeId = gameModeId
        self.location = location
        self.imageUrl = imageUrl
    }
} 