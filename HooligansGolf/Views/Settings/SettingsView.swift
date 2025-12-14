//
//  SettingsView.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import SwiftUI

struct SettingsDetailView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var settingsViewModel: SettingsViewModel
    @StateObject private var securityViewModel = SecurityViewModel()
    
    let languages = [
        ("es", "Español"),
        ("en", "English")
    ]
    
    let units = [
        ("meters", "Metros"),
        ("yards", "Yardas")
    ]
    
    let visibilityOptions = [
        ("public", "Público"),
        ("friends", "Solo Amigos"),
        ("private", "Privado")
    ]
    
    var body: some View {
        NavigationView {
            Form {
                // Sección de Apariencia
                Section(header: Text("Apariencia")) {
                    Toggle("Modo Oscuro", isOn: $settingsViewModel.isDarkMode)
                        .tint(AppColors.primary)
                    
                    Picker("Idioma", selection: $settingsViewModel.appLanguage) {
                        ForEach(languages, id: \.0) { code, name in
                            Text(name).tag(code)
                        }
                    }
                }
                
                // Sección de Notificaciones
                Section(header: Text("Notificaciones")) {
                    Toggle("Activar Notificaciones", isOn: $settingsViewModel.notificationsEnabled)
                        .tint(AppColors.primary)
                    
                    if settingsViewModel.notificationsEnabled {
                        NavigationLink("Configurar Notificaciones") {
                            NotificationSettingsView()
                        }
                    }
                }
                
                // Sección de Preferencias de Juego
                Section(header: Text("Preferencias de Juego")) {
                    Picker("Unidad de Medida", selection: $settingsViewModel.measurementUnit) {
                        ForEach(units, id: \.0) { code, name in
                            Text(name).tag(code)
                        }
                    }
                }
                
                // Nueva sección de Seguridad y Privacidad
                Section(header: Text("Seguridad y Privacidad")) {
                    NavigationLink("Cambiar Email") {
                        ChangeEmailView()
                    }
                    
                    NavigationLink("Cambiar Contraseña") {
                        ChangePasswordView()
                    }
                    
                    NavigationLink("Privacidad del Perfil") {
                        PrivacySettingsView()
                    }
                }
                
                // Sección de Información
                Section(header: Text("Información")) {
                    NavigationLink("Acerca de") {
                        AboutView()
                    }
                    
                    NavigationLink("Ayuda") {
                        HelpView()
                    }
                }
            }
            .navigationTitle("Ajustes")
            .navigationBarItems(
                trailing: Button("Cerrar") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .alert(isPresented: $securityViewModel.showAlert) {
                Alert(
                    title: Text(securityViewModel.alertTitle),
                    message: Text(securityViewModel.alertMessage),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }
}

// Vista para cambiar el email
struct ChangeEmailView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var securityViewModel: SecurityViewModel
    @State private var currentPassword = ""
    @State private var newEmail = ""
    
    var body: some View {
        Form {
            Section(header: Text("Cambiar Email")) {
                SecureField("Contraseña Actual", text: $currentPassword)
                TextField("Nuevo Email", text: $newEmail)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
            }
            
            Section {
                Button(action: {
                    Task {
                        if await securityViewModel.updateEmail(currentPassword: currentPassword, newEmail: newEmail) {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                }) {
                    Text("Actualizar Email")
                        .frame(maxWidth: .infinity)
                }
                .disabled(currentPassword.isEmpty || newEmail.isEmpty || securityViewModel.isLoading)
            }
        }
        .navigationTitle("Cambiar Email")
        .overlay {
            if securityViewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
                    .progressViewStyle(CircularProgressViewStyle(tint: AppColors.primary))
            }
        }
    }
}

// Vista para cambiar la contraseña
struct ChangePasswordView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var securityViewModel: SecurityViewModel
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    
    var body: some View {
        Form {
            Section(header: Text("Cambiar Contraseña")) {
                SecureField("Contraseña Actual", text: $currentPassword)
                SecureField("Nueva Contraseña", text: $newPassword)
                SecureField("Confirmar Nueva Contraseña", text: $confirmPassword)
            }
            
            Section {
                Button(action: {
                    Task {
                        if newPassword == confirmPassword,
                           await securityViewModel.updatePassword(currentPassword: currentPassword, newPassword: newPassword) {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                }) {
                    Text("Actualizar Contraseña")
                        .frame(maxWidth: .infinity)
                }
                .disabled(currentPassword.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty || newPassword != confirmPassword || securityViewModel.isLoading)
            }
        }
        .navigationTitle("Cambiar Contraseña")
        .overlay {
            if securityViewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
                    .progressViewStyle(CircularProgressViewStyle(tint: AppColors.primary))
            }
        }
    }
}

// Vista de configuración de privacidad
struct PrivacySettingsView: View {
    @EnvironmentObject var securityViewModel: SecurityViewModel
    
    var body: some View {
        Form {
            Section(header: Text("Visibilidad del Perfil")) {
                Picker("Visibilidad", selection: $securityViewModel.profileVisibility) {
                    Text("Público").tag("public")
                    Text("Solo Amigos").tag("friends")
                    Text("Privado").tag("private")
                }
            }
            
            Section(header: Text("Información Visible")) {
                Toggle("Mostrar Hándicap", isOn: $securityViewModel.showHandicap)
                    .tint(AppColors.primary)
                Toggle("Mostrar Ubicación", isOn: $securityViewModel.showLocation)
                    .tint(AppColors.primary)
                Toggle("Mostrar Estadísticas", isOn: $securityViewModel.showStats)
                    .tint(AppColors.primary)
            }
        }
        .navigationTitle("Privacidad")
        .onChange(of: securityViewModel.profileVisibility) { _ in
            Task {
                await securityViewModel.updatePrivacySettings()
            }
        }
        .onChange(of: securityViewModel.showHandicap) { _ in
            Task {
                await securityViewModel.updatePrivacySettings()
            }
        }
        .onChange(of: securityViewModel.showLocation) { _ in
            Task {
                await securityViewModel.updatePrivacySettings()
            }
        }
        .onChange(of: securityViewModel.showStats) { _ in
            Task {
                await securityViewModel.updatePrivacySettings()
            }
        }
    }
}

// Vista de configuración de notificaciones
struct NotificationSettingsView: View {
    @EnvironmentObject var settingsViewModel: SettingsViewModel
    
    var body: some View {
        Form {
            Toggle("Torneos", isOn: $settingsViewModel.notifyTournaments)
                .tint(AppColors.primary)
            Toggle("Partidos", isOn: $settingsViewModel.notifyMatches)
                .tint(AppColors.primary)
            Toggle("Resultados", isOn: $settingsViewModel.notifyResults)
                .tint(AppColors.primary)
        }
        .navigationTitle("Notificaciones")
    }
}

// Vista de Acerca de
struct AboutView: View {
    var body: some View {
        List {
            Section {
                VStack(spacing: 10) {
                    Image(systemName: "figure.golf")
                        .font(.system(size: 60))
                        .foregroundColor(AppColors.primary)
                    
                    Text("Hooligans Golf")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Versión 1.0.0")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
            
            Section(header: Text("Información")) {
                Link(destination: URL(string: "https://hooligansgolf.com/privacy")!) {
                    Label("Política de Privacidad", systemImage: "lock.shield")
                }
                
                Link(destination: URL(string: "https://hooligansgolf.com/terms")!) {
                    Label("Términos y Condiciones", systemImage: "doc.text")
                }
            }
        }
        .navigationTitle("Acerca de")
    }
}

// Vista de Ayuda
struct HelpView: View {
    var body: some View {
        List {
            Section(header: Text("Preguntas Frecuentes")) {
                NavigationLink("¿Cómo crear un torneo?") {
                    Text("Instrucciones para crear un torneo...")
                }
                
                NavigationLink("¿Cómo unirse a un partido?") {
                    Text("Instrucciones para unirse a un partido...")
                }
                
                NavigationLink("¿Cómo actualizar mi hándicap?") {
                    Text("Instrucciones para actualizar el hándicap...")
                }
            }
            
            Section(header: Text("Contacto")) {
                Button(action: {
                    // Implementar envío de email
                }) {
                    Label("Contactar Soporte", systemImage: "envelope")
                }
            }
        }
        .navigationTitle("Ayuda")
    }
}

#Preview {
    SettingsDetailView()
        .environmentObject(SettingsViewModel())
        .environmentObject(SecurityViewModel())
} 