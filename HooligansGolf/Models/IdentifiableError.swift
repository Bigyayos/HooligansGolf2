//
//  IdentifiableError.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import Foundation

// Objeto para manejar errores identificables
struct IdentifiableError: Identifiable {
    let id = UUID()
    let error: Error
    
    var localizedDescription: String {
        error.localizedDescription
    }
} 