import Foundation
import CoreLocation

extension CLLocationCoordinate2D: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(latitude)
        hasher.combine(longitude)
    }
    public static func == (lhs: CLLocationCoordinate2D, rhs: CLLocationCoordinate2D) -> Bool {
        lhs.latitude == rhs.latitude && lhs.longitude == rhs.longitude
    }
}

struct GolfCourse: Identifiable, Codable {
    var id: String
    var name: String
    var location: String
    var latitude: Double?
    var longitude: Double?
    var imageUrl: String?
    var createdAt: Date?
    var updatedAt: Date?
    var holes: [Hole]? = []
    var tees: [Tee]? = []

    enum CodingKeys: String, CodingKey {
        case id, name, location, latitude, longitude
        case imageUrl = "image_url"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case holes = "golf_course_holes"
        case tees = "golf_course_tees"
    }

    struct Hole: Identifiable, Codable, Hashable, Equatable {
        var id: String
        var courseId: String?
        var holeNumber: Int
        var par: Int
        var handicapIndex: Int
        var createdAt: Date?
        var updatedAt: Date?
        var distances: [String: Int]?

        enum CodingKeys: String, CodingKey {
            case id
            case courseId = "course_id"
            case holeNumber = "hole_number"
            case par
            case handicapIndex = "handicap_index"
            case createdAt = "created_at"
            case updatedAt = "updated_at"
            case distances
        }
        
        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            id = try container.decode(String.self, forKey: .id)
            courseId = try container.decodeIfPresent(String.self, forKey: .courseId)
            holeNumber = try container.decode(Int.self, forKey: .holeNumber)
            par = try container.decode(Int.self, forKey: .par)
            handicapIndex = try container.decode(Int.self, forKey: .handicapIndex)
            createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt)
            updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt)
            
            // Decodificar distances como JSONB
            if let distancesData = try? container.decodeIfPresent(Data.self, forKey: .distances) {
                if let distancesDict = try? JSONSerialization.jsonObject(with: distancesData) as? [String: Int] {
                    distances = distancesDict
                } else {
                    distances = nil
                }
            } else {
                distances = nil
            }
        }
        
        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(id, forKey: .id)
            try container.encodeIfPresent(courseId, forKey: .courseId)
            try container.encode(holeNumber, forKey: .holeNumber)
            try container.encode(par, forKey: .par)
            try container.encode(handicapIndex, forKey: .handicapIndex)
            try container.encodeIfPresent(createdAt, forKey: .createdAt)
            try container.encodeIfPresent(updatedAt, forKey: .updatedAt)
            
            // Codificar distances como JSONB
            if let distances = distances {
                let distancesData = try JSONSerialization.data(withJSONObject: distances)
                try container.encode(distancesData, forKey: .distances)
            }
        }
    }

    struct Tee: Identifiable, Codable, Equatable {
        let id: String
        let courseId: String?
        let color: String
        let gender: String?
        let slope: Double
        let rating: Double
        let createdAt: Date?
        let updatedAt: Date?
        
        enum CodingKeys: String, CodingKey {
            case id
            case courseId = "course_id"
            case color
            case gender
            case slope
            case rating
            case createdAt = "created_at"
            case updatedAt = "updated_at"
        }
    }
    
    struct TeeDistance: Identifiable, Codable, Equatable {
        let id: String
        let teeId: String?
        let holeId: String?
        let distance: Int
        let createdAt: Date?
        let updatedAt: Date?
        
        enum CodingKeys: String, CodingKey {
            case id
            case teeId = "tee_id"
            case holeId = "hole_id"
            case distance
            case createdAt = "created_at"
            case updatedAt = "updated_at"
        }
    }
}

// Implementación manual de Hashable y Equatable para GolfCourse
extension GolfCourse: Hashable, Equatable {
    static func == (lhs: GolfCourse, rhs: GolfCourse) -> Bool {
        lhs.id == rhs.id
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// Extensión para hacer CLLocationCoordinate2D codificable
extension CLLocationCoordinate2D: Codable {
    enum CodingKeys: String, CodingKey {
        case latitude
        case longitude
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let latitude = try container.decode(Double.self, forKey: .latitude)
        let longitude = try container.decode(Double.self, forKey: .longitude)
        self.init(latitude: latitude, longitude: longitude)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(latitude, forKey: .latitude)
        try container.encode(longitude, forKey: .longitude)
    }
}

extension GolfCourse.Tee {
    static func getAppropriateTee(for gender: String?, tees: [GolfCourse.Tee]) -> String {
        guard !tees.isEmpty else { return "" }
        let teeOrder: [String] = gender?.lowercased() == "femenino"
            ? ["rojas", "verdes", "amarillas", "blancas", "azules", "negras"]
            : ["amarillas", "blancas", "azules", "rojas", "verdes", "negras"]
        for teeColor in teeOrder {
            if let tee = tees.first(where: { $0.color.lowercased() == teeColor.lowercased() }) {
                return tee.color
            }
        }
        return tees.first?.color ?? ""
    }
}

