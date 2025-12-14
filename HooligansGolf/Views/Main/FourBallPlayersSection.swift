import SwiftUI

struct FourBallPlayersSection: View {
    @Binding var pairs: [FourBallPair]
    var selectedCourse: GolfCourse?
    var getAppropriateTee: (String?) -> String
    @Binding var selectedTees: [String]
    var onTeeChange: (Int, String) -> Void
    var onEditPair: (Int) -> Void
    var showGlobalPicker: () -> Void

    // Filtra los tees por género del jugador
    func filteredTees(for player: AppUser) -> [GolfCourse.Tee] {
        guard let tees = selectedCourse?.tees else { return [] }
        guard let gender = player.gender?.lowercased() else { return tees }
        let playerGender: String
        if gender == "masculino" { playerGender = "male" }
        else if gender == "femenino" { playerGender = "female" }
        else { playerGender = gender }
        return tees.filter { tee in
            guard let teeGender = tee.gender?.lowercased() else { return true }
            return teeGender == playerGender || teeGender == "mixto" || teeGender == "mixed"
        }
    }

    var body: some View {
        VStack(spacing: 18) {
            ForEach(Array(pairs.enumerated()), id: \.element.id) { idx, pair in
                VStack(alignment: .leading, spacing: 12) {
                    // Nombre de la pareja
                    HStack {
                        Text("\(pair.player1?.name ?? "Jugador 1") / \(pair.player2?.name ?? "Jugador 2")")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.primary)
                            .padding(.vertical, 4)
                            .padding(.horizontal, 10)
                            .background(Color.gray.opacity(0.10))
                            .cornerRadius(8)
                        Spacer()
                    }
                    VStack(spacing: 10) {
                        let players: [AppUser] = [pair.player1, pair.player2].compactMap { $0 }
                        ForEach(players.indices, id: \.self) { playerIdx in
                            let player = players[playerIdx]
                            let globalIdx = pairs.prefix(idx).flatMap { [$0.player1, $0.player2] }.compactMap { $0 }.count + playerIdx
                            FourBallPlayerRow(
                                player: player,
                                teeColor: selectedTees.indices.contains(globalIdx) ? selectedTees[globalIdx] : getAppropriateTee(player.gender),
                                colorForTee: colorForTee,
                                availableTees: filteredTees(for: player),
                                onTeeChange: { newTee in onTeeChange(globalIdx, newTee) }
                            )
                        }
                    }
                }
                .padding(16)
                .background(Color.white)
                .cornerRadius(18)
                .shadow(color: Color.black.opacity(0.08), radius: 8, y: 2)
            }
        }
    }
}

struct FourBallPlayerRow: View {
    let player: AppUser
    let teeColor: String
    let colorForTee: (String) -> Color
    let availableTees: [GolfCourse.Tee]
    var onTeeChange: (String) -> Void
    @State private var showTeeDialog = false

    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            ZStack {
                Circle()
                    .fill(AppColors.primary)
                    .frame(width: 32, height: 32)
                Text(String(player.name.prefix(1)))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }
            // Nombre y badges
            VStack(alignment: .leading, spacing: 4) {
                Text(player.name)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.black)
                HStack(spacing: 6) {
                    // Badge género + color tee
                    HStack(spacing: 4) {
                        Image(systemName: player.gender?.lowercased() == "femenino" ? "person.fill" : "person.fill")
                            .font(.system(size: 11))
                            .foregroundColor(.white)
                        Button(action: { showTeeDialog = true }) {
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(colorForTee(teeColor))
                                    .frame(width: 13, height: 13)
                                    .overlay(
                                        Circle().stroke(Color.white, lineWidth: 1)
                                    )
                                Text(teeColor.capitalized)
                                    .font(.caption2)
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(colorForTee(teeColor))
                            .cornerRadius(8)
                        }
                        .confirmationDialog("Selecciona un tee", isPresented: $showTeeDialog, titleVisibility: .visible) {
                            ForEach(availableTees, id: \.color) { tee in
                                Button(action: { onTeeChange(tee.color) }) {
                                    HStack {
                                        Circle()
                                            .fill(colorForTee(tee.color))
                                            .frame(width: 13, height: 13)
                                        Text(tee.color.capitalized)
                                    }
                                }
                            }
                        }
                    }
                    .frame(minWidth: 38)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.gray)
                    .cornerRadius(6)
                    // Badge HCE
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
                }
            }
            Spacer()
        }
    }
} 