//
//  Constants.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import SwiftUI

struct AppColors {
    static let primary = Color(hex: "2D5A27") // Verde Golf Profundo
    static let secondary = Color(hex: "C4A484") // Beige trampa de arena
    static let accent = Color(hex: "8B9F69") // Fairway Green
    static let background = Color(hex: "F8F9F6") // Hierba clara
    static let text = Color(hex: "2C3B2A") // Texto Verde Oscuro
    static let success = Color(hex: "4A7B3B") // Verde Birdie
    static let error = Color(hex: "B54B44") // Bogey Red
}

struct AppFonts {
    static let interRegular = "Inter-Regular"
    static let interMedium = "Inter-Medium"
    static let interBold = "Inter-Bold"
    static let poppinsSemiBold = "Poppins-SemiBold"
    static let poppinsBold = "Poppins-Bold"
}

// Extensión para convertir HEX a Color
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
} 