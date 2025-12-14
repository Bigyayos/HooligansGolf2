//
//  CreateMatchView.swift
//  HooligansGolf
//
//  Created by Pablo Ramos on 5/5/25.
//

import SwiftUI

struct CreateMatchView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = CreateMatchViewModel()
    @StateObject private var gameConfigViewModel = GameConfigurationViewModel()
    
    let matchType: MatchViewModel.MatchType
    
    var body: some View {
        NavigationView {
            Form {
                BasicInfoSection()
                GolfCourseSection()
                GameConfigurationSection()
                PlayersSection()
            }
            .navigationTitle("Crear Partido")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(AppColors.primary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Crear") {
                        Task {
                            await viewModel.createMatch(authViewModel: authViewModel, presentationMode: presentationMode)
                        }
                    }
                    .disabled(!viewModel.canCreateMatch)
                    .foregroundColor(viewModel.canCreateMatch ? AppColors.primary : AppColors.primary.opacity(0.5))
                }
            }
            .background(AppColors.background)
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK") { }
            } message: {
                Text(viewModel.errorMessage ?? "Error desconocido")
            }
            .onAppear {
                Task {
                    await viewModel.loadGolfCourses()
                    await SupabaseService.shared.initializeTestData()
                    await viewModel.loadGameConfigurations()
                }
            }
        }
    }
    
    @ViewBuilder
    private func BasicInfoSection() -> some View {
        Section(header: Text("Información Básica").foregroundColor(AppColors.text)) {
            DatePicker("Fecha y Hora", selection: $viewModel.matchDate, in: Date()...)
                .accentColor(AppColors.primary)
            
            TextField("Ubicación", text: $viewModel.location)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(AppColors.secondary.opacity(0.3), lineWidth: 1)
                )
        }
    }
    
    @ViewBuilder
    private func GolfCourseSection() -> some View {
        Section(header: Text("Campo de Golf").foregroundColor(AppColors.text)) {
            if viewModel.isLoadingCourses {
                LoadingRow(text: "Cargando campos...")
            } else {
                Picker("Campo", selection: $viewModel.selectedCourse) {
                    Text("Seleccionar campo").tag(nil as GolfCourse?)
                    ForEach(viewModel.golfCourses) { course in
                        Text(course.name).tag(course as GolfCourse?)
                    }
                }
                .accentColor(AppColors.primary)
                
                if let selectedCourse = viewModel.selectedCourse {
                    CourseInfoView(course: selectedCourse)
                }
            }
        }
    }
    
    @ViewBuilder
    private func GameConfigurationSection() -> some View {
        Section(header: Text("Configuración del Juego").foregroundColor(AppColors.text)) {
            if viewModel.isLoadingConfig {
                LoadingRow(text: "Cargando configuraciones...")
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Picker("Modo de Juego", selection: $viewModel.selectedGameMode) {
                        Text("Seleccionar modo").tag(nil as GameMode?)
                        ForEach(viewModel.availableGameModes) { mode in
                            Text(mode.displayName).tag(mode as GameMode?)
                        }
                    }
                    .accentColor(AppColors.primary)
                    .onChange(of: viewModel.selectedGameMode) { _, _ in
                        viewModel.updatePlayerRequirements()
                    }
                    
                    Picker("Tipo de Puntuación", selection: $viewModel.selectedScoringType) {
                        Text("Seleccionar puntuación").tag(nil as ScoringType?)
                        ForEach(viewModel.availableScoringTypes) { type in
                            Text(type.displayName).tag(type as ScoringType?)
                        }
                    }
                    .accentColor(AppColors.primary)
                    
                    // Debug info
                    if viewModel.availableGameModes.isEmpty || viewModel.availableScoringTypes.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Debug Info:")
                                .font(.caption)
                                .foregroundColor(AppColors.text.opacity(0.7))
                            Text("Modos de juego: \(viewModel.availableGameModes.count)")
                                .font(.caption)
                                .foregroundColor(AppColors.text.opacity(0.7))
                            Text("Tipos de puntuación: \(viewModel.availableScoringTypes.count)")
                                .font(.caption)
                                .foregroundColor(AppColors.text.opacity(0.7))
                        }
                        .padding(.top, 4)
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func PlayersSection() -> some View {
        Section(header: Text("Jugadores").foregroundColor(AppColors.text)) {
            ForEach(viewModel.players) { player in
                let index = viewModel.players.firstIndex(where: { $0.id == player.id }) ?? 0
                PlayerRow(
                    player: Binding(
                        get: { 
                            guard index < viewModel.players.count else { return CreateMatchViewModel.PlayerData() }
                            return viewModel.players[index] 
                        },
                        set: { newValue in
                            guard index < viewModel.players.count else { return }
                            viewModel.players[index] = newValue
                        }
                    ),
                    isRequired: index < viewModel.requiredPlayers,
                    onRemove: {
                        DispatchQueue.main.async {
                            viewModel.removePlayer(at: index)
                        }
                    }
                )
            }
            
            if viewModel.canAddMorePlayers {
                Button("Añadir Jugador") {
                    DispatchQueue.main.async {
                        viewModel.addPlayer()
                    }
                }
                .foregroundColor(AppColors.primary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 8)
            }
            
            if !viewModel.playerValidationMessage.isEmpty {
                Text(viewModel.playerValidationMessage)
                    .foregroundColor(AppColors.error)
                    .font(.caption)
            }
        }
    }
    
    @ViewBuilder
    private func LoadingRow(text: String) -> some View {
        HStack {
            ProgressView()
                .scaleEffect(0.8)
                .accentColor(AppColors.primary)
            Text(text)
                .foregroundColor(AppColors.text.opacity(0.7))
        }
    }
    
    @ViewBuilder
    private func CourseInfoView(course: GolfCourse) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "flag.fill")
                    .foregroundColor(AppColors.accent)
                Text("Hoyos: \(course.holes?.count ?? 0)")
                    .foregroundColor(AppColors.text)
            }
            
            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(AppColors.accent)
                Text("Tees disponibles: \(course.tees?.count ?? 0)")
                    .foregroundColor(AppColors.text)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Player Row Component

struct PlayerRow: View {
    @Binding var player: CreateMatchViewModel.PlayerData
    let isRequired: Bool
    let onRemove: () -> Void
    @State private var showingUserSearch = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        TextField("Nombre del jugador", text: $player.name)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(AppColors.secondary.opacity(0.3), lineWidth: 1)
                            )
                        
                        Button(action: { showingUserSearch = true }) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(AppColors.primary)
                                .padding(8)
                                .background(AppColors.primary.opacity(0.1))
                                .clipShape(Circle())
                        }
                    }
                    
                    HStack {
                        TextField("Email", text: $player.email)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(AppColors.secondary.opacity(0.3), lineWidth: 1)
                            )
                        
                        TextField("Hándicap", value: $player.handicap, format: .number)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.decimalPad)
                            .frame(width: 80)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(AppColors.secondary.opacity(0.3), lineWidth: 1)
                            )
                    }
                }
                
                if !isRequired {
                    Button(action: onRemove) {
                        Image(systemName: "minus.circle.fill")
                            .foregroundColor(AppColors.error)
                            .font(.title2)
                    }
                }
            }
            
            if isRequired {
                HStack {
                    Image(systemName: "asterisk.circle.fill")
                        .foregroundColor(AppColors.accent)
                        .font(.caption)
                    Text("Jugador requerido")
                        .font(.caption)
                        .foregroundColor(AppColors.text.opacity(0.7))
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(AppColors.background)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppColors.secondary.opacity(0.2), lineWidth: 1)
        )
        .sheet(isPresented: $showingUserSearch) {
            UserSearchView(selectedUser: $player)
        }
    }
}

// MARK: - Create Match ViewModel

@MainActor
class CreateMatchViewModel: ObservableObject {
    @Published var selectedMatchType: MatchViewModel.MatchType = .individual
    @Published var matchDate = Date().addingTimeInterval(3600) // 1 hora desde ahora
    @Published var location = ""
    @Published var selectedCourse: GolfCourse?
    @Published var selectedGameMode: GameMode?
    @Published var selectedScoringType: ScoringType?
    @Published var players: [PlayerData] = []
    @Published var isPrivate = false
    @Published var autoPairPlayers = true
    
    @Published var isLoadingCourses = false
    @Published var isLoadingConfig = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var showSuccess = false
    
    private let supabaseService = SupabaseService.shared
    private let gameConfigViewModel = GameConfigurationViewModel()
    
    var golfCourses: [GolfCourse] = []
    var availableGameModes: [GameMode] = []
    var availableScoringTypes: [ScoringType] = []
    
    var requiredPlayers: Int {
        selectedGameMode?.minPlayers ?? 1
    }
    
    var maxPlayers: Int {
        selectedGameMode?.maxPlayers ?? 4
    }
    
    var canAddMorePlayers: Bool {
        // Si no hay modo de juego seleccionado, permitir hasta 4 jugadores por defecto
        let currentMax = selectedGameMode?.maxPlayers ?? 4
        return players.count < currentMax
    }
    
    var playerValidationMessage: String {
        if players.count < requiredPlayers {
            return "Se requieren al menos \(requiredPlayers) jugadores"
        } else if players.count > maxPlayers {
            return "Máximo \(maxPlayers) jugadores permitidos"
        }
        return ""
    }
    
    var isFormValid: Bool {
        !location.isEmpty &&
        selectedCourse != nil &&
        selectedGameMode != nil &&
        selectedScoringType != nil &&
        players.count >= requiredPlayers &&
        players.count <= maxPlayers &&
        players.allSatisfy { !$0.name.isEmpty && !$0.email.isEmpty }
    }
    
    var canCreateMatch: Bool {
        isFormValid
    }
    
    struct PlayerData: Identifiable, Equatable, Hashable {
        let id = UUID()
        var name: String = ""
        var email: String = ""
        var handicap: Double = 0.0
        
        static func == (lhs: PlayerData, rhs: PlayerData) -> Bool {
            return lhs.id == rhs.id
        }
        
        func hash(into hasher: inout Hasher) {
            hasher.combine(id)
        }
        
        init() {
            self.name = ""
            self.email = ""
            self.handicap = 0.0
        }
        
        init(name: String, email: String, handicap: Double = 0.0) {
            self.name = name
            self.email = email
            self.handicap = handicap
        }
    }
    
    init() {
        // Inicializar con jugador por defecto
        players = [PlayerData()]
        updatePlayerRequirements()
    }
    
    func loadInitialData() async {
        await loadGolfCourses()
        await loadGameConfigurations()
    }
    
    func loadGolfCourses() async {
        isLoadingCourses = true
        defer { isLoadingCourses = false }
        
        do {
            golfCourses = try await supabaseService.getGolfCourses()
        } catch {
            errorMessage = "Error al cargar campos de golf: \(error.localizedDescription)"
        }
    }
    
    func loadGameConfigurations() async {
        isLoadingConfig = true
        defer { isLoadingConfig = false }
        
        do {
            print("🟢 [CreateMatchViewModel] Iniciando carga de configuraciones...")
            await gameConfigViewModel.fetchAllConfigurations()
            availableGameModes = gameConfigViewModel.gameModes
            availableScoringTypes = gameConfigViewModel.scoringTypes
            print("🟢 [CreateMatchViewModel] Configuraciones cargadas:")
            print("  - Modos de juego: \(availableGameModes.count)")
            print("  - Tipos de puntuación: \(availableScoringTypes.count)")
            print("  - gameConfigViewModel.gameModes.count: \(gameConfigViewModel.gameModes.count)")
            print("  - gameConfigViewModel.scoringTypes.count: \(gameConfigViewModel.scoringTypes.count)")
            for mode in availableGameModes {
                print("    - \(mode.displayName) (min: \(mode.minPlayers), max: \(mode.maxPlayers))")
            }
            for type in availableScoringTypes {
                print("    - \(type.displayName)")
            }
        } catch {
            print("❌ [CreateMatchViewModel] Error al cargar configuraciones: \(error)")
            errorMessage = "Error al cargar configuraciones: \(error.localizedDescription)"
        }
    }
    
    func updatePlayerRequirements() {
        // Ajustar el número de jugadores según el modo de juego
        let required = selectedGameMode?.minPlayers ?? 1
        let max = selectedGameMode?.maxPlayers ?? 4
        
        // Asegurar que tenemos al menos los jugadores requeridos
        while players.count < required {
            players.append(PlayerData())
        }
        
        // Remover jugadores extra si exceden el máximo
        while players.count > max {
            players.removeLast()
        }
    }
    
    func addPlayer() {
        print("🔍 [DEBUG] Intentando agregar jugador")
        print("  - Jugadores actuales: \(players.count)")
        print("  - Modo de juego seleccionado: \(selectedGameMode?.displayName ?? "Ninguno")")
        print("  - Máximo jugadores: \(selectedGameMode?.maxPlayers ?? 4)")
        print("  - Puede agregar más: \(canAddMorePlayers)")
        
        guard canAddMorePlayers else { 
            print("❌ [DEBUG] No se puede agregar más jugadores")
            return 
        }
        
        let newPlayer = PlayerData()
        players.append(newPlayer)
        print("✅ [DEBUG] Jugador agregado. Total: \(players.count)")
    }
    
    func removePlayer(at index: Int) {
        guard index >= 0 && index < players.count && players.count > requiredPlayers else {
            return
        }
        players.remove(at: index)
    }
    
    func createMatch(authViewModel: AuthViewModel, presentationMode: Binding<PresentationMode>) async {
        do {
            // Primero probar la estructura de la tabla
            print("🔍 [DEBUG] Probando estructura de tabla antes de crear partido...")
            await supabaseService.testIndividualMatchesTable()
            
            switch selectedMatchType {
            case .individual:
                try await createIndividualMatch(authViewModel: authViewModel)
            case .fourball:
                try await createFourballMatch(authViewModel: authViewModel)
            case .foursome:
                try await createFoursomeMatch(authViewModel: authViewModel)
            case .greensome:
                try await createGreensomeMatch(authViewModel: authViewModel)
            case .scramble:
                try await createScrambleMatch(authViewModel: authViewModel)
            }
            
            presentationMode.wrappedValue.dismiss()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
    
    private func createIndividualMatch(authViewModel: AuthViewModel) async throws {
        guard let course = selectedCourse,
              let gameMode = selectedGameMode,
              let scoringType = selectedScoringType else { return }
        
        let match = IndividualMatch(
            id: UUID().uuidString,
            courseId: course.id,
            course: course,
            date: matchDate,
            status: .scheduled,
            creatorId: authViewModel.currentUser?.id,
            createdAt: Date(),
            updatedAt: Date(),
            scoringTypeId: scoringType.id,
            format: "individual",
            gameModeId: gameMode.id,
            location: location
        )
        
        _ = try await supabaseService.createIndividualMatch(match)
    }
    
    private func createFourballMatch(authViewModel: AuthViewModel) async throws {
        guard let course = selectedCourse,
              let gameMode = selectedGameMode,
              let scoringType = selectedScoringType else { return }
        
        let match = FourballMatch(
            id: UUID().uuidString,
            courseId: course.id,
            course: course,
            date: matchDate,
            status: .scheduled,
            creatorId: authViewModel.currentUser?.id,
            createdAt: Date(),
            updatedAt: Date(),
            scoringTypeId: scoringType.id,
            format: "fourball",
            gameModeId: gameMode.id,
            location: location
        )
        
        _ = try await supabaseService.createFourballMatch(match)
    }
    
    private func createFoursomeMatch(authViewModel: AuthViewModel) async throws {
        guard let course = selectedCourse,
              let gameMode = selectedGameMode,
              let scoringType = selectedScoringType else { return }
        
        let match = FoursomeMatch(
            id: UUID().uuidString,
            courseId: course.id,
            course: course,
            date: matchDate,
            status: .scheduled,
            creatorId: authViewModel.currentUser?.id,
            createdAt: Date(),
            updatedAt: Date(),
            scoringTypeId: scoringType.id,
            format: "foursome",
            gameModeId: gameMode.id,
            location: location
        )
        
        _ = try await supabaseService.createFoursomeMatch(match)
    }
    
    private func createGreensomeMatch(authViewModel: AuthViewModel) async throws {
        guard let course = selectedCourse,
              let gameMode = selectedGameMode,
              let scoringType = selectedScoringType else { return }
        
        let match = GreensomeMatch(
            id: UUID().uuidString,
            courseId: course.id,
            course: course,
            date: matchDate,
            status: .scheduled,
            creatorId: authViewModel.currentUser?.id,
            createdAt: Date(),
            updatedAt: Date(),
            scoringTypeId: scoringType.id,
            format: "greensome",
            gameModeId: gameMode.id,
            location: location
        )
        
        _ = try await supabaseService.createGreensomeMatch(match)
    }
    
    private func createScrambleMatch(authViewModel: AuthViewModel) async throws {
        guard let course = selectedCourse,
              let gameMode = selectedGameMode,
              let scoringType = selectedScoringType else { return }
        
        let match = ScrambleMatch(
            id: UUID().uuidString,
            courseId: course.id,
            course: course,
            date: matchDate,
            status: .scheduled,
            creatorId: authViewModel.currentUser?.id,
            createdAt: Date(),
            updatedAt: Date(),
            scoringTypeId: scoringType.id,
            format: "scramble",
            gameModeId: gameMode.id,
            location: location
        )
        
        _ = try await supabaseService.createScrambleMatch(match)
    }
    
    private func createPairsFromPlayers() -> [FoursomeMatch.Pair] {
        var pairs: [FoursomeMatch.Pair] = []
        
        for i in stride(from: 0, to: players.count, by: 2) {
            if i + 1 < players.count {
                let player1 = players[i]
                let player2 = players[i + 1]
                let pair = FoursomeMatch.Pair(
                    id: UUID().uuidString,
                    matchId: UUID().uuidString,
                    pairName: "Pareja \(pairs.count + 1)",
                    player1Name: player1.name,
                    player1Handicap: player1.handicap,
                    player1Gender: "male", // Default value
                    player1TeeColor: nil,
                    player2Name: player2.name,
                    player2Handicap: player2.handicap,
                    player2Gender: "male", // Default value
                    player2TeeColor: nil,
                    scores: [:],
                    totalScore: nil,
                    createdAt: Date(),
                    updatedAt: Date(),
                    stablefordPoints: [:],
                    netScores: [:],
                    totalStableford: nil,
                    totalNet: nil
                )
                pairs.append(pair)
            }
        }
        
        return pairs
    }
}

// MARK: - User Search View

struct UserSearchView: View {
    @Binding var selectedUser: CreateMatchViewModel.PlayerData
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var viewModel = UserSearchViewModel()
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(AppColors.text.opacity(0.6))
                    
                    TextField("Buscar usuarios...", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .onChange(of: searchText) { _, newValue in
                            viewModel.searchUsers(query: newValue)
                        }
                }
                .padding()
                .background(AppColors.background)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(AppColors.secondary.opacity(0.3), lineWidth: 1)
                )
                .padding(.horizontal)
                
                // Results List
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Buscando usuarios...")
                        .accentColor(AppColors.primary)
                    Spacer()
                } else if viewModel.users.isEmpty && !searchText.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "person.crop.circle.badge.questionmark")
                            .font(.system(size: 50))
                            .foregroundColor(AppColors.text.opacity(0.5))
                        Text("No se encontraron usuarios")
                            .foregroundColor(AppColors.text.opacity(0.7))
                        Text("Intenta con otro nombre o email")
                            .font(.caption)
                            .foregroundColor(AppColors.text.opacity(0.5))
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(viewModel.users) { user in
                            UserRow(user: user) {
                                DispatchQueue.main.async {
                                    selectedUser.name = user.name
                                    selectedUser.email = user.email
                                    selectedUser.handicap = user.handicap ?? 0.0
                                    presentationMode.wrappedValue.dismiss()
                                }
                            }
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Buscar Usuario")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(AppColors.primary)
                }
            }
            .background(AppColors.background)
        }
    }
}

// MARK: - User Row Component

struct UserRow: View {
    let user: AppUser
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                // Avatar
                Circle()
                    .fill(AppColors.primary.opacity(0.2))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text(String(user.name.prefix(1)).uppercased())
                            .font(.headline)
                            .foregroundColor(AppColors.primary)
                    )
                
                // User Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(user.name)
                        .font(.headline)
                        .foregroundColor(AppColors.text)
                    
                    Text(user.email)
                        .font(.caption)
                        .foregroundColor(AppColors.text.opacity(0.7))
                    
                    if let handicap = user.handicap {
                        Text("Hándicap: \(handicap, specifier: "%.1f")")
                            .font(.caption)
                            .foregroundColor(AppColors.accent)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(AppColors.text.opacity(0.5))
                    .font(.caption)
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - User Search ViewModel

@MainActor
class UserSearchViewModel: ObservableObject {
    @Published var users: [AppUser] = []
    @Published var isLoading = false
    
    private let supabaseService = SupabaseService.shared
    
    func searchUsers(query: String) {
        guard !query.isEmpty else {
            DispatchQueue.main.async {
                self.users = []
            }
            return
        }
        
        Task {
            await MainActor.run {
                isLoading = true
            }
            
            do {
                let foundUsers = try await supabaseService.searchUsers(query: query)
                await MainActor.run {
                    self.users = foundUsers
                    self.isLoading = false
                }
            } catch {
                print("❌ Error buscando usuarios: \(error)")
                await MainActor.run {
                    self.users = []
                    self.isLoading = false
                    // Mostrar un mensaje de error más amigable
                    print("⚠️ No se pudieron cargar usuarios. Usando lista vacía.")
                }
            }
        }
    }
}

#Preview {
    CreateMatchView(matchType: .individual)
        .environmentObject(AuthViewModel())
} 