import Foundation

/// Enumeración de errores específicos de API para centralizar el manejo de errores
enum APIError: Error, LocalizedError {
    case invalidURL
    case networkError(underlyingError: Error)
    case responseError(statusCode: Int)
    case decodingError(underlyingError: Error)
    case encodingError(underlyingError: Error)
    case authenticationError
    case serverError(message: String)
    case unknownError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "La URL proporcionada no es válida."
        case .networkError(let error):
            return "Error de red: \(error.localizedDescription)"
        case .responseError(let statusCode):
            return "Error en la respuesta del servidor (código \(statusCode))."
        case .decodingError(let error):
            return "No se pudieron procesar los datos: \(error.localizedDescription)"
        case .encodingError(let error):
            return "No se pudieron codificar los datos: \(error.localizedDescription)"
        case .authenticationError:
            return "No estás autenticado. Por favor, inicia sesión nuevamente."
        case .serverError(let message):
            return "Error del servidor: \(message)"
        case .unknownError:
            return "Se ha producido un error desconocido."
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .networkError:
            return "Comprueba tu conexión a Internet e inténtalo de nuevo."
        case .authenticationError:
            return "Inicia sesión nuevamente para continuar."
        default:
            return "Inténtalo de nuevo más tarde o contacta con soporte."
        }
    }
}
