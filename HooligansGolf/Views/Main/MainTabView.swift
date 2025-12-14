import SwiftUI
import Foundation

// MARK: - Componentes de la Vista
struct CourseSection: View {
    @Binding var selectedCourse: GolfCourse?
    @StateObject private var viewModel = GolfCourseViewModel()
    
    var body: some View {
        Section(header: Text("Campo")) {
            if viewModel.isLoading {
                ProgressView("Cargando campos...")
            } else if viewModel.errorMessage != nil {
                Text("Error: \(viewModel.errorMessage ?? "")")
                    .foregroundColor(.red)
            } else {
                Picker("Selecciona un campo", selection: $selectedCourse) {
                    Text("Selecciona un campo").tag(GolfCourse?.none)
                    ForEach(viewModel.golfCourses) { course in
                        Text(course.name).tag(Optional(course))
                    }
                }
                .pickerStyle(MenuPickerStyle())
            }
        }
        .onAppear {
            if viewModel.golfCourses.isEmpty {
                Task { await viewModel.fetchGolfCourses() }
            }
        }
    }
}

struct PlayersSection: View {
    @Binding var players: [AppUser]
    @Binding var selectedTees: [String]
    @Binding var selectedCourse: GolfCourse?
    @Binding var showingUserPicker: Bool

    private func getAppropriateTee(for gender: String?) -> String {
        guard let tees = selectedCourse?.tees, !tees.isEmpty else { return "" }
        
        // Orden de preferencia para tees según género
        let teeOrder: [String] = gender?.lowercased() == "femenino"
            ? ["rojas", "verdes", "amarillas", "blancas", "azules", "negras"]
            : ["amarillas", "blancas", "azules", "rojas", "verdes", "negras"]
        
        // Buscar el primer tee disponible en el orden de preferencia
        for teeColor in teeOrder {
            if let tee = tees.first(where: { $0.color.lowercased() == teeColor.lowercased() }) {
                return tee.color
            }
        }
        
        // Si no se encuentra ningún tee en el orden de preferencia, devolver el primero disponible
        return tees.first?.color ?? ""
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(players.indices, id: \.self) { idx in
                if selectedTees.indices.contains(idx) {
                    PlayerCardView(
                        player: players[idx],
                        selectedTee: $selectedTees[idx],
                        availableTees: selectedCourse?.tees ?? [],
                        selectedCourse: $selectedCourse,
                        onDelete: {
                            players.remove(at: idx)
                            if selectedTees.count > idx {
                                selectedTees.remove(at: idx)
                            }
                        }
                    )
                    .padding(.bottom, 4)
                }
            }
            if players.count < 4 {
                Button(action: {
                    showingUserPicker = true
                }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(AppColors.primary)
                        Text("Agregar jugador")
                            .foregroundColor(AppColors.primary)
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.07), radius: 6, y: 2)
                }
                .padding(.top, 8)
            }
        }
        .padding(.horizontal, 0)
    }
}

struct PlayerCardView: View {
    let player: AppUser
    @Binding var selectedTee: String
    let availableTees: [GolfCourse.Tee]
    @Binding var selectedCourse: GolfCourse?
    var onDelete: (() -> Void)?
    @State private var showTeeDialog = false
    @State private var pendingTeeSelection: String? = nil

    // Función para mapear el color del tee a un Color de SwiftUI
    func colorForTee(_ color: String) -> Color {
        switch color.lowercased() {
        case "amarillas": return Color.yellow.opacity(0.55)
        case "blancas": return Color.white.opacity(0.95)
        case "azules": return Color.blue.opacity(0.28)
        case "rojas": return Color.red.opacity(0.28)
        case "negras": return Color.black.opacity(0.28)
        case "verdes": return Color.green.opacity(0.28)
        default: return Color(.systemGray5)
        }
    }

    private func filteredTees() -> [GolfCourse.Tee] {
        guard let gender = player.gender?.lowercased() else { return availableTees }
        let playerGender: String
        if gender == "masculino" { playerGender = "male" }
        else if gender == "femenino" { playerGender = "female" }
        else { playerGender = gender }
        return availableTees.filter { tee in
            guard let teeGender = tee.gender?.lowercased() else { return true }
            return teeGender == playerGender || teeGender == "mixto" || teeGender == "mixed"
        }
    }

    private func calculateHCJ(isFourball: Bool) -> Int? {
        guard
            let handicap = player.handicap,
            let tee = filteredTees().first(where: { $0.color.lowercased() == selectedTee.lowercased() }),
            let course = selectedCourse
        else {
            return nil
        }
        let par = course.holes?.reduce(0) { $0 + $1.par } ?? 72
        var hcj = handicap * (tee.slope / 113.0) + (tee.rating - Double(par))
        if isFourball {
            hcj = hcj * 0.85
        }
        return Int(round(hcj))
    }

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            // Avatar más pequeño
            ZStack {
                Circle()
                    .fill(AppColors.primary)
                    .frame(width: 36, height: 36)
                Image(systemName: "person.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundColor(.white)
            }
            // Info principal
            VStack(alignment: .leading, spacing: 6) {
                // Nombre en mayúsculas y negrita
                Text(player.name.uppercased())
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.black)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .layoutPriority(1)
                // Fila de badges compactos
                HStack(spacing: 6) {
                    // Badge género + color tee (más pequeño)
                    HStack(spacing: 4) {
                        Image(systemName: player.gender?.lowercased() == "femenino" ? "person.fill" : "person.fill")
                            .font(.system(size: 11))
                            .foregroundColor(.white)
                        Circle()
                            .fill(colorForTee(selectedTee))
                            .frame(width: 11, height: 11)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 1)
                            )
                    }
                    .frame(minWidth: 38)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.gray)
                    .cornerRadius(6)
                    .onTapGesture {
                        showTeeDialog = true
                    }
                    .confirmationDialog("Selecciona un tee", isPresented: $showTeeDialog, titleVisibility: .visible) {
                        ForEach(filteredTees()) { tee in
                            Button(action: {
                                selectedTee = tee.color
                            }) {
                                HStack {
                                    Circle()
                                        .fill(colorForTee(tee.color))
                                        .frame(width: 11, height: 11)
                                    Text(tee.color.capitalized)
                                }
                            }
                        }
                    }
                    // Badge HCE compacto
                    if let hce = player.handicap {
                        HStack(spacing: 2) {
                            Text("HCE:")
                                .font(.caption2)
                                .foregroundColor(.white)
                            Text(String(format: "%.1f", hce))
                                .font(.caption2)
                                .foregroundColor(.white)
                        }
                        .frame(minWidth: 44)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.gray)
                        .cornerRadius(6)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                    }
                    // Badge HCJ compacto
                    if let hcj = calculateHCJ(isFourball: false) {
                        HStack(spacing: 2) {
                            Text("HCJ:")
                                .font(.caption2)
                                .foregroundColor(.white)
                            Text("\(hcj)")
                                .font(.caption2)
                                .foregroundColor(.white)
                        }
                        .frame(minWidth: 44)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.gray)
                        .cornerRadius(6)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                    }
                }
            }
            Spacer(minLength: 4)
            // Botón eliminar minimalista
            if let onDelete = onDelete {
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.gray)
                        .font(.system(size: 16, weight: .bold))
                        .padding(7)
                }
                .background(Color(.systemGray5))
                .clipShape(Circle())
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 8)
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 1)
    }
}

struct MultipleSelectionRow: View {
    let user: AppUser
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading) {
                    Text(user.name)
                        .font(.headline)
                        .foregroundColor(AppColors.text)
                    Text(user.email)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(AppColors.primary)
                        .imageScale(.large)
                }
            }
            .padding(.vertical, 8)
        }
    }
}

struct UserPickerModal: View {
    var onUsersSelected: ([AppUser]) -> Void
    var alreadySelected: [AppUser]
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = UserPickerViewModel()
    @State private var searchText = ""
    @State private var selectedUserIDs: Set<String> = []
    @State private var selectionWarning: String? = nil

    private func isUserAvailable(_ user: AppUser) -> Bool {
        !alreadySelected.contains { $0.id == user.id }
    }

    private func matchesSearch(_ user: AppUser) -> Bool {
        searchText.isEmpty || 
        user.name.localizedCaseInsensitiveContains(searchText) || 
        user.email.localizedCaseInsensitiveContains(searchText)
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                TextField("Buscar usuario...", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                if let warning = selectionWarning {
                    Text(warning)
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding(.bottom, 4)
                }
                if viewModel.isLoading {
                    ProgressView("Cargando usuarios...")
                        .padding()
               } else if viewModel.errorMessage != nil {
    Text("Error: \(viewModel.errorMessage ?? "")")
                        .foregroundColor(.red)
                        .padding()
                } else {
                    List {
                        ForEach(viewModel.users) { user in
                            if isUserAvailable(user) && matchesSearch(user) {
                                MultipleSelectionRow(user: user, isSelected: selectedUserIDs.contains(user.id)) {
                                    if selectedUserIDs.contains(user.id) {
                                        selectedUserIDs.remove(user.id)
                                        selectionWarning = nil
                                    } else {
                                        let total = alreadySelected.count + selectedUserIDs.count
                                        if total < 4 {
                                            selectedUserIDs.insert(user.id)
                                            selectionWarning = nil
                                        } else {
                                            selectionWarning = "Máximo 4 jugadores por partido."
                                        }
                                    }
                                }
                                .listRowBackground(Color(.systemGray6))
                            }
                        }
                    }
                    .listStyle(PlainListStyle())
                }
                
                Button(action: {
                    let selectedUsers = viewModel.users.filter { selectedUserIDs.contains($0.id) }
                    onUsersSelected(selectedUsers)
                    dismiss()
                }) {
                    Text("Listo")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedUserIDs.isEmpty ? Color.gray : AppColors.primary)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .padding([.horizontal, .bottom])
                }
                .disabled(selectedUserIDs.isEmpty || (alreadySelected.count + selectedUserIDs.count > 4))
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Seleccionar jugadores")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
            .onAppear {
                if viewModel.users.isEmpty {
                    Task { await viewModel.fetchUsers() }
                }
            }
        }
    }
}

class UserPickerViewModel: ObservableObject {
    @Published var users: [AppUser] = []
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    @Published var selectedCourse: GolfCourse?

    private let supabaseService = SupabaseService.shared

    @MainActor
    func fetchUsers() async {
        isLoading = true
        errorMessage = nil
        do {
            let fetched = try await supabaseService.getAllUsers()
            self.users = fetched
        } catch {
            self.errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}



// Componente para tarjetas visuales a ancho completo
struct CardSectionFull<Content: View>: View {
    let content: () -> Content
    var body: some View {
        VStack {
            content()
        }
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.07), radius: 8, y: 2)
        .padding(.horizontal, 0)
    }
}



struct MainTabView: View {
    @State private var selectedTab = 3
    
    var body: some View {
        TabView(selection: $selectedTab) {
            QuickMatchesView()
                .tabItem {
                    Label("Partidos", systemImage: "flag.fill")
                }
                .tag(0)
            
            VStack(spacing: 20) {
                Image(systemName: "person.3.fill")
                    .font(.system(size: 60))
                    .foregroundColor(AppColors.primary)
                
                Text("¡Próximamente!")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.primary)
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("• Juega tu propia liga")
                    Text("• Mantén tu HCE actualizado")
                    Text("• Estadísticas detalladas")
                    Text("• Grupos privados")
                    Text("• Calendario de partidos")
                }
                .font(.headline)
                .foregroundColor(AppColors.text)
                .padding(.horizontal, 40)
                
                Text("Estamos trabajando para traerte estas y más funcionalidades muy pronto.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.top, 10)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppColors.background)
            .tabItem {
                Label("Grupos", systemImage: "person.3")
            }
            .tag(1)
            
            GolfCoursesView()
                .tabItem {
                    Label("Campos", systemImage: "mappin.and.ellipse")
                }
                .tag(2)
            
            ProfileView()
                .tabItem {
                    Label("Perfil", systemImage: "person.circle")
                }
                .tag(3)
        }
    }
}

struct CoursePickerView: View {
    @Binding var selectedCourse: GolfCourse?
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = GolfCourseViewModel()
    @State private var searchText = ""
    
    var filteredCourses: [GolfCourse] {
        if searchText.isEmpty {
            return viewModel.golfCourses
        }
        return viewModel.golfCourses.filter { course in
            course.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                TextField("Buscar campo...", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                
                if viewModel.isLoading {
                    ProgressView("Cargando campos...")
                        .padding()
                } else if viewModel.errorMessage != nil {
                    Text("Error: \(viewModel.errorMessage ?? "")")
                        .foregroundColor(.red)
                        .padding()
                } else {
                    List(filteredCourses) { course in
                        Button(action: {
                            selectedCourse = course
                            dismiss()
                        }) {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(course.name)
                                        .font(.headline)
                                        .foregroundColor(AppColors.text)
                                    if !course.location.isEmpty {
                                        Text(course.location)
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                }
                                Spacer()
                                if selectedCourse?.id == course.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(AppColors.primary)
                                }
                            }
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Seleccionar Campo")
            .navigationBarItems(
                trailing: Button("Cancelar") {
                    dismiss()
                }
            )
            .onAppear {
                if viewModel.golfCourses.isEmpty {
                    Task { await viewModel.fetchGolfCourses() }
                }
            }
        }
    }
}

// Modelo para FourBall
struct FourBallPair: Identifiable, Equatable {
    let id = UUID()
    var player1: AppUser?
    var player2: AppUser?
}

// --- Modal para seleccionar 4 jugadores únicos para FourBall ---
struct FourBallGlobalUserPickerModal: View {
    let allUsers: [AppUser]
    var alreadySelected: [AppUser]
    var onUsersSelected: ([AppUser]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var selected: [AppUser] = []

    var body: some View {
        NavigationView {
            List(allUsers) { user in
                Button(action: {
                    if selected.contains(where: { $0.id == user.id }) {
                        selected.removeAll { $0.id == user.id }
                    } else if selected.count < 4 && !selected.contains(where: { $0.id == user.id }) {
                        selected.append(user)
                    }
                }) {
                    HStack {
                        Text(user.name)
                        Spacer()
                        if selected.contains(where: { $0.id == user.id }) {
                            Image(systemName: "checkmark.circle.fill")
                        }
                    }
                }
            }
            .navigationTitle("Selecciona 4 jugadores")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Listo") {
                        if selected.count == 4 {
                            onUsersSelected(selected)
                            dismiss()
                        }
                    }.disabled(selected.count != 4)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }
} 
