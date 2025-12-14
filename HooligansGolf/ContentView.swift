//
//  ContentView.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showAuth = false
    
    var body: some View {
        if authViewModel.isAuthenticated {
            MainTabView()
        } else if showAuth {
            AuthView()
        } else {
            ZStack {
                // Fondo
                LinearGradient(
                    gradient: Gradient(colors: [Color(hex: "2D5A27").opacity(0.8), Color(hex: "8B9F69").opacity(0.9)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                // Contenido
                VStack(spacing: 30) {
                    Spacer()
                    
                    // Logo
                    VStack(spacing: 15) {
                        Image("Logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 120)
                            .shadow(radius: 5)
                        
                        Text("Tu compañero perfecto para el golf")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                    
                    // Características
                    VStack(spacing: 20) {
                        FeatureRow(icon: "trophy", title: "Torneos", description: "Crea y participa en torneos con amigos y otros golfistas")
                        
                        FeatureRow(icon: "figure.golf", title: "Partidos Rápidos", description: "Organiza partidos casuales y lleva tu puntuación")
                        
                        FeatureRow(icon: "map", title: "Campos", description: "Accede a información detallada de campos de golf")
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                    
                    // Botones
                    VStack(spacing: 15) {
                        Button(action: {
                            showAuth = true
                        }) {
                            Text("Comenzar")
                                .font(.headline)
                                .foregroundColor(Color(hex: "2D5A27"))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(10)
                        }
                        
                        Button(action: {
                            // Acción para saber más
                        }) {
                            Text("Saber más")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white.opacity(0.2))
                                .cornerRadius(10)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 50)
                }
            }
        }
    }
}

struct FeatureRow: View {
    var icon: String
    var title: String
    var description: String
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(.white)
                .frame(width: 50, height: 50)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer()
        }
        .padding(.vertical, 10)
    }
}

#Preview {
    ContentView()
}
