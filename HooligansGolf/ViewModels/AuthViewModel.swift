//
//  AuthViewModel.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import Foundation
import SwiftUI
import Supabase

@MainActor
class AuthViewModel: ObservableObject {
    @Published var currentUser: AppUser?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var error: Error?
    @Published var errorMessage: String?
    
    private let supabaseService = SupabaseService.shared
    
    // Simulación de usuario para pruebas
    init() {
        #if DEBUG
        // Solo en modo debug y para facilitar el desarrollo
        // Comentamos la creación automática del usuario de prueba
        // self.currentUser = AppUser(
        //     id: "00000000-0000-0000-0000-000000000000", // UUID válido para pruebas
        //     email: "usuario@ejemplo.com",
        //     name: "Usuario Test",
        //     handicap: 15.5,
        //     gender: "male"
        // )
        #endif
    }
    
    func signIn(email: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil
        do {
            let user = try await supabaseService.signIn(email: email, password: password)
            let appUser = try await supabaseService.fetchUser(id: user.id.uuidString)
            currentUser = appUser
            isAuthenticated = true
        } catch {
            self.error = error
            self.errorMessage = error.localizedDescription
            throw error
        }
    }
    
    func signUp(email: String, password: String, name: String) async throws {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil
        do {
            let userData: [String: Any] = [
                "name": name,
                "email": email
            ]
            let user = try await supabaseService.signUp(email: email, password: password, data: userData)
            currentUser = user
            isAuthenticated = true
        } catch {
            self.error = error
            self.errorMessage = error.localizedDescription
            throw error
        }
    }
    
    func signOut() async throws {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil
        do {
            try await supabaseService.signOut()
            currentUser = nil
            isAuthenticated = false
        } catch {
            self.error = error
            self.errorMessage = error.localizedDescription
            throw error
        }
    }
    
    func updateProfile(name: String, handicap: Double?, location: String?, gender: Gender?) async throws {
        guard var user = currentUser else { return }
        
        // Crear un nuevo usuario con los valores actualizados
        let updatedUser = AppUser(
            id: user.id,
            email: user.email,
            name: name,
            handicap: handicap,
            location: location,
            profileImageUrl: user.profileImageUrl,
            gender: gender?.rawValue, // Convertir Gender a String
            tournamentsPlayed: user.tournamentsPlayed,
            quickMatchesPlayed: user.quickMatchesPlayed,
            achievements: user.achievements,
            phone: user.phone
        )
        
        try await supabaseService.updateUserProfile(updatedUser)
        currentUser = updatedUser
    }
    
    func uploadProfileImage(_ image: UIImage) async throws {
        print("🔍 [AuthViewModel] Iniciando subida de imagen de perfil")
        guard let user = currentUser else {
            print("❌ [AuthViewModel] No hay usuario actual")
            throw SupabaseError.dataError
        }
        
        print("🔍 [AuthViewModel] Usuario actual: \(user.id)")
        
        if let imageData = image.jpegData(compressionQuality: 0.8) {
            print("✅ [AuthViewModel] Imagen comprimida: \(imageData.count) bytes")
            
            do {
                let imageUrl = try await supabaseService.uploadProfileImage(userId: user.id.uuidString, imageData: imageData)
                print("✅ [AuthViewModel] Imagen subida exitosamente: \(imageUrl)")
                
                // Crear un nuevo usuario con la URL de la imagen actualizada
                let updatedUser = AppUser(
                    id: user.id,
                    email: user.email,
                    name: user.name,
                    handicap: user.handicap,
                    location: user.location,
                    profileImageUrl: imageUrl,
                    gender: user.gender,
                    tournamentsPlayed: user.tournamentsPlayed,
                    quickMatchesPlayed: user.quickMatchesPlayed,
                    achievements: user.achievements,
                    phone: user.phone
                )
                
                print("🔍 [AuthViewModel] Actualizando perfil con nueva URL de imagen")
                try await supabaseService.updateUserProfile(updatedUser)
                currentUser = updatedUser
                print("✅ [AuthViewModel] Perfil actualizado exitosamente")
                
            } catch {
                print("❌ [AuthViewModel] Error en uploadProfileImage: \(error)")
                print("❌ [AuthViewModel] Error details: \(error.localizedDescription)")
                throw error
            }
        } else {
            print("❌ [AuthViewModel] No se pudo comprimir la imagen")
            throw SupabaseError.storageError("No se pudo comprimir la imagen")
        }
    }
} 