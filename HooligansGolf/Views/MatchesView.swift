import SwiftUI

struct MatchesView: View {
    @State private var selectedMatchType: String = "all"
    @State private var searchText = ""
    @State private var showingCreateMatch = false
    
    // Datos de ejemplo - en un proyecto real vendrían de un ViewModel
    @State private var individualMatches: [IndividualMatch] = []
    @State private var fourballMatches: [FourballMatch] = []
    @State private var foursomeMatches: [FoursomeMatch] = []
    @State private var greensomeMatches: [GreensomeMatch] = []
    @State private var scrambleMatches: [ScrambleMatch] = []
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Filtros
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        FilterChip(title: "Todos", isSelected: selectedMatchType == "all") {
                            selectedMatchType = "all"
                        }
                        FilterChip(title: "Individual", isSelected: selectedMatchType == "individual") {
                            selectedMatchType = "individual"
                        }
                        FilterChip(title: "Fourball", isSelected: selectedMatchType == "fourball") {
                            selectedMatchType = "fourball"
                        }
                        FilterChip(title: "Foursome", isSelected: selectedMatchType == "foursome") {
                            selectedMatchType = "foursome"
                        }
                        FilterChip(title: "Greensome", isSelected: selectedMatchType == "greensome") {
                            selectedMatchType = "greensome"
                        }
                        FilterChip(title: "Scramble", isSelected: selectedMatchType == "scramble") {
                            selectedMatchType = "scramble"
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
                
                // Lista de partidos
                ScrollView {
                    LazyVStack(spacing: 16) {
                        if selectedMatchType == "all" || selectedMatchType == "individual" {
                            ForEach(individualMatches) { match in
                                IndividualMatchCard(match: match)
                            }
                        }
                        
                        if selectedMatchType == "all" || selectedMatchType == "fourball" {
                            ForEach(fourballMatches) { match in
                                FourballMatchCard(match: match)
                            }
                        }
                        
                        if selectedMatchType == "all" || selectedMatchType == "foursome" {
                            ForEach(foursomeMatches) { match in
                                FoursomeMatchCard(match: match)
                            }
                        }
                        
                        if selectedMatchType == "all" || selectedMatchType == "greensome" {
                            ForEach(greensomeMatches) { match in
                                GreensomeMatchCard(match: match)
                            }
                        }
                        
                        if selectedMatchType == "all" || selectedMatchType == "scramble" {
                            ForEach(scrambleMatches) { match in
                                ScrambleMatchCard(match: match)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Partidos")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Buscar partidos...")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateMatch = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateMatch) {
                CreateMatchView(matchType: .individual)
            }
        }
        .onChange(of: selectedMatchType) { _ in
            // En un proyecto real, aquí se filtrarían los datos
        }
    }
}

// Componentes de tarjetas simplificados
struct IndividualMatchCard: View {
    let match: IndividualMatch
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let imageUrl = match.course?.imageUrl {
                AsyncImage(url: URL(string: imageUrl)) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(height: 120)
                .clipped()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(match.course?.name ?? "Campo no disponible")
                        .font(.headline)
                    Spacer()
                    Text(match.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                HStack {
                    StatusBadge(status: match.status.rawValue)
                    Spacer()
                }
                
                Text("Partido individual")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .padding()
        }
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct FourballMatchCard: View {
    let match: FourballMatch
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let imageUrl = match.course?.imageUrl {
                AsyncImage(url: URL(string: imageUrl)) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(height: 120)
                .clipped()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(match.course?.name ?? "Campo no disponible")
                        .font(.headline)
                    Spacer()
                    Text(match.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                HStack {
                    StatusBadge(status: match.status.rawValue)
                    Spacer()
                }
                
                Text("Partido Fourball")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .padding()
        }
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct FoursomeMatchCard: View {
    let match: FoursomeMatch
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let imageUrl = match.course?.imageUrl {
                AsyncImage(url: URL(string: imageUrl)) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(height: 120)
                .clipped()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(match.course?.name ?? "Campo no disponible")
                        .font(.headline)
                    Spacer()
                    Text(match.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                HStack {
                    StatusBadge(status: match.status.rawValue)
                    Spacer()
                }
                
                Text("Partido Foursome")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .padding()
        }
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct GreensomeMatchCard: View {
    let match: GreensomeMatch
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let imageUrl = match.course?.imageUrl {
                AsyncImage(url: URL(string: imageUrl)) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(height: 120)
                .clipped()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(match.course?.name ?? "Campo no disponible")
                        .font(.headline)
                    Spacer()
                    Text(match.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                HStack {
                    StatusBadge(status: match.status.rawValue)
                    Spacer()
                }
                
                Text("Partido Greensome")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .padding()
        }
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct ScrambleMatchCard: View {
    let match: ScrambleMatch
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let imageUrl = match.course?.imageUrl {
                AsyncImage(url: URL(string: imageUrl)) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(height: 120)
                .clipped()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(match.course?.name ?? "Campo no disponible")
                        .font(.headline)
                    Spacer()
                    Text(match.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                HStack {
                    StatusBadge(status: match.status.rawValue)
                    Spacer()
                }
                
                Text("Partido Scramble")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .padding()
        }
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? AppColors.primary : Color.gray.opacity(0.1))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
    }
}

struct StatusBadge: View {
    let status: String
    
    var body: some View {
        Text(status.capitalized)
            .font(.caption)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor)
            .foregroundColor(.white)
            .cornerRadius(8)
    }
    
    private var statusColor: Color {
        switch status.lowercased() {
        case "completed": return .green
        case "in_progress": return .blue
        case "scheduled": return .orange
        case "cancelled": return .red
        default: return .gray
        }
    }
}

#Preview {
    MatchesView()
} 