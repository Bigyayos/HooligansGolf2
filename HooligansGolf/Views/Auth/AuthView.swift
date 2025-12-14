//
//  AuthView.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import SwiftUI

struct AuthView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var isLoginMode = true
    @State private var email = ""
    @State private var password = ""
    @State private var name = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                AppColors.background
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Logo
                    VStack {
                        Image("Logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 100, height: 100)
                            .padding(.bottom, 10)
                    }
                    .padding(.top, 50)
                    .padding(.bottom, 30)
                    
                    // Selector de modo (Iniciar sesión / Registrarse)
                    Picker(selection: $isLoginMode, label: Text("Modo")) {
                        Text("Iniciar Sesión").tag(true)
                        Text("Registrarse").tag(false)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    
                    // Campos de formulario
                    VStack(spacing: 15) {
                        if !isLoginMode {
                            CustomTextField(placeholder: "Nombre completo", text: $name, imageName: "person")
                        }
                        
                        CustomTextField(placeholder: "Email", text: $email, imageName: "envelope")
                        
                        CustomSecureField(placeholder: "Contraseña", text: $password, imageName: "lock")
                    }
                    .padding(.horizontal)
                    
                    if let errorMessage = authViewModel.errorMessage {
                        Text(errorMessage)
                            .foregroundColor(AppColors.error)
                            .font(.caption)
                            .padding(.top, 5)
                    }
                    
                    // Botón de acción
                    Button {
                        if !isLoginMode {
                            Task {
                                do {
                                    try await authViewModel.signUp(email: email, password: password, name: name)
                                } catch {
                                    // Handle error
                                }
                            }
                        } else {
                            Task {
                                do {
                                    try await authViewModel.signIn(email: email, password: password)
                                } catch {
                                    // Handle error
                                }
                            }
                        }
                    } label: {
                        HStack {
                            Text(isLoginMode ? "Iniciar Sesión" : "Registrarse")
                                .fontWeight(.semibold)
                            
                            if authViewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .padding(.leading, 5)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isFormValid ? AppColors.primary : AppColors.primary.opacity(0.5))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .disabled(authViewModel.isLoading || !isFormValid)
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    Spacer()
                }
                .padding(.bottom, 30)
            }
            .navigationBarHidden(true)
            .onChange(of: authViewModel.isAuthenticated) { newValue in
                // Handle authentication state change
            }
            .onAppear {
                // Handle view appearance
            }
        }
    }
    
    private var isFormValid: Bool {
        if isLoginMode {
            return !email.isEmpty && !password.isEmpty && password.count >= 6
        } else {
            return !email.isEmpty && !password.isEmpty && !name.isEmpty && password.count >= 6
        }
    }
}

struct CustomTextField: View {
    var placeholder: String
    @Binding var text: String
    var imageName: String
    
    var body: some View {
        HStack {
            Image(systemName: imageName)
                .foregroundColor(AppColors.primary)
                .frame(width: 20)
            
            TextField(placeholder, text: $text)
                .padding(.leading, 5)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(AppColors.secondary.opacity(0.5), lineWidth: 1)
        )
    }
}

struct CustomSecureField: View {
    var placeholder: String
    @Binding var text: String
    var imageName: String
    
    var body: some View {
        HStack {
            Image(systemName: imageName)
                .foregroundColor(AppColors.primary)
                .frame(width: 20)
            
            SecureField(placeholder, text: $text)
                .padding(.leading, 5)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(AppColors.secondary.opacity(0.5), lineWidth: 1)
        )
    }
}

#Preview {
    AuthView()
        .environmentObject(AuthViewModel())
} 