import Foundation
import SwiftUI

struct HandicapCalculator {
    /// Calcula el Hándicap de Juego (HCJ) de un jugador al 100%.
    /// Este es el cálculo base antes de aplicar cualquier ajuste por modalidad.
    static func calculateHCJ(for player: QuickMatch.Player, course: GolfCourse, mode: GameMode? = nil) -> Int {
        // Normaliza el género del jugador a inglés para la búsqueda de tees
        let playerGender: String? = {
            let g = player.gender.lowercased()
            if g == "masculino" { return "male" }
            if g == "femenino" { return "female" }
            return g
        }()
        
        guard let teeColor = player.teeColor?.lowercased() else {
            return Int(round(player.handicap))
        }

        // Busca el tee correspondiente, primero por color y género, luego solo por color.
        let tee = course.tees?.first(where: { t in
            t.color.lowercased() == teeColor && (t.gender?.lowercased() == playerGender)
        }) ?? course.tees?.first(where: { $0.color.lowercased() == teeColor })
        
        guard let teeUnwrapped = tee else {
            // Si no se encuentra el tee, devuelve el handicap exacto redondeado.
            return Int(round(player.handicap))
        }
        
        // Fórmula oficial del Hándicap de Juego
        let par = course.holes?.reduce(0) { $0 + $1.par } ?? 72
        let hcjBase = player.handicap * (teeUnwrapped.slope / 113.0) + (teeUnwrapped.rating - Double(par))
        
        return Int(round(hcjBase))
    }
    // Puedes añadir aquí más métodos para otras modalidades si lo necesitas
} 