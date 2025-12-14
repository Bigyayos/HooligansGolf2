//
//  EditProfileView.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import SwiftUI
import PhotosUI

struct EditProfileView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var authViewModel: AuthViewModel
    
    @State private var name: String = ""
    @State private var handicap: String = ""
    @State private var location: String = ""
    @State private var gender: Gender?
    @State private var selectedImage: PhotosPickerItem?
    @State private var profileImage: Image?
    @State private var showingImagePicker = false
    
    // Estados para validación
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    init() {
        _name = State(initialValue: "")
        _handicap = State(initialValue: "")
        _location = State(initialValue: "")
    }
    
    var body: some View {
        NavigationView {
            Form {
                // Sección de foto de perfil
                Section(header: Text("Foto de Perfil")) {
                    HStack {
                        Spacer()
                        PhotosPicker(selection: $selectedImage, matching: .any(of: [.images, .livePhotos])) {
                            if let profileImage = profileImage {
                                profileImage
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(Circle())
                            } else {
                                Image(systemName: "person.crop.circle.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 100, height: 100)
                                    .foregroundColor(AppColors.primary)
                            }
                        }
                        .onChange(of: selectedImage) { newValue in
                            Task {
                                do {
                                    if let newValue = newValue {
                                        print("🔍 [EditProfileView] Intentando cargar imagen...")
                                        
                                        // Intentar cargar como Data primero
                                        if let data = try await newValue.loadTransferable(type: Data.self) {
                                            print("✅ [EditProfileView] Datos cargados: \(data.count) bytes")
                                            
                                            if let uiImage = UIImage(data: data) {
                                                print("✅ [EditProfileView] UIImage creado exitosamente")
                                                await MainActor.run {
                                                    profileImage = Image(uiImage: uiImage)
                                                }
                                                await uploadProfileImage(imageData: data)
                                            } else {
                                                print("❌ [EditProfileView] No se pudo crear UIImage desde los datos")
                                                await MainActor.run {
                                                    showingAlert = true
                                                    alertMessage = "El formato de imagen no es compatible. Por favor, selecciona una imagen JPEG o PNG."
                                                }
                                            }
                                        } else {
                                            print("❌ [EditProfileView] No se pudo cargar los datos de la imagen")
                                            await MainActor.run {
                                                showingAlert = true
                                                alertMessage = "No se pudo cargar la imagen seleccionada. Asegúrate de que sea una imagen válida."
                                            }
                                        }
                                    }
                                } catch {
                                    print("❌ [EditProfileView] Error al cargar la imagen: \(error)")
                                    
                                    let errorMessage: String
                                    if error.localizedDescription.contains("importNotSupported") {
                                        errorMessage = "El formato de imagen no es compatible. Por favor, selecciona una imagen JPEG o PNG."
                                    } else {
                                        errorMessage = "Error al cargar la imagen: \(error.localizedDescription)"
                                    }
                                    
                                    await MainActor.run {
                                        showingAlert = true
                                        alertMessage = errorMessage
                                    }
                                }
                            }
                        }
                        Spacer()
                    }
                }
                
                // Sección de información personal
                Section(header: Text("Información Personal")) {
                    TextField("Nombre", text: $name)
                    
                    TextField("Hándicap", text: $handicap)
                        .keyboardType(.decimalPad)
                    
                    TextField("Ubicación", text: $location)
                    
                    Picker("Género", selection: $gender) {
                        Text("No especificado").tag(nil as Gender?)
                        Text("Masculino").tag(Gender.male as Gender?)
                        Text("Femenino").tag(Gender.female as Gender?)
                    }
                }
            }
            .navigationTitle("Editar Perfil")
            .navigationBarItems(
                leading: Button("Cancelar") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Guardar") {
                    saveProfile()
                }
                .disabled(authViewModel.isLoading)
            )
            .onAppear {
                loadCurrentUserData()
            }
            .alert(isPresented: $showingAlert) {
                Alert(
                    title: Text("Error"),
                    message: Text(alertMessage),
                    dismissButton: .default(Text("OK"))
                )
            }
            .overlay(
                Group {
                    if authViewModel.isLoading {
                        Color.black.opacity(0.4)
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    }
                }
            )
            .onChange(of: authViewModel.errorMessage) { error in
                if let error = error {
                    showingAlert = true
                    alertMessage = error
                }
            }
        }
    }
    
    private func loadCurrentUserData() {
        if let currentUser = authViewModel.currentUser {
            name = currentUser.name
            if let handicap = currentUser.handicap {
                self.handicap = String(format: "%.1f", handicap)
            }
            location = currentUser.location ?? ""
            if let genderString = currentUser.gender {
                gender = Gender(rawValue: genderString)
            }
        }
    }
    
    private func saveProfile() {
        guard let currentUser = authViewModel.currentUser else { return }
        
        // Validar hándicap
        let handicapValue: Double?
        if !handicap.isEmpty {
            if let parsed = Double(handicap.replacingOccurrences(of: ",", with: ".")) {
                if parsed < -10 || parsed > 54 {
                    showingAlert = true
                    alertMessage = "El hándicap debe estar entre -10 y 54"
                    return
                }
                handicapValue = parsed
            } else {
                showingAlert = true
                alertMessage = "El hándicap debe ser un número válido"
                return
            }
        } else {
            handicapValue = nil
        }
        
        // Validar nombre
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            showingAlert = true
            alertMessage = "El nombre no puede estar vacío"
            return
        }
        
        Task {
            do {
                try await authViewModel.updateProfile(
                    name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                    handicap: handicapValue,
                    location: location.isEmpty ? nil : location.trimmingCharacters(in: .whitespacesAndNewlines),
                    gender: gender
                )
                if authViewModel.errorMessage == nil {
                    presentationMode.wrappedValue.dismiss()
                } else {
                    showingAlert = true
                    alertMessage = authViewModel.errorMessage ?? "Error al actualizar el perfil"
                }
            } catch {
                showingAlert = true
                alertMessage = error.localizedDescription
            }
        }
    }
    
    private func uploadProfileImage(imageData: Data) async {
        do {
            if let uiImage = UIImage(data: imageData) {
                try await authViewModel.uploadProfileImage(uiImage)
            } else {
                await MainActor.run {
                    showingAlert = true
                    alertMessage = "No se pudo procesar la imagen seleccionada"
                }
            }
        } catch {
            await MainActor.run {
                showingAlert = true
                alertMessage = "Error al subir la imagen: \(error.localizedDescription)"
            }
        }
    }
}

#Preview {
    EditProfileView()
        .environmentObject(AuthViewModel())
} 