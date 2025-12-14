import Foundation

// MARK: - Tipos de Puntuación
enum Gender: String, Codable {
    case male = "Masculino"
    case female = "Femenino"
}

enum GameModeType: String, Codable {
    case individual
    case fourball
    case foursome
    case greensome
    case greensomeChapman
    case scramble
}

struct ScoringType: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let name: String
    let displayName: String
    let description: String
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case displayName = "display_name"
        case description
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    // Implementación de Hashable
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: ScoringType, rhs: ScoringType) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Modos de Juego
struct GameMode: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let name: String
    let displayName: String
    let description: String
    let minPlayers: Int
    let maxPlayers: Int
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case displayName = "display_name"
        case description
        case minPlayers = "min_players"
        case maxPlayers = "max_players"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    var type: GameModeType? { GameModeType(rawValue: name) }
    
    // Implementación de Hashable
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: GameMode, rhs: GameMode) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Reglas de Hándicap
struct HandicapRules: Codable {
    let informalPercentage: Double
    let tournamentPercentage: Double
    var requiresTeamCalculation: Bool = false
    var teamCalculationFormula: TeamHandicapFormula?
    
    enum TeamHandicapFormula: String, Codable {
        case foursome
        case greensome
        case greensomeChapman
        case scramble
    }
    
    static func calculateTeamHandicap(for mode: GameMode, handicaps: [Double]) -> Double {
        switch mode.type {
        case .individual:
            return handicaps.first ?? 0
        case .fourball:
            return handicaps.reduce(0, +) / Double(handicaps.count)
        case .foursome:
            return handicaps.reduce(0, +) / Double(handicaps.count)
        case .greensome:
            return handicaps.reduce(0, +) / Double(handicaps.count)
        case .greensomeChapman:
            return handicaps.reduce(0, +) / Double(handicaps.count)
        case .scramble:
            return handicaps.reduce(0, +) / Double(handicaps.count)
        case .none:
            return 0
        }
    }
}

// MARK: - Cálculo de Puntuación
struct ScoreCalculation {
    static func calculateStablefordScore(par: Int, strokes: Int) -> Int {
        let difference = strokes - par
        switch difference {
        case ...(-3): return 5 // Albatros o mejor
        case -2: return 4      // Eagle
        case -1: return 3      // Birdie
        case 0: return 2       // Par
        case 1: return 1       // Bogey
        default: return 0      // Doble bogey o peor
        }
    }
    
    static func calculateAgainstParScore(par: Int, strokes: Int) -> Int {
        let difference = strokes - par
        switch difference {
        case ..<0: return 1    // Bajo par
        case 0: return 0       // Par
        default: return -1     // Sobre par
        }
    }
} 