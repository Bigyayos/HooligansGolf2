//
//  NotificationService.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import Foundation
import UserNotifications
import SwiftUI

@MainActor
class NotificationService: ObservableObject {
    static let shared = NotificationService()
    
    @Published var isAuthorized = false
    @Published var notificationsEnabled = true
    @Published var errorMessage: String?
    
    private let supabaseService = SupabaseService.shared
    
    private init() {
        checkAuthorizationStatus()
    }
    
    // MARK: - Public Methods
    
    func requestPermission() async {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound, .provisional]
            )
            
            await MainActor.run {
                self.isAuthorized = granted
                if granted {
                    self.registerForRemoteNotifications()
                }
            }
        } catch {
            await MainActor.run {
                self.errorMessage = "Error al solicitar permisos: \(error.localizedDescription)"
            }
        }
    }
    
    func scheduleMatchReminder(matchId: String, matchName: String, date: Date, courseName: String) {
        let content = UNMutableNotificationContent()
        content.title = "Recordatorio de Partido"
        content.body = "Tu partido '\(matchName)' en \(courseName) comienza en 1 hora"
        content.sound = .default
        content.categoryIdentifier = "MATCH_REMINDER"
        
        // Programar para 1 hora antes del partido
        let reminderDate = date.addingTimeInterval(-3600)
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate),
            repeats: false
        )
        
        let request = UNNotificationRequest(
            identifier: "match_reminder_\(matchId)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error al programar recordatorio: \(error)")
            }
        }
    }
    
    func scheduleScoreUpdate(matchId: String, playerName: String, holeNumber: Int, score: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Actualización de Puntuación"
        content.body = "\(playerName) ha marcado \(score) golpes en el hoyo \(holeNumber)"
        content.sound = .default
        content.categoryIdentifier = "SCORE_UPDATE"
        
        let request = UNNotificationRequest(
            identifier: "score_update_\(matchId)_\(holeNumber)_\(Date().timeIntervalSince1970)",
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error al programar notificación de puntuación: \(error)")
            }
        }
    }
    
    func scheduleMatchStart(matchId: String, matchName: String, courseName: String) {
        let content = UNMutableNotificationContent()
        content.title = "¡El Partido Comienza!"
        content.body = "Tu partido '\(matchName)' en \(courseName) está a punto de comenzar"
        content.sound = .default
        content.categoryIdentifier = "MATCH_START"
        
        let request = UNNotificationRequest(
            identifier: "match_start_\(matchId)",
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error al programar notificación de inicio: \(error)")
            }
        }
    }
    
    func scheduleMatchComplete(matchId: String, matchName: String, winnerName: String?) {
        let content = UNMutableNotificationContent()
        content.title = "Partido Completado"
        
        if let winner = winnerName {
            content.body = "¡\(winner) ha ganado el partido '\(matchName)'!"
        } else {
            content.body = "El partido '\(matchName)' ha sido completado"
        }
        
        content.sound = .default
        content.categoryIdentifier = "MATCH_COMPLETE"
        
        let request = UNNotificationRequest(
            identifier: "match_complete_\(matchId)",
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error al programar notificación de finalización: \(error)")
            }
        }
    }
    
    func scheduleTournamentReminder(tournamentId: String, tournamentName: String, date: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Recordatorio de Torneo"
        content.body = "El torneo '\(tournamentName)' comienza en 2 horas"
        content.sound = .default
        content.categoryIdentifier = "TOURNAMENT_REMINDER"
        
        // Programar para 2 horas antes del torneo
        let reminderDate = date.addingTimeInterval(-7200)
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate),
            repeats: false
        )
        
        let request = UNNotificationRequest(
            identifier: "tournament_reminder_\(tournamentId)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error al programar recordatorio de torneo: \(error)")
            }
        }
    }
    
    func cancelMatchNotifications(matchId: String) {
        let identifiers = [
            "match_reminder_\(matchId)",
            "match_start_\(matchId)",
            "match_complete_\(matchId)"
        ]
        
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    func getPendingNotifications() async -> [UNNotificationRequest] {
        return await UNUserNotificationCenter.current().pendingNotificationRequests()
    }
    
    // MARK: - Private Methods
    
    private func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    private func registerForRemoteNotifications() {
        DispatchQueue.main.async {
            UIApplication.shared.registerForRemoteNotifications()
        }
    }
    
    private func setupNotificationCategories() {
        let matchReminderCategory = UNNotificationCategory(
            identifier: "MATCH_REMINDER",
            actions: [
                UNNotificationAction(
                    identifier: "VIEW_MATCH",
                    title: "Ver Partido",
                    options: [.foreground]
                ),
                UNNotificationAction(
                    identifier: "SNOOZE",
                    title: "Recordar en 15 min",
                    options: []
                )
            ],
            intentIdentifiers: [],
            options: []
        )
        
        let scoreUpdateCategory = UNNotificationCategory(
            identifier: "SCORE_UPDATE",
            actions: [
                UNNotificationAction(
                    identifier: "VIEW_SCORE",
                    title: "Ver Puntuación",
                    options: [.foreground]
                )
            ],
            intentIdentifiers: [],
            options: []
        )
        
        let matchStartCategory = UNNotificationCategory(
            identifier: "MATCH_START",
            actions: [
                UNNotificationAction(
                    identifier: "JOIN_MATCH",
                    title: "Unirse",
                    options: [.foreground]
                )
            ],
            intentIdentifiers: [],
            options: []
        )
        
        let matchCompleteCategory = UNNotificationCategory(
            identifier: "MATCH_COMPLETE",
            actions: [
                UNNotificationAction(
                    identifier: "VIEW_RESULTS",
                    title: "Ver Resultados",
                    options: [.foreground]
                )
            ],
            intentIdentifiers: [],
            options: []
        )
        
        let tournamentReminderCategory = UNNotificationCategory(
            identifier: "TOURNAMENT_REMINDER",
            actions: [
                UNNotificationAction(
                    identifier: "VIEW_TOURNAMENT",
                    title: "Ver Torneo",
                    options: [.foreground]
                )
            ],
            intentIdentifiers: [],
            options: []
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([
            matchReminderCategory,
            scoreUpdateCategory,
            matchStartCategory,
            matchCompleteCategory,
            tournamentReminderCategory
        ])
    }
}

// MARK: - Notification Manager for App Delegate

class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()
    
    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    // MARK: - UNUserNotificationCenterDelegate
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Mostrar notificación incluso si la app está en primer plano
        completionHandler([.banner, .sound, .badge])
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let identifier = response.actionIdentifier
        let notification = response.notification
        
        switch identifier {
        case "VIEW_MATCH":
            handleViewMatch(notification: notification)
        case "VIEW_SCORE":
            handleViewScore(notification: notification)
        case "JOIN_MATCH":
            handleJoinMatch(notification: notification)
        case "VIEW_RESULTS":
            handleViewResults(notification: notification)
        case "VIEW_TOURNAMENT":
            handleViewTournament(notification: notification)
        case "SNOOZE":
            handleSnooze(notification: notification)
        default:
            break
        }
        
        completionHandler()
    }
    
    // MARK: - Action Handlers
    
    private func handleViewMatch(notification: UNNotification) {
        // Navegar a la vista del partido
        // Esto se implementaría con NavigationStack o similar
    }
    
    private func handleViewScore(notification: UNNotification) {
        // Navegar a la vista de puntuación
    }
    
    private func handleJoinMatch(notification: UNNotification) {
        // Unirse al partido en tiempo real
    }
    
    private func handleViewResults(notification: UNNotification) {
        // Navegar a los resultados del partido
    }
    
    private func handleViewTournament(notification: UNNotification) {
        // Navegar al torneo
    }
    
    private func handleSnooze(notification: UNNotification) {
        // Reprogramar la notificación para 15 minutos después
        let content = notification.request.content
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 900, repeats: false) // 15 minutos
        
        let request = UNNotificationRequest(
            identifier: notification.request.identifier + "_snooze",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error al reprogramar notificación: \(error)")
            }
        }
    }
}

 