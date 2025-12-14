//
//  AppEnvironment.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import Foundation

// Enumeración para los diferentes entornos de la aplicación
enum AppEnvironment {
    case development
    case staging
    case production
    
    // Entorno actual - cambiar según sea necesario
    // En un proyecto real, esto podría determinarse en base a configuraciones de compilación
    static let current: AppEnvironment = {
        #if DEBUG
        return .development
        #else
        return .production
        #endif
    }()
    
    // Determina si se debe usar el cliente real de Supabase o la simulación
    var useRealSupabase: Bool {
        switch self {
        case .development:
            // Durante el desarrollo, puedes optar por usar la simulación
            // Cambia a true cuando quieras probar con Supabase real
            return true
        case .staging, .production:
            // En staging y producción, siempre usamos Supabase real
            return true
        }
    }
    
    // Configuración de Supabase según el entorno
    var supabaseConfig: (url: String, key: String) {
        switch self {
        case .development:
            return (SupabaseConfig.apiURL, SupabaseConfig.apiKey)
        case .staging:
            // Configuración para un entorno de staging (si es diferente)
            return (SupabaseConfig.apiURL, SupabaseConfig.apiKey)
        case .production:
            // Configuración para producción (podría ser un proyecto Supabase diferente)
            return (SupabaseConfig.apiURL, SupabaseConfig.apiKey)
        }
    }
    
    // Información sobre el entorno actual para diagnóstico
    var description: String {
        switch self {
        case .development:
            return "Desarrollo"
        case .staging:
            return "Pruebas"
        case .production:
            return "Producción"
        }
    }
    
    // Determina si se deben mostrar herramientas de depuración
    var showDebugTools: Bool {
        switch self {
        case .development, .staging:
            return true
        case .production:
            return false
        }
    }
    
    // Determina el comportamiento del registro (logging)
    var logLevel: LogLevel {
        switch self {
        case .development:
            return .verbose
        case .staging:
            return .info
        case .production:
            return .error
        }
    }
}

// Niveles de registro para la aplicación
enum LogLevel: Int {
    case verbose = 0
    case debug = 1
    case info = 2
    case warning = 3
    case error = 4
    
    // Determina si un mensaje de cierto nivel debe ser registrado
    func shouldLog(level: LogLevel) -> Bool {
        return level.rawValue >= self.rawValue
    }
} 