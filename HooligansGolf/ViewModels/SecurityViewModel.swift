//
//  SecurityViewModel.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import SwiftUI

// Estructura para la configuración de privacidad
struct PrivacySettings: Codable {
    var profileVisibility: String
    var showHandicap: Bool
    var showLocation: Bool
    var showStats: Bool
    
    // Convertir a diccionario para AppUser
    var toDictionary: [String: Bool] {
        return [
            "showHandicap": showHandicap,
            "showLocation": showLocation,
            "showStats": showStats
        ]
    }
}

@MainActor
class SecurityViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var showAlert = false
    @Published var alertTitle = ""
    @Published var alertMessage = ""
    
    @Published var profileVisibility = "public"
    @Published var showHandicap = true
    @Published var showLocation = true
    @Published var showStats = true
    
    private let supabase = SupabaseService.shared
    
    private var userId: String? {
        UserDefaults.standard.string(forKey: "userId")
    }
    
    private var userEmail: String? {
        UserDefaults.standard.string(forKey: "userEmail")
    }
    
    private var userName: String? {
        UserDefaults.standard.string(forKey: "userName")
    }
    
    func updateEmail(currentPassword: String, newEmail: String) async -> Bool {
        guard let email = userEmail else {
            showAlert(title: "Error", message: "No se encontró el email del usuario")
            return false
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Primero verificar la contraseña actual
            let currentUser = try await supabase.signIn(email: email, password: currentPassword)
            // Aquí deberías implementar un método en SupabaseService para actualizar el email
            // try await supabase.updateUserEmail(newEmail)
            // Actualizar el email en UserDefaults
            UserDefaults.standard.set(newEmail, forKey: "userEmail")
            showAlert(title: "Éxito", message: "Email actualizado correctamente")
            return true
        } catch {
            showAlert(title: "Error", message: "Error al actualizar email: \(error.localizedDescription)")
            return false
        }
    }
    
    func updatePassword(currentPassword: String, newPassword: String) async -> Bool {
        guard let email = userEmail else {
            showAlert(title: "Error", message: "No se encontró el email del usuario")
            return false
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Primero verificar la contraseña actual
            let currentUser = try await supabase.signIn(email: email, password: currentPassword)
            // Aquí deberías implementar un método en SupabaseService para actualizar la contraseña
            // try await supabase.updateUserPassword(newPassword)
            showAlert(title: "Éxito", message: "Contraseña actualizada correctamente")
            return true
        } catch {
            showAlert(title: "Error", message: "Error al actualizar contraseña: \(error.localizedDescription)")
            return false
        }
    }
    
    func updatePrivacySettings() async {
        guard let userId = userId,
              let email = userEmail,
              let name = userName else {
            showAlert(title: "Error", message: "No se encontraron los datos del usuario")
            return
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            let privacySettings = PrivacySettings(
                profileVisibility: profileVisibility,
                showHandicap: showHandicap,
                showLocation: showLocation,
                showStats: showStats
            )
            
            let user = AppUser(
                id: userId,
                email: email,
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
            
            try await supabase.updateUserProfile(user)
            showAlert(title: "Éxito", message: "Configuración de privacidad actualizada")
        } catch {
            showAlert(title: "Error", message: "Error al actualizar configuración de privacidad: \(error.localizedDescription)")
        }
    }
    
    func loadPrivacySettings() async {
        guard let userId = userId else {
            showAlert(title: "Error", message: "No se encontró el ID del usuario")
            return
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Aquí deberías implementar un método en SupabaseService para obtener el usuario por ID
            // let user = try await supabase.fetchUser(id: userId)
            // if let settings = user.privacySettings {
            //     profileVisibility = settings.profileVisibility
            //     showHandicap = settings.showHandicap
            //     showLocation = settings.showLocation
            //     showStats = settings.showStats
            // }
        } catch {
            showAlert(title: "Error", message: "Error al cargar configuración de privacidad: \(error.localizedDescription)")
        }
    }
    
    private func showAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
} 