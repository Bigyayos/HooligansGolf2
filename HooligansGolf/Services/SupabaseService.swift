import Foundation
import Supabase
import CoreLocation

enum SupabaseError: Error {
    case authenticationError(String)
    case dataError
    case networkError(String)
    case storageError(String)
    case unknownError(String)
}

protocol DatabaseRecord: Codable {
    var id: String { get }
}

extension AppUser: DatabaseRecord {}
extension GolfCourse: DatabaseRecord {}
extension QuickMatch: DatabaseRecord {}
extension IndividualMatch: DatabaseRecord {}
extension FourballMatch: DatabaseRecord {}
extension FoursomeMatch: DatabaseRecord {}
extension GreensomeMatch: DatabaseRecord {}
extension ScrambleMatch: DatabaseRecord {}
extension Tournament: DatabaseRecord {}
extension GameMode: DatabaseRecord {}
extension ScoringType: DatabaseRecord {}

final class SupabaseService {
    static let shared = SupabaseService()
    
    private let client: SupabaseClient
    
    private init() {
        let url = URL(string: SupabaseConfig.apiURL)!
        let key = SupabaseConfig.apiKey
        self.client = SupabaseClient(supabaseURL: url, supabaseKey: key)
    }
    
    private func encode<T: DatabaseRecord>(_ record: T) throws -> [String: Any] {
        let data = try JSONEncoder().encode(record)
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw SupabaseError.dataError
        }
        return json
    }
    
    private func decode<T: DatabaseRecord>(_ data: Any) throws -> T {
        let jsonData = try JSONSerialization.data(withJSONObject: data)
        return try JSONDecoder().decode(T.self, from: jsonData)
    }
    
    private func decodeArray<T: DatabaseRecord>(_ data: Any) throws -> [T] {
        let jsonData = try JSONSerialization.data(withJSONObject: data)
        return try JSONDecoder().decode([T].self, from: jsonData)
    }
}

// MARK: - Helper Functions
extension SupabaseService {
    private func createDateDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)
            
            let formatter = DateFormatter()
            let formats = ["yyyy-MM-dd'T'HH:mm:ss.SSSZ", "yyyy-MM-dd'T'HH:mm:ssZ", "yyyy-MM-dd HH:mm:ss"]
            
            for format in formats {
                formatter.dateFormat = format
                if let date = formatter.date(from: dateString) {
                    return date
                }
            }
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Date string does not match any expected format: \(dateString)")
        }
        return decoder
    }
    
    func initializeTestData() async {
        print("🟢 [DatabaseService] Inicializando datos de prueba...")
        
        // Verificar si ya existen datos
        do {
            let existingModes = try await fetchGameModes()
            let existingTypes = try await fetchScoringTypes()
            
            if !existingModes.isEmpty && !existingTypes.isEmpty {
                print("✅ Datos de configuración ya existen")
                return
            }
        } catch {
            print("⚠️ Error verificando datos existentes: \(error)")
        }
        
        // Agregar modos de juego de prueba
        let gameModes = [
            ["id": "1", "name": "individual", "display_name": "Individual", "description": "Juego individual", "min_players": 1, "max_players": 1],
            ["id": "2", "name": "fourball", "display_name": "Fourball", "description": "Juego por parejas", "min_players": 2, "max_players": 4],
            ["id": "3", "name": "foursome", "display_name": "Foursome", "description": "Juego por parejas alternado", "min_players": 2, "max_players": 4],
            ["id": "4", "name": "greensome", "display_name": "Greensome", "description": "Juego por parejas selección", "min_players": 2, "max_players": 4],
            ["id": "5", "name": "scramble", "display_name": "Scramble", "description": "Juego por equipos", "min_players": 2, "max_players": 4]
        ]
        
        // Agregar tipos de puntuación de prueba
        let scoringTypes = [
            ["id": "1", "name": "stroke_play", "display_name": "Stroke Play", "description": "Conteo de golpes"],
            ["id": "2", "name": "stableford", "display_name": "Stableford", "description": "Sistema de puntos"],
            ["id": "3", "name": "match_play", "display_name": "Match Play", "description": "Juego por hoyos"]
        ]
        
        do {
            // Insertar modos de juego
            for mode in gameModes {
                let jsonData = try JSONSerialization.data(withJSONObject: mode)
                try await client.database
                    .from("game_modes")
                    .upsert(jsonData)
                    .execute()
            }
            print("✅ Modos de juego agregados")
            
            // Insertar tipos de puntuación
            for type in scoringTypes {
                let jsonData = try JSONSerialization.data(withJSONObject: type)
                try await client.database
                    .from("scoring_types")
                    .upsert(jsonData)
                    .execute()
            }
            print("✅ Tipos de puntuación agregados")
            
        } catch {
            print("❌ Error agregando datos de prueba: \(error)")
        }
    }
}

// MARK: - Auth
extension SupabaseService {
    func signIn(email: String, password: String) async throws -> AppUser {
        do {
            let response = try await client.auth.signIn(email: email, password: password)
            let userId = response.user.id.uuidString
            
            // Obtener el perfil completo del usuario
            let profile = try await fetchUser(id: userId)
            return profile
        } catch {
            throw SupabaseError.authenticationError("Error al iniciar sesión: \(error.localizedDescription)")
        }
    }
    
    func signUp(email: String, password: String, data: [String: Any]) async throws -> AppUser {
        do {
            let userData = data.mapValues { value -> Auth.AnyJSON in
                if let str = value as? String { return .string(str) }
                if let int = value as? Int { return .double(Double(int)) }
                if let double = value as? Double { return .double(double) }
                if let bool = value as? Bool { return .bool(bool) }
                return .null
            }
            
            let response = try await client.auth.signUp(email: email, password: password, data: userData)
            let userId = response.user.id.uuidString
            
            // Crear el perfil del usuario
            let appUser = try await createUser(
                id: userId,
                email: email,
                name: data["name"] as? String ?? "Usuario"
            )
            
            return appUser
        } catch {
            print("❌ [Supabase] Error original en registro:", error)
            throw SupabaseError.authenticationError("Error al registrar usuario: \(error.localizedDescription)")
        }
    }
    
    func signOut() async throws {
        do {
            try await client.auth.signOut()
        } catch {
            throw SupabaseError.authenticationError("Error al cerrar sesión: \(error.localizedDescription)")
        }
    }
}

// MARK: - Storage
extension SupabaseService {
    func uploadProfileImage(userId: String, imageData: Data) async throws -> String {
        do {
            print("🔍 [SupabaseService] Iniciando subida de imagen para userId: \(userId)")
            print("🔍 [SupabaseService] Tamaño de imagen: \(imageData.count) bytes")
            
            let path = "\(userId)/profile.jpg"
            print("🔍 [SupabaseService] Path de almacenamiento: \(path)")
            
            // Intentar eliminar la imagen anterior si existe
            print("🔍 [SupabaseService] Verificando si existe imagen anterior...")
            do {
                try await client.storage
                    .from(SupabaseConfig.storageBuckets.profiles)
                    .remove(paths: [path])
                print("✅ [SupabaseService] Imagen anterior eliminada")
            } catch {
                print("ℹ️ [SupabaseService] No se encontró imagen anterior para eliminar: \(error.localizedDescription)")
            }
            
            print("🔍 [SupabaseService] Subiendo nueva imagen a Supabase Storage...")
            let uploadResponse = try await client.storage
                .from(SupabaseConfig.storageBuckets.profiles)
                .upload(
                    path: path,
                    file: imageData
                )
            print("✅ [SupabaseService] Imagen subida exitosamente: \(uploadResponse)")
            
            print("🔍 [SupabaseService] Generando URL firmada...")
            let url = try await client.storage
                .from(SupabaseConfig.storageBuckets.profiles)
                .createSignedURL(path: path, expiresIn: 3600)
            
            print("✅ [SupabaseService] URL generada: \(url.absoluteString)")
            return url.absoluteString
            
        } catch {
            print("❌ [SupabaseService] Error en uploadProfileImage: \(error)")
            print("❌ [SupabaseService] Error details: \(error.localizedDescription)")
            throw SupabaseError.storageError("Error al subir la imagen: \(error.localizedDescription)")
        }
    }
}

// MARK: - Usuarios
extension SupabaseService {
    func updateUserProfile(_ user: AppUser) async throws -> AppUser {
        do {
            print("📝 [DatabaseService] updateUserProfile - datos enviados: \(user)")
            let response = try await client.database
                .from("users")
                .update(user)
                .eq("id", value: user.id)
                .execute()
            print("📝 [DatabaseService] updateUserProfile - respuesta: \(response)")
            return user
        } catch {
            print("❌ [DatabaseService] Error en updateUserProfile: \(error)")
            throw SupabaseError.dataError
        }
    }

    func fetchUser(id: String) async throws -> AppUser {
        let normalizedId = id.lowercased()
        print("🔍 [DEBUG] fetchUser - ID original: \(id), ID normalizado: \(normalizedId)")
        
        do {
            let response = try await client.database
                .from("users")
                .select()
                .eq("id", value: normalizedId)
                .single()
                .execute()
            
            // Si la respuesta es un diccionario
            if let jsonData = response.data as? [String: Any] {
                return try decodeUserFromDictionary(jsonData)
            }
            
            // Si la respuesta es Data
            if let data = response.data as? Data {
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                        return try decodeUserFromDictionary(json)
                    }
                } catch {
                    print("⚠️ [DatabaseService] Error decodificando Data: \(error)")
                }
            }
            
            print("❌ [DatabaseService] Error: Formato de respuesta no reconocido")
            throw SupabaseError.dataError
        } catch {
            print("❌ [DatabaseService] Error en fetchUser: \(error)")
            throw SupabaseError.dataError
        }
    }
    
    private func decodeUserFromDictionary(_ dict: [String: Any]) throws -> AppUser {
        // Crear un diccionario mutable para modificar
        var userDict = dict
        
        // Asegurarnos de que los campos requeridos existan
        guard let id = userDict["id"] as? String,
              let email = userDict["email"] as? String,
              let name = userDict["name"] as? String else {
            throw SupabaseError.dataError
        }
        
        // Convertir los campos opcionales
        let handicap = userDict["handicap"] as? Double
        let location = userDict["location"] as? String
        let profileImageUrl = userDict["profile_image_url"] as? String
        let gender = userDict["gender"] as? String
        let tournamentsPlayed = userDict["tournaments_played"] as? Int
        let quickMatchesPlayed = userDict["quick_matches_played"] as? Int
        let achievements = userDict["achievements"] as? [String: Any]
        let phone = userDict["phone"] as? String
        let role = userDict["role"] as? String
        let aud = userDict["aud"] as? String
        let encryptedPassword = userDict["encrypted_password"] as? String
        let emailConfirmedAt = userDict["email_confirmed_at"] as? Date
        let invitedAt = userDict["invited_at"] as? Date
        let confirmationToken = userDict["confirmation_token"] as? String
        let confirmationSentAt = userDict["confirmation_sent_at"] as? Date
        let recoveryToken = userDict["recovery_token"] as? String
        let recoverySentAt = userDict["recovery_sent_at"] as? Date
        let emailChangeTokenNew = userDict["email_change_token_new"] as? String
        let emailChange = userDict["email_change"] as? String
        let emailChangeSentAt = userDict["email_change_sent_at"] as? Date
        let lastSignInAt = userDict["last_sign_in_at"] as? Date
        let rawAppMetaData = userDict["raw_app_meta_data"] as? [String: Any]
        let rawUserMetaData = userDict["raw_user_meta_data"] as? [String: Any]
        let isSuperAdmin = userDict["is_super_admin"] as? Bool
        let phoneConfirmedAt = userDict["phone_confirmed_at"] as? Date
        let phoneChange = userDict["phone_change"] as? String
        let phoneChangeToken = userDict["phone_change_token"] as? String
        let phoneChangeSentAt = userDict["phone_change_sent_at"] as? Date
        let confirmedAt = userDict["confirmed_at"] as? Date
        let emailChangeTokenCurrent = userDict["email_change_token_current"] as? String
        let emailChangeConfirmStatus = userDict["email_change_confirm_status"] as? Int
        let bannedUntil = userDict["banned_until"] as? Date
        let reauthenticationToken = userDict["reauthentication_token"] as? String
        let reauthenticationSentAt = userDict["reauthentication_sent_at"] as? Date
        let isSsoUser = userDict["is_sso_user"] as? Bool
        let deletedAt = userDict["deleted_at"] as? Date
        let isAnonymous = userDict["is_anonymous"] as? Bool
        let createdAt = userDict["created_at"] as? Date
        let updatedAt = userDict["updated_at"] as? Date
        
        return AppUser(
            id: id,
            email: email,
            name: name,
            handicap: handicap,
            location: location,
            profileImageUrl: profileImageUrl,
            gender: gender,
            tournamentsPlayed: tournamentsPlayed,
            quickMatchesPlayed: quickMatchesPlayed,
            achievements: achievements,
            phone: phone
        )
    }

    func createUser(id: String, email: String, name: String) async throws -> AppUser {
        let normalizedId = id.lowercased()
        let normalizedEmail = email.lowercased()
        let user = AppUser(
            id: normalizedId,
            email: normalizedEmail,
            name: name,
            handicap: nil,
            location: nil,
            profileImageUrl: nil,
            gender: nil,
            tournamentsPlayed: 0,
            quickMatchesPlayed: 0,
            achievements: nil,
            phone: nil
        )
        do {
            let response = try await client.database
                .from("users")
                .insert(user)
                .execute()
            print("📝 [DatabaseService] createUser - respuesta:", response)
            return user
        } catch {
            // Captura el error como string y busca el código 23505
            let errorString = String(describing: error)
            if errorString.contains("23505") {
                print("⚠️ [DatabaseService] Usuario ya existe, recuperando existente")
                print("🔍 [DatabaseService] Buscando usuario con id normalizado: \(normalizedId)")
                let existingResponse = try await client.database
                    .from("users")
                    .select()
                    .eq("id", value: normalizedId)
                    .execute()
                print("📝 [DatabaseService] Respuesta de búsqueda de usuario existente: \(existingResponse.data)")
                // Intentar decodificar de varias formas
                if let dataArray = existingResponse.data as? [[String: Any]], let first = dataArray.first {
                    if let existingUser = try? JSONDecoder().decode(AppUser.self, from: JSONSerialization.data(withJSONObject: first)) {
                        return existingUser
                    } else {
                        print("❌ [DatabaseService] No se pudo decodificar el usuario existente (array)")
                    }
                } else if let dict = existingResponse.data as? [String: Any] {
                    if let existingUser = try? JSONDecoder().decode(AppUser.self, from: JSONSerialization.data(withJSONObject: dict)) {
                        return existingUser
                    } else {
                        print("❌ [DatabaseService] No se pudo decodificar el usuario existente (dict)")
                    }
                } else if let data = existingResponse.data as? Data {
                    // Intenta decodificar como array de AppUser
                    if let users = try? JSONDecoder().decode([AppUser].self, from: data), let existingUser = users.first {
                        return existingUser
                    }
                    // Si falla, intenta como un solo AppUser
                    else if let existingUser = try? JSONDecoder().decode(AppUser.self, from: data) {
                        return existingUser
                    } else {
                        print("❌ [DatabaseService] No se pudo decodificar el usuario existente (Data)")
                    }
                }
                print("❌ [DatabaseService] No se encontró el usuario existente tras error 23505")
            }
            print("❌ [DatabaseService] Error en createUser:", error)
            throw SupabaseError.dataError
        }
    }

    func getAllUsers() async throws -> [AppUser] {
        let response = try await client.database
            .from("users")
            .select()
            .execute()
        
        if let dataArray = response.data as? [[String: Any]] {
            let data = try JSONSerialization.data(withJSONObject: dataArray)
            return try JSONDecoder().decode([AppUser].self, from: data)
        } else if let data = response.data as? Data {
            return try JSONDecoder().decode([AppUser].self, from: data)
        } else {
            throw SupabaseError.dataError
        }
    }

    // Incrementar un contador en la tabla de usuarios
    func incrementUserCounter(userId: String, field: String) async throws {
        // Obtener el valor actual
        let user = try await fetchUser(id: userId)
        let currentValue = (field == "quick_matches_played" ? user.quickMatchesPlayed : user.tournamentsPlayed) ?? 0
        let updateData = [field: currentValue + 1]
        try await client.database
            .from("users")
            .update(updateData)
            .eq("id", value: userId)
            .execute()
    }
}

// MARK: - Golf Courses
extension SupabaseService {
    func getGolfCourses() async throws -> [GolfCourse] {
        print("🟢 [DatabaseService] getGolfCourses - INICIO")
        do {
            let response = try await client.database
                .from("golf_courses")
                .select("*, golf_course_tees(*), golf_course_holes(*)")
                .execute()
            
            print("📝 [DatabaseService] getGolfCourses - response.data: \(type(of: response.data)) - \(response.data)")
            
            let decoder = createDateDecoder()
            
            if let dataArray = response.data as? [[String: Any]] {
                let data = try JSONSerialization.data(withJSONObject: dataArray)
                return try decoder.decode([GolfCourse].self, from: data)
            } else if let data = response.data as? Data {
                return try decoder.decode([GolfCourse].self, from: data)
            } else {
                print("❌ [ERROR] response.data no es un array ni Data: \(type(of: response.data))")
                throw SupabaseError.dataError
            }
        } catch {
            print("❌ [DatabaseService] Error en getGolfCourses: \(error)")
            throw SupabaseError.dataError
        }
    }
}

// MARK: - Quick Matches
extension SupabaseService {
    func fetchQuickMatchPlayers(matchId: String) async throws -> [QuickMatch.Player] {
        do {
            let response = try await client.database
    .from("quick_matches")
    .select("*, course:golf_courses!course_id(*, golf_course_holes(*), golf_course_tees(*))")
    .execute()
            
            print("📝 [DatabaseService] Respuesta de fetchQuickMatchPlayers: \(type(of: response.data)) - \(response.data)")
            
            if let dataArray = response.data as? [[String: Any]],
               let data = try? JSONSerialization.data(withJSONObject: dataArray) {
                return try JSONDecoder().decode([QuickMatch.Player].self, from: data)
            } else if let data = response.data as? Data {
                return try JSONDecoder().decode([QuickMatch.Player].self, from: data)
            }
            return []
        } catch {
            print("❌ [ERROR] Error en fetchQuickMatchPlayers:", error)
            return []
        }
    }

    func fetchQuickMatches() async throws -> [QuickMatch] {
        do {
            let response = try await client.database
                .from("quick_matches")
                .select("*, players:quick_match_players(*), course:golf_courses!course_id(*, golf_course_holes(*), golf_course_tees(*))")
                .execute()
            
            var matches: [QuickMatch] = []
            let decoder = createDateDecoder()
            
            if let dataArray = response.data as? [[String: Any]] {
                let data = try JSONSerialization.data(withJSONObject: dataArray)
                matches = try decoder.decode([QuickMatch].self, from: data)
            } else if let data = response.data as? Data {
                matches = try decoder.decode([QuickMatch].self, from: data)
            } else {
                print("❌ [ERROR] Formato de datos no reconocido:", type(of: response.data))
                throw SupabaseError.dataError
            }
            
            return matches
        } catch {
            print("❌ [ERROR] Error en fetchQuickMatches:", error)
            throw SupabaseError.dataError
        }
    }
    
    func updateQuickMatchStatus(_ matchId: String, status: QuickMatch.MatchStatus) async throws {
        do {
            let matchData = ["status": status.rawValue]
            
            let _ = try await client.database
                .from("quick_matches")
                .update(matchData)
                .eq("id", value: matchId)
                .execute()
        } catch {
            throw SupabaseError.dataError
        }
    }
    
    // Structs auxiliares para la inserción
    private struct PlayerInsert: Encodable {
        let id: String
        let user_id: String
        let name: String
        let handicap: Double
        let gender: String
        let tee_color: String
        let scores: [Int]
        let total_score: Int
        let stableford_points: [Int]?
        let net_scores: [Int]?
        let total_stableford: Int?
        let total_net: Int?
    }

    struct QuickMatchInsert: Codable {
        let course_id: String
        let date: Date
        let game_mode_id: String
        let scoring_type_id: String
        let status: String
        let creator_id: String
        let location: String?
        let image_url: String?
        let format: String
    }

    func fetchGameModes() async throws -> [GameMode] {
        do {
            let response = try await client.database
                .from("game_modes")
                .select()
                .execute()
            
            let decoder = createDateDecoder()
            
            if let dataArray = response.data as? [[String: Any]] {
                let data = try JSONSerialization.data(withJSONObject: dataArray)
                return try decoder.decode([GameMode].self, from: data)
            } else if let data = response.data as? Data {
                return try decoder.decode([GameMode].self, from: data)
            } else {
                throw SupabaseError.dataError
            }
        } catch {
            print("❌ [DatabaseService] Error en fetchGameModes: \(error)")
            throw SupabaseError.dataError
        }
    }

    func fetchScoringTypes() async throws -> [ScoringType] {
        do {
            let response = try await client.database
                .from("scoring_types")
                .select()
                .execute()
            
            let decoder = createDateDecoder()
            
            if let dataArray = response.data as? [[String: Any]] {
                let data = try JSONSerialization.data(withJSONObject: dataArray)
                return try decoder.decode([ScoringType].self, from: data)
            } else if let data = response.data as? Data {
                return try decoder.decode([ScoringType].self, from: data)
            } else {
                throw SupabaseError.dataError
            }
        } catch {
            print("❌ [DatabaseService] Error en fetchScoringTypes: \(error)")
            throw SupabaseError.dataError
        }
    }

    struct QuickMatchDB: Decodable {
        let id: String
        // Puedes añadir otros campos si los necesitas
    }

    func createQuickMatch(_ match: QuickMatch) async throws -> QuickMatchDB {
        print("📝 [DatabaseService] Creando partido rápido...")
        print("📝 [DatabaseService] Datos del partido: \(match)")
        print("🔍 [DEBUG] Verificando teeColor de jugadores:")
        for player in match.players ?? [] {
            print("  - Jugador: \(player.name), teeColor: \(player.teeColor ?? "nil")")
        }
        
        // Crear diccionario para inserción
        let matchData: [String: Any] = [
            "course_id": match.courseId,
            "date": ISO8601DateFormatter().string(from: match.date),
            "game_mode_id": match.gameModeId ?? match.gameMode?.id ?? "",
            "scoring_type_id": match.scoringTypeId ?? match.scoringType?.id ?? "",
            "status": match.status.rawValue,
            "creator_id": match.creatorId,
            "location": match.location ?? "",
            "image_url": match.imageUrl ?? "",
            "format": match.gameMode?.name ?? "unknown"
        ]
        
        print("📝 [DatabaseService] Datos a insertar: \(matchData)")
        
        // Convertir a JSON Data
        let jsonData = try JSONSerialization.data(withJSONObject: matchData)
        print("📝 [DatabaseService] JSON Data creado: \(jsonData.count) bytes")
        
        let response = try await client.database
            .from("quick_matches")
            .insert(jsonData)
            .execute()
        
        print("📝 [DatabaseService] Respuesta de Supabase: \(response)")
        print("📝 [DatabaseService] Tipo de respuesta.data: \(type(of: response.data))")
        
        // Verificar el contenido de la respuesta
        let responseData = response.data
        if let data = responseData as? Data {
            print("📝 [DatabaseService] Respuesta.data es Data con \(data.count) bytes")
            if let responseString = String(data: data, encoding: .utf8) {
                print("📝 [DatabaseService] Respuesta como string: \(responseString)")
            }
        } else {
            print("📝 [DatabaseService] Respuesta.data no es Data, es: \(type(of: responseData))")
        }
        
        // Decodificar solo el id del partido creado
        if let dataArray = response.data as? [[String: Any]],
           let data = try? JSONSerialization.data(withJSONObject: dataArray) {
            let created = try JSONDecoder().decode([QuickMatchDB].self, from: data)
            if let createdMatch = created.first {
                return createdMatch
            }
        } else if let data = response.data as? Data {
            let created = try JSONDecoder().decode([QuickMatchDB].self, from: data)
            if let createdMatch = created.first {
                return createdMatch
            }
        }
        throw SupabaseError.dataError
    }

    struct QuickMatchPlayerInsert: Encodable {
        let match_id: String
        let user_id: String
        let name: String
        let handicap: Double
        let gender: String
        let tee_color: String
        let scores: [Int]
        let total_score: Int
        let stableford_points: [Int]?
        let net_scores: [Int]?
        let total_stableford: Int?
        let total_net: Int?
    }

    func insertQuickMatchPlayers(matchId: String, players: [QuickMatch.Player]) async throws {
        print("🟢 [DEBUG] Insertando jugadores para match_id:", matchId)
        for player in players {
            print("  - Jugador: \(player.name), teeColor: \(player.teeColor ?? "nil")")
        }
        
        // Crear array de diccionarios para inserción
        var playersData: [[String: Any]] = []
        
        for player in players {
            let playerDict: [String: Any] = [
                "match_id": matchId,
                "user_id": player.userId,
                "name": player.name,
                "handicap": player.handicap,
                "gender": String(player.gender),
                "tee_color": player.teeColor ?? "",
                "scores": player.scores ?? [],
                "total_score": player.totalScore ?? 0,
                "stableford_points": player.stablefordPoints ?? [],
                "net_scores": player.netScores ?? [],
                "total_stableford": player.totalStableford ?? 0,
                "total_net": player.totalNet ?? 0
            ]
            playersData.append(playerDict)
        }
        
        do {
            // Convertir a JSON Data
            let jsonData = try JSONSerialization.data(withJSONObject: playersData)
            print("📝 [DatabaseService] JSON Data para jugadores creado: \(jsonData.count) bytes")
            
            let response = try await client.database
                .from("quick_match_players")
                .insert(jsonData)
                .execute()
            print("📝 [DatabaseService] Respuesta de insertQuickMatchPlayers: \(response)")
        } catch {
            print("❌ [ERROR] Error en insertQuickMatchPlayers:", error)
            throw error
        }
    }

    // Struct para actualización parcial de jugador
    struct QuickMatchPlayerUpdate: Encodable {
        let scores: [Int]
        let total_score: Int
        let stableford_points: [Int]
        let net_scores: [Int]
        let total_stableford: Int
        let total_net: Int
    }

    func updateQuickMatchPlayer(id: String, playerData: QuickMatchPlayerUpdate) async throws {
        print("[DEBUG] updateQuickMatchPlayer id:", id, "data:", playerData)
        do {
            let response = try await client.database
                .from("quick_match_players")
                .update(playerData)
                .eq("id", value: id)
                .execute()
            print("[DEBUG] Respuesta de updateQuickMatchPlayer:", response)
        } catch {
            print("❌ [ERROR] Error al actualizar jugador:", error)
            throw SupabaseError.dataError
        }
    }

    func deleteQuickMatch(id: String) async throws {
        do {
            // Primero eliminamos los jugadores asociados
            try await client.database
                .from("quick_match_players")
                .delete()
                .eq("match_id", value: id)
                .execute()
            
            // Luego eliminamos el partido
            try await client.database
                .from("quick_matches")
                .delete()
                .eq("id", value: id)
                .execute()
        } catch {
            throw SupabaseError.dataError
        }
    }

    // Para updates simples de campos individuales (ej: tee_color)
    func updateQuickMatchPlayerField(id: String, data: [String: String?]) async throws {
        print("🟢 [DEBUG] Actualizando campo de jugador id:", id)
        print("  - Datos a actualizar:", data)
        try await client.database
            .from("quick_match_players")
            .update(data)
            .eq("id", value: id)
            .execute()
    }

    func updateQuickMatch(id: String, matchData: [String: String?]) async throws {
        do {
            try await client.database
                .from("quick_matches")
                .update(matchData)
                .eq("id", value: id)
                .execute()
        } catch {
            throw SupabaseError.dataError
        }
    }

    // Obtener partidos rápidos jugados por el usuario
    func fetchQuickMatchesForUser(userId: String) async throws -> [QuickMatch] {
        let normalizedUserId = userId.lowercased()
        print("🔍 [DEBUG] fetchQuickMatchesForUser para userId:", userId)
        print("🔍 [DEBUG] fetchQuickMatchesForUser para userId normalizado:", normalizedUserId)
        
        // Primero obtener los IDs de los partidos donde el usuario participa
        let matchIdsResponse = try await client.database
            .from("quick_match_players")
            .select("match_id, user_id, name, total_score, scores, handicap, gender, tee_color, stableford_points, net_scores, total_stableford, total_net")
            .eq("user_id", value: normalizedUserId)
            .execute()
        
        print("📊 [DEBUG] Respuesta de quick_match_players:", type(of: matchIdsResponse.data))
        
        var matchIds: [String] = []
        if let dataArray = matchIdsResponse.data as? [[String: Any]] {
            print("📊 [DEBUG] Datos encontrados en quick_match_players:", dataArray.count)
            for item in dataArray {
                if let matchId = item["match_id"] as? String {
                    let name = item["name"] as? String ?? "unknown"
                    print("  - Match ID: \(matchId), Name: \(name)")
                    matchIds.append(matchId)
                }
            }
        } else if let data = matchIdsResponse.data as? Data {
            print("📊 [DEBUG] Respuesta de quick_match_players es Data con tamaño:", data.count)
            if let jsonString = String(data: data, encoding: .utf8) {
                print("📊 [DEBUG] Contenido JSON de quick_match_players (completo):\n", jsonString)
                do {
                    if let jsonArray = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                        print("📊 [DEBUG] Datos encontrados en quick_match_players (Data parsed):", jsonArray.count)
                        for item in jsonArray {
                            if let matchId = item["match_id"] as? String {
                                let name = item["name"] as? String ?? "unknown"
                                print("  - Match ID: \(matchId), Name: \(name)")
                                matchIds.append(matchId)
                            }
                        }
                    } else if let jsonDict = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                        if let matchId = jsonDict["match_id"] as? String {
                            let name = jsonDict["name"] as? String ?? "unknown"
                            print("  - Match ID: \(matchId), Name: \(name)")
                            matchIds.append(matchId)
                        }
                    }
                } catch {
                    print("❌ [DEBUG] Error al parsear JSON de quick_match_players:", error)
                    print("❌ [DEBUG] JSON que falló:", jsonString)
                }
            } else {
                print("❌ [DEBUG] No se pudo convertir Data a String para quick_match_players")
            }
        }
        
        print("📊 [DEBUG] IDs de partidos encontrados: \(matchIds)")
        
        if matchIds.isEmpty {
            print("📊 [DEBUG] No se encontraron partidos para el usuario")
            return []
        }
        
        // Luego obtener los partidos completos
        let response = try await client.database
            .from("quick_matches")
            .select("*, players:quick_match_players(*), course:golf_courses!course_id(*, golf_course_holes(*), golf_course_tees(*))")
            .in("id", values: matchIds)
            .execute()
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)
            
            let formatter = DateFormatter()
            let formats = ["yyyy-MM-dd'T'HH:mm:ss.SSSZ", "yyyy-MM-dd'T'HH:mm:ssZ", "yyyy-MM-dd HH:mm:ss"]
            
            for format in formats {
                formatter.dateFormat = format
                if let date = formatter.date(from: dateString) {
                    return date
                }
            }
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Date string does not match any expected format: \(dateString)")
        }
        
        var userMatches: [QuickMatch] = []
        if let dataArray = response.data as? [[String: Any]] {
            let data = try JSONSerialization.data(withJSONObject: dataArray)
            userMatches = try decoder.decode([QuickMatch].self, from: data)
        } else if let data = response.data as? Data {
            userMatches = try decoder.decode([QuickMatch].self, from: data)
        } else {
            throw SupabaseError.dataError
        }
        
        print("📊 [DEBUG] Partidos del usuario: \(userMatches.count)")
        print("📊 [DEBUG] Partidos completados: \(userMatches.filter { $0.status == .completed }.count)")
        print("📊 [DEBUG] Estados de partidos: \(userMatches.map { $0.status.rawValue })")
        
        return userMatches
    }

    // Función de depuración para verificar el estado de los datos
    func debugQuickMatchData() async {
        print("🔍 [DEBUG] Verificando datos de quick_matches...")
        
        do {
            // Verificar partidos
            let matchesResponse = try await client.database
                .from("quick_matches")
                .select("id, status, date")
                .execute()
            
            if let matchesData = matchesResponse.data as? [[String: Any]] {
                print("📊 Total partidos: \(matchesData.count)")
                let completedMatches = matchesData.filter { ($0["status"] as? String) == "completed" }
                print("📊 Partidos completados: \(completedMatches.count)")
            }
            
            // Verificar jugadores
            let playersResponse = try await client.database
                .from("quick_match_players")
                .select("id, match_id, user_id, name, scores, total_score")
                .execute()
            
            if let playersData = playersResponse.data as? [[String: Any]] {
                print("📊 Total jugadores: \(playersData.count)")
                let playersWithScores = playersData.filter { 
                    if let scores = $0["scores"] as? [Int] {
                        return !scores.isEmpty
                    }
                    return false
                }
                print("📊 Jugadores con scores: \(playersWithScores.count)")
            }
            
        } catch {
            print("❌ [ERROR] Error al verificar datos:", error)
        }
    }

    // Función de depuración específica para partidos completados
    func debugCompletedMatchesForUser(userId: String) async {
        let normalizedUserId = userId.lowercased()
        print("🔍 [DEBUG] Verificando partidos completados para userId:", userId)
        print("🔍 [DEBUG] Verificando partidos completados para userId normalizado:", normalizedUserId)
        
        do {
            // 1. Verificar partidos completados directamente
            let completedResponse = try await client.database
                .from("quick_matches")
                .select("id, status, date, creator_id")
                .eq("status", value: "completed")
                .execute()
            
            if let completedData = completedResponse.data as? [[String: Any]] {
                print("📊 [DEBUG] Total partidos completados en BD:", completedData.count)
                print("📊 [DEBUG] IDs de partidos completados:", completedData.map { $0["id"] as? String ?? "unknown" })
            }
            
            // 2. Verificar partidos donde el usuario participa
            let userMatchesResponse = try await client.database
                .from("quick_match_players")
                .select("match_id, user_id, name")
                .eq("user_id", value: normalizedUserId)
                .execute()
            
            if let userMatchesData = userMatchesResponse.data as? [[String: Any]] {
                print("📊 [DEBUG] Partidos donde participa el usuario:", userMatchesData.count)
                let matchIds = userMatchesData.map { $0["match_id"] as? String ?? "unknown" }
                print("📊 [DEBUG] IDs de partidos del usuario:", matchIds)
                
                // 3. Verificar el status de esos partidos
                if !matchIds.isEmpty {
                    let statusResponse = try await client.database
                        .from("quick_matches")
                        .select("id, status, date")
                        .in("id", values: matchIds)
                        .execute()
                    
                    if let statusData = statusResponse.data as? [[String: Any]] {
                        print("📊 [DEBUG] Estados de partidos del usuario:")
                        for match in statusData {
                            print("  - ID: \(match["id"] as? String ?? "unknown"), Status: \(match["status"] as? String ?? "unknown")")
                        }
                        
                        let completedUserMatches = statusData.filter { ($0["status"] as? String) == "completed" }
                        print("📊 [DEBUG] Partidos completados del usuario:", completedUserMatches.count)
                    }
                }
            }
            
        } catch {
            print("❌ [ERROR] Error al verificar partidos completados:", error)
        }
    }

    // Función de depuración específica para el problema de fetchQuickMatchesForUser
    func debugFetchQuickMatchesForUser(userId: String) async {
        let normalizedUserId = userId.lowercased()
        print("🔍 [DEBUG] debugFetchQuickMatchesForUser para userId:", userId)
        print("🔍 [DEBUG] debugFetchQuickMatchesForUser para userId normalizado:", normalizedUserId)
        print("🔍 [DEBUG] User ID length:", userId.count)
        print("🔍 [DEBUG] User ID contains spaces:", userId.contains(" "))
        print("🔍 [DEBUG] User ID is valid UUID:", userId.matches(of: /^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}$/).count > 0)
        
        do {
            // 1. Verificar si el usuario existe
            let userResponse = try await client.database
                .from("users")
                .select("id, email")
                .eq("id", value: normalizedUserId)
                .execute()
            
            print("📊 [DEBUG] Respuesta de users:", type(of: userResponse.data))
            
            if let userData = userResponse.data as? [[String: Any]], let user = userData.first {
                print("✅ [DEBUG] Usuario encontrado: \(user["email"] as? String ?? "unknown")")
            } else if let userData = userResponse.data as? [String: Any] {
                print("✅ [DEBUG] Usuario encontrado (dict): \(userData["email"] as? String ?? "unknown")")
            } else if let data = userResponse.data as? Data {
                print("📊 [DEBUG] Respuesta es Data con tamaño:", data.count)
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("📊 [DEBUG] Contenido JSON:", jsonString)
                    
                    do {
                        if let jsonArray = try JSONSerialization.jsonObject(with: data) as? [[String: Any]], let user = jsonArray.first {
                            print("✅ [DEBUG] Usuario encontrado (Data parsed): \(user["email"] as? String ?? "unknown")")
                        } else if let jsonDict = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                            print("✅ [DEBUG] Usuario encontrado (Data parsed dict): \(jsonDict["email"] as? String ?? "unknown")")
                        } else {
                            print("❌ [DEBUG] No se pudo parsear el JSON de la respuesta Data")
                        }
                    } catch {
                        print("❌ [DEBUG] Error al parsear JSON de Data:", error)
                    }
                }
            } else {
                print("❌ [DEBUG] Usuario NO encontrado")
                
                // Verificar si hay usuarios con IDs similares
                let similarUsersResponse = try await client.database
                    .from("users")
                    .select("id, email")
                    .execute()
                
                if let allUsersData = similarUsersResponse.data as? [[String: Any]] {
                    print("📊 [DEBUG] Total usuarios en la BD:", allUsersData.count)
                    print("📊 [DEBUG] Últimos 5 usuarios:")
                    for (index, user) in allUsersData.suffix(5).enumerated() {
                        let id = user["id"] as? String ?? "unknown"
                        let email = user["email"] as? String ?? "unknown"
                        print("  \(index + 1). ID: \(id), Email: \(email)")
                    }
                }
                
                return
            }
            
            // 2. Verificar todos los registros en quick_match_players para este usuario
            let playersResponse = try await client.database
                .from("quick_match_players")
                .select("id, match_id, user_id, name")
                .eq("user_id", value: normalizedUserId)
                .execute()
            
            print("📊 [DEBUG] Respuesta de quick_match_players:", type(of: playersResponse.data))
            
            if let playersData = playersResponse.data as? [[String: Any]] {
                print("📊 [DEBUG] Total registros en quick_match_players para este usuario:", playersData.count)
                for player in playersData {
                    let matchId = player["match_id"] as? String ?? "unknown"
                    let name = player["name"] as? String ?? "unknown"
                    print("  - Match ID: \(matchId), Name: \(name)")
                }
            } else {
                print("❌ [DEBUG] No se pudo parsear la respuesta de quick_match_players")
                print("❌ [DEBUG] Tipo de respuesta:", type(of: playersResponse.data))
                
                // Intentar parsear como Data
                if let data = playersResponse.data as? Data {
                    print("❌ [DEBUG] Es Data con tamaño:", data.count)
                    if let jsonString = String(data: data, encoding: .utf8) {
                        print("❌ [DEBUG] Contenido JSON:", jsonString.prefix(200))
                    }
                }
            }
            
            // 3. Verificar si hay partidos completados
            let completedMatchesResponse = try await client.database
                .from("quick_matches")
                .select("id, status, date")
                .eq("status", value: "completed")
                .execute()
            
            if let completedData = completedMatchesResponse.data as? [[String: Any]] {
                print("📊 [DEBUG] Total partidos completados:", completedData.count)
                for match in completedData {
                    let matchId = match["id"] as? String ?? "unknown"
                    let date = match["date"] as? String ?? "unknown"
                    print("  - Match ID: \(matchId), Date: \(date)")
                }
            }
            
            // 4. Verificar el partido específico que se finalizó
            let specificMatchResponse = try await client.database
                .from("quick_matches")
                .select("id, status, date")
                .eq("id", value: "1f66c4f2-c663-4c74-aa07-7ea698a9cffb")
                .execute()
            
            if let specificData = specificMatchResponse.data as? [[String: Any]], let match = specificData.first {
                print("✅ [DEBUG] Partido específico encontrado:")
                print("  - ID: \(match["id"] as? String ?? "unknown")")
                print("  - Status: \(match["status"] as? String ?? "unknown")")
                print("  - Date: \(match["date"] as? String ?? "unknown")")
            } else {
                print("❌ [DEBUG] Partido específico NO encontrado")
            }
            
        } catch {
            print("❌ [ERROR] Error en debugFetchQuickMatchesForUser:", error)
        }
    }

    // Función para verificar el usuario actual autenticado
    func debugCurrentUser() async {
        print("🔍 [DEBUG] Verificando usuario actual autenticado")
        
        if let currentUser = client.auth.currentUser {
            print("✅ [DEBUG] Usuario autenticado encontrado:")
            print("  - ID: \(currentUser.id)")
            print("  - Email: \(currentUser.email ?? "no email")")
            print("  - Created at: \(currentUser.createdAt)")
            print("  - Last sign in: \(currentUser.lastSignInAt ?? Date())")
            
            // Normalizar el ID a minúsculas para la búsqueda
            let normalizedId = currentUser.id.uuidString.lowercased()
            print("🔍 [DEBUG] ID normalizado a minúsculas: \(normalizedId)")
            
            // Verificar si este usuario existe en la tabla users
            do {
                let userResponse = try await client.database
                    .from("users")
                    .select("id, email, quick_matches_played")
                    .eq("id", value: normalizedId)
                    .execute()
                
                print("📊 [DEBUG] Tipo de respuesta de users:", type(of: userResponse.data))
                print("📊 [DEBUG] Contenido de respuesta de users:", userResponse.data)
                
                if let userData = userResponse.data as? [[String: Any]], let user = userData.first {
                    print("✅ [DEBUG] Usuario encontrado en tabla users:")
                    print("  - Email: \(user["email"] as? String ?? "unknown")")
                    print("  - Quick matches played: \(user["quick_matches_played"] as? Int ?? 0)")
                } else if let userData = userResponse.data as? [String: Any] {
                    print("✅ [DEBUG] Usuario encontrado en tabla users (dict):")
                    print("  - Email: \(userData["email"] as? String ?? "unknown")")
                    print("  - Quick matches played: \(userData["quick_matches_played"] as? Int ?? 0)")
                } else if let data = userResponse.data as? Data {
                    print("📊 [DEBUG] Respuesta es Data con tamaño:", data.count)
                    if let jsonString = String(data: data, encoding: .utf8) {
                        print("📊 [DEBUG] Contenido JSON:", jsonString)
                        
                        // Intentar parsear el JSON
                        do {
                            if let jsonArray = try JSONSerialization.jsonObject(with: data) as? [[String: Any]], let user = jsonArray.first {
                                print("✅ [DEBUG] Usuario encontrado en tabla users (Data parsed):")
                                print("  - Email: \(user["email"] as? String ?? "unknown")")
                                print("  - Quick matches played: \(user["quick_matches_played"] as? Int ?? 0)")
                            } else if let jsonDict = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                                print("✅ [DEBUG] Usuario encontrado en tabla users (Data parsed dict):")
                                print("  - Email: \(jsonDict["email"] as? String ?? "unknown")")
                                print("  - Quick matches played: \(jsonDict["quick_matches_played"] as? Int ?? 0)")
                            } else {
                                print("❌ [DEBUG] No se pudo parsear el JSON de la respuesta Data")
                            }
                        } catch {
                            print("❌ [DEBUG] Error al parsear JSON de Data:", error)
                        }
                    } else {
                        print("❌ [DEBUG] No se pudo convertir Data a String")
                    }
                } else {
                    print("❌ [DEBUG] Usuario NO encontrado en tabla users")
                    print("❌ [DEBUG] Tipo de respuesta no reconocido:", type(of: userResponse.data))
                }
            } catch {
                print("❌ [ERROR] Error al verificar usuario en tabla users:", error)
            }
        } else {
            print("❌ [DEBUG] No hay usuario autenticado")
        }
    }
}

// MARK: - Individual Matches
extension SupabaseService {
    func fetchIndividualMatches() async throws -> [IndividualMatch] {
        do {
            let response = try await client.database
                .from("individual_matches")
                .select("*, players:individual_match_players(*), course:golf_courses!course_id(*, golf_course_holes(*), golf_course_tees(*))")
                .execute()
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .custom { decoder in
                let container = try decoder.singleValueContainer()
                let dateString = try container.decode(String.self)
                
                let formatter = DateFormatter()
                let formats = ["yyyy-MM-dd'T'HH:mm:ss.SSSZ", "yyyy-MM-dd'T'HH:mm:ssZ", "yyyy-MM-dd HH:mm:ss"]
                
                for format in formats {
                    formatter.dateFormat = format
                    if let date = formatter.date(from: dateString) {
                        return date
                    }
                }
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Date string does not match any expected format: \(dateString)")
            }
            
            if let dataArray = response.data as? [[String: Any]] {
                let data = try JSONSerialization.data(withJSONObject: dataArray)
                return try decoder.decode([IndividualMatch].self, from: data)
            } else if let data = response.data as? Data {
                return try decoder.decode([IndividualMatch].self, from: data)
            } else {
                throw SupabaseError.dataError
            }
        } catch {
            print("❌ [DatabaseService] Error en fetchIndividualMatches: \(error)")
            throw SupabaseError.dataError
        }
    }
    
    func createIndividualMatch(_ match: IndividualMatch) async throws -> IndividualMatch {
        do {
            print("🔍 [DEBUG] Creando partido individual con ID: \(match.id)")
            
            // Crear diccionario solo con los campos que existen en la tabla
            let matchData: [String: Any] = [
                "id": match.id,
                "course_id": match.courseId ?? "",
                "date": ISO8601DateFormatter().string(from: match.date),
                "status": match.status.rawValue,
                "creator_id": match.creatorId ?? "",
                "created_at": match.createdAt != nil ? ISO8601DateFormatter().string(from: match.createdAt!) : ISO8601DateFormatter().string(from: Date()),
                "updated_at": match.updatedAt != nil ? ISO8601DateFormatter().string(from: match.updatedAt!) : ISO8601DateFormatter().string(from: Date()),
                "scoring_type_id": match.scoringTypeId ?? "",
                "game_mode_id": match.gameModeId ?? "",
                "format": match.format.rawValue,
                "location": match.location ?? "",
                "image_url": match.imageUrl ?? ""
            ]

            print("📝 [DEBUG] Datos a insertar: \(matchData)")

            // Convertir el diccionario a JSON Data
            let jsonData = try JSONSerialization.data(withJSONObject: matchData, options: [])

            // Realizar la inserción usando el método correcto de Supabase
            try await client.from("individual_matches")
                .insert(jsonData)
                .execute()

            print("✅ [DEBUG] Inserción de partido individual exitosa")

            // Verificar que el partido realmente se creó consultando la base de datos
            let fetchedMatch = try await client.from("individual_matches")
                .select()
                .eq("id", value: match.id.uuidString.lowercased())
                .single()
                .execute()
            
            // Decodificar la respuesta manualmente
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let decodedMatch = try decoder.decode(IndividualMatch.self, from: fetchedMatch.data)
            
            print("✅ [DEBUG] Partido individual verificado en DB: \(decodedMatch.id)")
            return decodedMatch
            
        } catch {
            print("❌ [DatabaseService] Error en createIndividualMatch: \(error)")
            
            // Si el error es de JSON y la inserción probablemente fue exitosa,
            // intentamos verificar si el partido se creó en la base de datos.
            if let decodingError = error as? DecodingError {
                print("⚠️ [DatabaseService] Error de decodificación JSON: \(decodingError)")
                print("🔍 [DatabaseService] Intentando verificar si el partido se creó a pesar del error de decodificación...")
                do {
                    let fetchedMatch = try await client.from("individual_matches")
                        .select()
                        .eq("id", value: match.id.uuidString.lowercased())
                        .single()
                        .execute()
                    
                    let decoder = JSONDecoder()
                    decoder.dateDecodingStrategy = .iso8601
                    let decodedMatch = try decoder.decode(IndividualMatch.self, from: fetchedMatch.data)
                    
                    print("✅ [DatabaseService] Partido individual encontrado en DB a pesar del error de decodificación: \(decodedMatch.id)")
                    return decodedMatch
                } catch {
                    print("❌ [DatabaseService] Falló la verificación en DB después del error de decodificación: \(error)")
                    throw error // Re-lanzar el error original si la verificación también falla
                }
            } else if let postgrestError = error as? PostgrestError {
                print("❌ [DatabaseService] Error de Postgrest: \(postgrestError.message ?? "Unknown Postgrest Error")")
                throw error
            } else {
                throw error
            }
        }
    }
    
    func updateIndividualMatchStatus(_ matchId: String, status: IndividualMatch.MatchStatus) async throws {
        do {
            let matchData = ["status": status.rawValue]
            
            let _ = try await client.database
                .from("individual_matches")
                .update(matchData)
                .eq("id", value: matchId)
                .execute()
        } catch {
            throw SupabaseError.dataError
        }
    }
}

// MARK: - Fourball Matches
extension SupabaseService {
    func fetchFourballMatches() async throws -> [FourballMatch] {
        do {
            let response = try await client.database
                .from("fourball_matches")
                .select("*, players:fourball_match_players(*), course:golf_courses!course_id(*, golf_course_holes(*), golf_course_tees(*))")
                .execute()
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .custom { decoder in
                let container = try decoder.singleValueContainer()
                let dateString = try container.decode(String.self)
                
                let formatter = DateFormatter()
                let formats = ["yyyy-MM-dd'T'HH:mm:ss.SSSZ", "yyyy-MM-dd'T'HH:mm:ssZ", "yyyy-MM-dd HH:mm:ss"]
                
                for format in formats {
                    formatter.dateFormat = format
                    if let date = formatter.date(from: dateString) {
                        return date
                    }
                }
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Date string does not match any expected format: \(dateString)")
            }
            
            if let dataArray = response.data as? [[String: Any]] {
                let data = try JSONSerialization.data(withJSONObject: dataArray)
                return try decoder.decode([FourballMatch].self, from: data)
            } else if let data = response.data as? Data {
                return try decoder.decode([FourballMatch].self, from: data)
            } else {
                throw SupabaseError.dataError
            }
        } catch {
            print("❌ [DatabaseService] Error en fetchFourballMatches: \(error)")
            throw SupabaseError.dataError
        }
    }
    
    func createFourballMatch(_ match: FourballMatch) async throws -> FourballMatch {
        do {
            print("🔍 [DEBUG] Creando partido fourball con ID: \(match.id)")
            
            // Crear diccionario solo con los campos que existen en la tabla
            let matchData: [String: Any] = [
                "id": match.id,
                "course_id": match.courseId ?? "",
                "date": ISO8601DateFormatter().string(from: match.date),
                "status": match.status.rawValue,
                "creator_id": match.creatorId ?? "",
                "created_at": match.createdAt != nil ? ISO8601DateFormatter().string(from: match.createdAt!) : ISO8601DateFormatter().string(from: Date()),
                "updated_at": match.updatedAt != nil ? ISO8601DateFormatter().string(from: match.updatedAt!) : ISO8601DateFormatter().string(from: Date()),
                "scoring_type_id": match.scoringTypeId ?? "",
                "format": match.format ?? "fourball",
                "game_mode_id": match.gameModeId ?? "",
                "location": match.location ?? "",
                "image_url": match.imageUrl ?? ""
            ]
            
            print("📝 [DEBUG] Datos a insertar: \(matchData)")
            
            // Convertir a JSON Data
            let jsonData = try JSONSerialization.data(withJSONObject: matchData)
            
            let response = try await client.database
                .from("fourball_matches")
                .insert(jsonData)
                .execute()
            
            print("✅ [DEBUG] Partido fourball creado exitosamente")
            
            if let dataArray = response.data as? [[String: Any]], let first = dataArray.first {
                let data = try JSONSerialization.data(withJSONObject: first)
                return try JSONDecoder().decode(FourballMatch.self, from: data)
            } else if let data = response.data as? Data {
                return try JSONDecoder().decode(FourballMatch.self, from: data)
            } else {
                throw SupabaseError.dataError
            }
        } catch {
            print("❌ [DatabaseService] Error en createFourballMatch: \(error)")
            throw SupabaseError.dataError
        }
    }
    
    func updateFourballMatchStatus(_ matchId: String, status: FourballMatch.MatchStatus) async throws {
        do {
            let matchData = ["status": status.rawValue]
            
            let _ = try await client.database
                .from("fourball_matches")
                .update(matchData)
                .eq("id", value: matchId)
                .execute()
        } catch {
            throw SupabaseError.dataError
        }
    }
}

// MARK: - Foursome Matches
extension SupabaseService {
    func fetchFoursomeMatches() async throws -> [FoursomeMatch] {
        do {
            let response = try await client.database
                .from("foursome_matches")
                .select("*, players:foursome_match_players(*), pairs:foursome_match_pairs(*), course:golf_courses!course_id(*, golf_course_holes(*), golf_course_tees(*))")
                .execute()
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .custom { decoder in
                let container = try decoder.singleValueContainer()
                let dateString = try container.decode(String.self)
                
                let formatter = DateFormatter()
                let formats = ["yyyy-MM-dd'T'HH:mm:ss.SSSZ", "yyyy-MM-dd'T'HH:mm:ssZ", "yyyy-MM-dd HH:mm:ss"]
                
                for format in formats {
                    formatter.dateFormat = format
                    if let date = formatter.date(from: dateString) {
                        return date
                    }
                }
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Date string does not match any expected format: \(dateString)")
            }
            
            if let dataArray = response.data as? [[String: Any]] {
                let data = try JSONSerialization.data(withJSONObject: dataArray)
                return try decoder.decode([FoursomeMatch].self, from: data)
            } else if let data = response.data as? Data {
                return try decoder.decode([FoursomeMatch].self, from: data)
            } else {
                throw SupabaseError.dataError
            }
        } catch {
            print("❌ [DatabaseService] Error en fetchFoursomeMatches: \(error)")
            throw SupabaseError.dataError
        }
    }
    
    func createFoursomeMatch(_ match: FoursomeMatch) async throws -> FoursomeMatch {
        do {
            let response = try await client.database
                .from("foursome_matches")
                .insert(match)
                .execute()
            
            if let dataArray = response.data as? [[String: Any]], let first = dataArray.first {
                let data = try JSONSerialization.data(withJSONObject: first)
                return try JSONDecoder().decode(FoursomeMatch.self, from: data)
            } else if let data = response.data as? Data {
                return try JSONDecoder().decode(FoursomeMatch.self, from: data)
            } else {
                throw SupabaseError.dataError
            }
        } catch {
            print("❌ [DatabaseService] Error en createFoursomeMatch: \(error)")
            throw SupabaseError.dataError
        }
    }
    
    func updateFoursomeMatchStatus(_ matchId: String, status: FoursomeMatch.MatchStatus) async throws {
        do {
            let matchData = ["status": status.rawValue]
            
            let _ = try await client.database
                .from("foursome_matches")
                .update(matchData)
                .eq("id", value: matchId)
                .execute()
        } catch {
            throw SupabaseError.dataError
        }
    }
}

// MARK: - Greensome Matches
extension SupabaseService {
    func fetchGreensomeMatches() async throws -> [GreensomeMatch] {
        do {
            let response = try await client.database
                .from("greensome_matches")
                .select("*, players:greensome_match_players(*), pairs:greensome_match_pairs(*), course:golf_courses!course_id(*, golf_course_holes(*), golf_course_tees(*))")
                .execute()
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .custom { decoder in
                let container = try decoder.singleValueContainer()
                let dateString = try container.decode(String.self)
                
                let formatter = DateFormatter()
                let formats = ["yyyy-MM-dd'T'HH:mm:ss.SSSZ", "yyyy-MM-dd'T'HH:mm:ssZ", "yyyy-MM-dd HH:mm:ss"]
                
                for format in formats {
                    formatter.dateFormat = format
                    if let date = formatter.date(from: dateString) {
                        return date
                    }
                }
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Date string does not match any expected format: \(dateString)")
            }
            
            if let dataArray = response.data as? [[String: Any]] {
                let data = try JSONSerialization.data(withJSONObject: dataArray)
                return try decoder.decode([GreensomeMatch].self, from: data)
            } else if let data = response.data as? Data {
                return try decoder.decode([GreensomeMatch].self, from: data)
            } else {
                throw SupabaseError.dataError
            }
        } catch {
            print("❌ [DatabaseService] Error en fetchGreensomeMatches: \(error)")
            throw SupabaseError.dataError
        }
    }
    
    func createGreensomeMatch(_ match: GreensomeMatch) async throws -> GreensomeMatch {
        do {
            let response = try await client.database
                .from("greensome_matches")
                .insert(match)
                .execute()
            
            if let dataArray = response.data as? [[String: Any]], let first = dataArray.first {
                let data = try JSONSerialization.data(withJSONObject: first)
                return try JSONDecoder().decode(GreensomeMatch.self, from: data)
            } else if let data = response.data as? Data {
                return try JSONDecoder().decode(GreensomeMatch.self, from: data)
            } else {
                throw SupabaseError.dataError
            }
        } catch {
            print("❌ [DatabaseService] Error en createGreensomeMatch: \(error)")
            throw SupabaseError.dataError
        }
    }
    
    func updateGreensomeMatchStatus(_ matchId: String, status: GreensomeMatch.MatchStatus) async throws {
        do {
            let matchData = ["status": status.rawValue]
            
            let _ = try await client.database
                .from("greensome_matches")
                .update(matchData)
                .eq("id", value: matchId)
                .execute()
        } catch {
            throw SupabaseError.dataError
        }
    }
}

// MARK: - Scramble Matches
extension SupabaseService {
    func fetchScrambleMatches() async throws -> [ScrambleMatch] {
        do {
            let response = try await client.database
                .from("scramble_matches")
                .select("*, players:scramble_match_players(*), pairs:scramble_match_pairs(*), course:golf_courses!course_id(*, golf_course_holes(*), golf_course_tees(*))")
                .execute()
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .custom { decoder in
                let container = try decoder.singleValueContainer()
                let dateString = try container.decode(String.self)
                
                let formatter = DateFormatter()
                let formats = ["yyyy-MM-dd'T'HH:mm:ss.SSSZ", "yyyy-MM-dd'T'HH:mm:ssZ", "yyyy-MM-dd HH:mm:ss"]
                
                for format in formats {
                    formatter.dateFormat = format
                    if let date = formatter.date(from: dateString) {
                        return date
                    }
                }
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Date string does not match any expected format: \(dateString)")
            }
            
            if let dataArray = response.data as? [[String: Any]] {
                let data = try JSONSerialization.data(withJSONObject: dataArray)
                return try decoder.decode([ScrambleMatch].self, from: data)
            } else if let data = response.data as? Data {
                return try decoder.decode([ScrambleMatch].self, from: data)
            } else {
                throw SupabaseError.dataError
            }
        } catch {
            print("❌ [DatabaseService] Error en fetchScrambleMatches: \(error)")
            throw SupabaseError.dataError
        }
    }
    
    func createScrambleMatch(_ match: ScrambleMatch) async throws -> ScrambleMatch {
        do {
            let response = try await client.database
                .from("scramble_matches")
                .insert(match)
                .execute()
            
            if let dataArray = response.data as? [[String: Any]], let first = dataArray.first {
                let data = try JSONSerialization.data(withJSONObject: first)
                return try JSONDecoder().decode(ScrambleMatch.self, from: data)
            } else if let data = response.data as? Data {
                return try JSONDecoder().decode(ScrambleMatch.self, from: data)
            } else {
                throw SupabaseError.dataError
            }
        } catch {
            print("❌ [DatabaseService] Error en createScrambleMatch: \(error)")
            throw SupabaseError.dataError
        }
    }
    
    func updateScrambleMatchStatus(_ matchId: String, status: ScrambleMatch.MatchStatus) async throws {
        do {
            let matchData = ["status": status.rawValue]
            
            let _ = try await client.database
                .from("scramble_matches")
                .update(matchData)
                .eq("id", value: matchId)
                .execute()
        } catch {
            throw SupabaseError.dataError
        }
    }
}

// MARK: - Tournaments
extension SupabaseService {
    func fetchTournaments() async throws -> [Tournament] {
        do {
            let response = try await client.database
                .from("tournaments")
                .select()
                .execute()
            
            if let dataArray = response.data as? [[String: Any]] {
                let data = try JSONSerialization.data(withJSONObject: dataArray)
                return try JSONDecoder().decode([Tournament].self, from: data)
            } else if let data = response.data as? Data {
                return try JSONDecoder().decode([Tournament].self, from: data)
            } else {
                print("❌ [ERROR] response.data no es un array ni Data: \(type(of: response.data))")
                throw SupabaseError.dataError
            }
        } catch {
            throw SupabaseError.dataError
        }
    }
    
    func createTournament(_ tournament: Tournament) async throws -> Tournament {
        do {
            let _ = try await client.database
                .from("tournaments")
                .insert(tournament)
                .execute()
            
            return tournament
        } catch {
            throw SupabaseError.dataError
        }
    }
    
    func updateTournamentStatus(id: String, status: Tournament.TournamentStatus) async throws {
        do {
            let tournamentData = ["status": status.rawValue]
            
            let _ = try await client.database
                .from("tournaments")
                .update(tournamentData)
                .eq("id", value: id)
                .execute()
        } catch {
            throw SupabaseError.dataError
        }
    }
}

// MARK: - Perfil: Historial de torneos y partidos de usuario
extension SupabaseService {
    // Obtener torneos en los que ha participado el usuario
    func fetchTournamentsForUser(userId: String) async throws -> [Tournament] {
        let normalizedUserId = userId.lowercased()
        print("🔍 [DEBUG] fetchTournamentsForUser para userId:", userId)
        print("🔍 [DEBUG] fetchTournamentsForUser para userId normalizado:", normalizedUserId)
        
        let response = try await client.database
            .from("tournaments")
            .select("*, participants:tournament_participants(*)")
            .execute()
        
        let tournaments: [Tournament]
        if let dataArray = response.data as? [[String: Any]] {
            let data = try JSONSerialization.data(withJSONObject: dataArray)
            tournaments = try JSONDecoder().decode([Tournament].self, from: data)
        } else if let data = response.data as? Data {
            tournaments = try JSONDecoder().decode([Tournament].self, from: data)
        } else {
            throw SupabaseError.dataError
        }
        // Filtrar solo los torneos donde el usuario es participante
        return tournaments.filter { t in
            let participants = (t as? [String: Any])?["participants"] as? [[String: Any]] ?? []
            return participants.contains { $0["user_id"] as? String == normalizedUserId }
        }
    }
}

extension SupabaseService {
    var currentUserId: String? {
        client.auth.currentUser?.id.uuidString
    }
    
    // MARK: - User Search
    
    func searchUsers(query: String) async throws -> [AppUser] {
        do {
            print("🔍 [DEBUG] Buscando usuarios con query: '\(query)'")
            
            let response = try await client.database
                .from("users")
                .select()
                .or("name.ilike.%\(query)%,email.ilike.%\(query)%")
                .limit(20)
                .execute()
            
            print("📊 [DEBUG] Respuesta de searchUsers recibida")
            print("  - Tipo de respuesta: \(type(of: response.data))")
            
            let decoder = createDateDecoder()
            
            if let dataArray = response.data as? [[String: Any]] {
                print("📊 [DEBUG] Respuesta es array con \(dataArray.count) elementos")
                let data = try JSONSerialization.data(withJSONObject: dataArray)
                let users = try decoder.decode([AppUser].self, from: data)
                print("✅ [DEBUG] Usuarios encontrados: \(users.count)")
                return users
            } else if let data = response.data as? Data {
                print("📊 [DEBUG] Respuesta es Data con tamaño: \(data.count)")
                let users = try decoder.decode([AppUser].self, from: data)
                print("✅ [DEBUG] Usuarios encontrados: \(users.count)")
                return users
            } else {
                print("❌ [DEBUG] Tipo de respuesta no reconocido: \(type(of: response.data))")
                throw SupabaseError.dataError
            }
        } catch {
            print("❌ [DatabaseService] Error en searchUsers: \(error)")
            // En lugar de lanzar el error, retornar una lista vacía
            print("⚠️ [DatabaseService] Retornando lista vacía debido al error")
            return []
        }
    }
    
    // Método de prueba para verificar la estructura de la tabla
    func testIndividualMatchesTable() async {
        do {
            print("🔍 [DEBUG] Probando acceso a tabla individual_matches...")
            
            // 1. Intentar hacer un SELECT simple
            let _ = try await client.from("individual_matches")
                .select("id")
                .limit(1)
                .execute()
            
            print("✅ [DEBUG] SELECT exitoso - tabla existe y es accesible")
            
            // 2. Verificar la estructura de la tabla
            let _ = try await client.from("individual_matches")
                .select()
                .limit(0)
                .execute()
            
            print("✅ [DEBUG] Estructura de tabla verificada")
            
            // 3. Intentar una inserción mínima
            let testData: [String: Any] = [
                "id": UUID().uuidString.lowercased(),
                "course_id": "test-course-id",
                "date": ISO8601DateFormatter().string(from: Date()),
                "status": "pending",
                "creator_id": "test-creator-id",
                "created_at": ISO8601DateFormatter().string(from: Date()),
                "updated_at": ISO8601DateFormatter().string(from: Date()),
                "scoring_type_id": "test-scoring-id",
                "game_mode_id": "test-game-mode-id",
                "format": "individual",
                "location": "test-location",
                "image_url": ""
            ]
            
            print("📝 [DEBUG] Datos de prueba: \(testData)")
            
            // Convertir el diccionario a JSON Data
            let jsonData = try JSONSerialization.data(withJSONObject: testData, options: [])
            
            // Intentar la inserción sin procesar la respuesta
            try await client.from("individual_matches")
                .insert(jsonData)
                .execute()
            
            print("✅ [DEBUG] Inserción de prueba exitosa")
            
            // Limpiar el registro de prueba
            try await client.from("individual_matches")
                .delete()
                .eq("id", value: testData["id"] as! String)
                .execute()
            
            print("✅ [DEBUG] Registro de prueba eliminado")
            
        } catch {
            print("❌ [DEBUG] Error en prueba de tabla: \(error)")
        }
    }
}

