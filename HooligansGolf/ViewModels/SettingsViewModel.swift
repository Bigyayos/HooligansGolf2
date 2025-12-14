//
//  SettingsViewModel.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import SwiftUI
import UIKit
import UserNotifications

class SettingsViewModel: ObservableObject {
    // MARK: - Propiedades publicadas
    @AppStorage("isDarkMode") var isDarkMode: Bool = false {
        didSet {
            applyDarkMode()
        }
    }
    
    @AppStorage("appLanguage") var appLanguage: String = "es" {
        didSet {
            applyLanguage()
        }
    }
    
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true {
        didSet {
            updateNotificationSettings()
        }
    }
    
    @AppStorage("measurementUnit") var measurementUnit: String = "meters" {
        didSet {
            updateMeasurementUnit()
        }
    }
    
    // MARK: - Notificaciones específicas
    @AppStorage("notifyTournaments") var notifyTournaments: Bool = true
    @AppStorage("notifyMatches") var notifyMatches: Bool = true
    @AppStorage("notifyResults") var notifyResults: Bool = true
    
    // MARK: - Métodos privados
    private func applyDarkMode() {
        // Aplicar el modo oscuro/claro
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            windowScene.windows.forEach { window in
                window.overrideUserInterfaceStyle = isDarkMode ? .dark : .light
            }
        }
    }
    
    private func applyLanguage() {
        // Cambiar el idioma de la aplicación
        UserDefaults.standard.set([appLanguage], forKey: "AppleLanguages")
        UserDefaults.standard.synchronize()
    }
    
    private func updateNotificationSettings() {
        if notificationsEnabled {
            requestNotificationPermission()
        } else {
            // Desactivar todas las notificaciones
            UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        }
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                self.notificationsEnabled = granted
                if !granted {
                    // Si el usuario no dio permiso, actualizar el estado
                    self.notifyTournaments = false
                    self.notifyMatches = false
                    self.notifyResults = false
                }
            }
        }
    }
    
    private func updateMeasurementUnit() {
        // Este cambio se refleja automáticamente en la UI a través de @AppStorage
        NotificationCenter.default.post(name: NSNotification.Name("MeasurementUnitChanged"), object: nil)
    }
    
    // MARK: - Métodos públicos
    func initialize() {
        // Aplicar configuraciones al inicio
        applyDarkMode()
        if notificationsEnabled {
            requestNotificationPermission()
        }
    }
} 