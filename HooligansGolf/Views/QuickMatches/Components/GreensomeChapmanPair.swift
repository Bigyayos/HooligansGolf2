import SwiftUI

struct GreensomeChapmanPair: View {
    let pair: [QuickMatch.Player]
    let pairScore: Int
    let onScoreTap: () -> Void
    let isWinning: Bool
    let course: GolfCourse?
    
    // Cálculo HCJ pareja Greensome Chapman: 60% del más bajo + 40% del más alto
    private var hcjPareja: Int {
        guard let course = course, pair.count == 2 else { return 0 }
        let hcj1 = HandicapCalculator.calculateHCJ(for: pair[0], course: course, mode: nil)
        let hcj2 = HandicapCalculator.calculateHCJ(for: pair[1], course: course, mode: nil)
        
        let menorHcj = min(hcj1, hcj2)
        let mayorHcj = max(hcj1, hcj2)
        
        return Int(round(Double(menorHcj) * 0.6 + Double(mayorHcj) * 0.4))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header con título "PAREJA" y HCJ
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .font(.caption)
                .foregroundColor(.white)
                        Text("PAREJA")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(AppColors.accent)
                    .cornerRadius(6)
                    
                    if let _ = course {
                        Text("HCJ: \(hcjPareja)")
                            .font(.caption2)
                            .fontWeight(.medium)
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                // Indicador de pareja ganadora
                if isWinning {
                    HStack(spacing: 4) {
                        Image(systemName: "crown.fill")
                            .font(.caption)
                            .foregroundColor(.yellow)
                        Text("LIDERANDO")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.success)
                    }
                    .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                    .background(AppColors.success.opacity(0.1))
                    .cornerRadius(6)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            
            // Información de los jugadores
            VStack(spacing: 12) {
                ForEach(Array(pair.enumerated()), id: \.offset) { index, player in
                    HStack(spacing: 12) {
                        // Número de jugador
                        Text("\(index + 1)")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(width: 20, height: 20)
                            .background(AppColors.primary)
                            .clipShape(Circle())
                        
                        // Nombre del jugador
                        Text(player.name)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        // Color de tee del jugador
                        if let teeColor = player.teeColor {
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(colorForTee(teeColor))
                                    .frame(width: 12, height: 12)
                                Text(teeColor.capitalized)
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(4)
                        }
                        
                        // HCJ individual
                        if let course = course {
                            let hcjIndividual = HandicapCalculator.calculateHCJ(for: player, course: course, mode: nil)
                            Text("HCJ: \(hcjIndividual)")
                                .font(.caption2)
                                .foregroundColor(.gray)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(4)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.vertical, 12)
            
            // Separador
            Divider()
                .padding(.horizontal, 16)
            
            // Score de la pareja - Destacado
            VStack(spacing: 8) {
                Text("SCORE DE PAREJA")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.gray)
                
                Button(action: onScoreTap) {
                    HStack(spacing: 8) {
                        Image(systemName: "golf.ball")
                            .font(.title2)
                            .foregroundColor(pairScore > 0 ? AppColors.primary : .gray)
                        
                        Text(pairScore > 0 ? "\(pairScore)" : "- -")
                            .font(.system(size: 28, weight: .bold, design: .monospaced))
                            .foregroundColor(pairScore > 0 ? AppColors.primary : .gray)
                        
                        Text("golpes")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(pairScore > 0 ? AppColors.primary.opacity(0.1) : Color.gray.opacity(0.1))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(pairScore > 0 ? AppColors.primary : Color.gray.opacity(0.3), lineWidth: 2)
                            )
                    )
                }
                .buttonStyle(PlainButtonStyle())
                
                Text("Toca para ingresar el score de la pareja")
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isWinning ? AppColors.success.opacity(0.05) : Color(.systemBackground))
        .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isWinning ? AppColors.success : Color.gray.opacity(0.2), lineWidth: isWinning ? 2 : 1)
                )
        )
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
} 