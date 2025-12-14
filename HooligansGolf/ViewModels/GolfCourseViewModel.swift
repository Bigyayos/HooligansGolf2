//
//  GolfCourseViewModel.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import Foundation
import SwiftUI
import CoreLocation

class GolfCourseViewModel: ObservableObject {
    @Published var golfCourses: [GolfCourse] = []
    @Published var filteredCourses: [GolfCourse] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedCourse: GolfCourse?
    
    private let supabaseService = SupabaseService.shared
    
    init() {
        // Inicialización
        // La carga inicial se hace en el onAppear de la vista
    }
    
    func updateFilteredCourses() {
        filteredCourses = filterCourses(searchText: searchText, courses: golfCourses)
    }
    
    @MainActor
    func fetchGolfCourses() async {
        isLoading = true
        errorMessage = nil
        do {
            let courses = try await supabaseService.getGolfCourses()
            self.golfCourses = courses
            updateFilteredCourses()
        } catch {
            self.errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func selectCourse(_ course: GolfCourse) {
        self.selectedCourse = course
    }
    
    func findNearbyCourses(location: CLLocation, radiusInKm: Double = 25.0) -> [GolfCourse] {
        // Filtrar cursos cercanos usando latitude y longitude
        return golfCourses.filter { course in
            guard let lat = course.latitude, let lon = course.longitude else { return false }
            let courseLocation = CLLocation(latitude: lat, longitude: lon)
            let distance = location.distance(from: courseLocation) / 1000 // Convertir a kilómetros
            return distance <= radiusInKm
        }
    }
    
    private func filterCourses(searchText: String, courses: [GolfCourse]) -> [GolfCourse] {
        if searchText.isEmpty {
            return courses
        } else {
            return courses.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.location.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
} 