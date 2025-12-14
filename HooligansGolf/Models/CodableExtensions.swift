//
//  CodableExtensions.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import Foundation
import Supabase

// Extensiones para ayudar en la conversión de modelos entre Swift y PostgreSQL

// Extensión para manejar arrays de enteros en PostgreSQL
extension Array where Element == Int {
    // Convierte un array de PostgreSQL a un array de Swift
    static func fromPostgresArray(_ value: Any?) -> [Int]? {
        guard let stringValue = value as? String else { return nil }
        
        // Formato PostgreSQL: {1,2,3}
        let trimmed = stringValue.trimmingCharacters(in: CharacterSet(charactersIn: "{}"))
        if trimmed.isEmpty { return [] }
        
        return trimmed.split(separator: ",")
            .compactMap { Int(String($0).trimmingCharacters(in: .whitespaces)) }
    }
    
    // Convierte un array de Swift a un formato compatible con PostgreSQL
    func toPostgresArray() -> String {
        return "{\(self.map { String($0) }.joined(separator: ","))}"
    }
}

// Extensión para manejar enums codificables
extension RawRepresentable where RawValue == String, Self: Codable {
    // Convierte un valor de base de datos a un enum
    static func fromDatabase(_ value: String?) -> Self? {
        guard let value = value else { return nil }
        return Self(rawValue: value)
    }
    
    // Convierte un enum a un valor para la base de datos
    func toDatabase() -> String {
        return self.rawValue
    }
}

// Extensión para manejar arrays de objetos anidados
extension Array where Element: Codable {
    // Convierte un array de objetos JSON a un array de objetos Swift
    static func fromJSON(_ value: Any?) -> [Element]? {
        guard let jsonArray = value as? [[String: Any]] else { return nil }
        
        do {
            let data = try JSONSerialization.data(withJSONObject: jsonArray)
            return try JSONDecoder().decode([Element].self, from: data)
        } catch {
            return nil
        }
    }
    
    // Convierte un array de objetos Swift a JSON
    func toJSON() -> [[String: Any]]? {
        do {
            let data = try JSONEncoder().encode(self)
            if let jsonArray = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                return jsonArray
            }
            return nil
        } catch {
            return nil
        }
    }
}

// Extensión para manejar fechas
extension Date {
    // Convierte una fecha de PostgreSQL (ISO 8601) a una fecha Swift
    static func fromPostgresTimestamp(_ value: String?) -> Date? {
        guard let value = value else { return nil }
        
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: value)
    }
    
    // Convierte una fecha Swift a un formato compatible con PostgreSQL
    func toPostgresTimestamp() -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.string(from: self)
    }
}

// Extensión para manejar JSON genérico
extension Dictionary where Key == String, Value == Any {
    // Convierte un diccionario a formato JSONB para PostgreSQL
    func toJSONB() -> String? {
        do {
            let data = try JSONSerialization.data(withJSONObject: self)
            return String(data: data, encoding: .utf8)
        } catch {
            return nil
        }
    }
}

// Extensión para PostgrestResponse para facilitar la decodificación
extension PostgrestResponse {
    // Decodifica una respuesta a un array del tipo especificado
    func decoded<T: Decodable>() throws -> [T] {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        do {
            // Convertimos los datos a formato JSON y luego los decodificamos
            let jsonData = try JSONSerialization.data(withJSONObject: self.data)
            return try decoder.decode([T].self, from: jsonData)
        } catch {
            throw error
        }
    }
} 