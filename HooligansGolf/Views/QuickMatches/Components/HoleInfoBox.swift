import SwiftUI

struct HoleInfoBox: View {
    let currentHole: GolfCourse.Hole
    let teeColors: [(name: String, color: Color, distance: Int)]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Par")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    Text("\(currentHole.par)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.primary)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("HCP")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    Text("\(currentHole.handicapIndex)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.primary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Distancias")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    HStack(spacing: 6) {
                        ForEach(Array(teeColors.enumerated()), id: \.offset) { idx, tee in
                            HStack(spacing: 2) {
                                Circle()
                                    .fill(tee.color)
                                    .frame(width: 10, height: 10)
                                Text("\(tee.distance)m")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
} 