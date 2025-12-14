import SwiftUI

struct ScoreInputView: View {
    var initialScore: Int
    var onScoreSelected: (Int) -> Void
    var onCancel: () -> Void
    @State private var selectedScore: Int? = nil
    @Environment(\.presentationMode) var presentationMode
    
    private let numbers = [1,2,3,4,5,6,7,8,9]
    private let maxScore = 20
    
    var body: some View {
        VStack(spacing: 24) {
            Text("Introduce el número de golpes para este hoyo:")
                .font(.headline)
                .multilineTextAlignment(.center)
            VStack(spacing: 12) {
                ForEach(0..<3) { row in
                    HStack(spacing: 12) {
                        ForEach(0..<3) { col in
                            let num = numbers[row * 3 + col]
                            Button(action: {
                                selectedScore = num
                            }) {
                                Text("\(num)")
                                    .font(.title)
                                    .frame(width: 70, height: 50)
                                    .background(selectedScore == num ? Color.blue.opacity(0.2) : Color.white)
                                    .foregroundColor(.black)
                                    .cornerRadius(10)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(selectedScore == num ? Color.blue : Color.gray.opacity(0.3), lineWidth: 2)
                                    )
                            }
                        }
                    }
                }
                HStack(spacing: 12) {
                    Button(action: {
                        // 10+
                        if let score = selectedScore, score >= 10 {
                            // No hacer nada si ya es 10+
                        } else {
                            selectedScore = 10
                        }
                    }) {
                        Text("10+")
                            .font(.title3)
                            .frame(width: 70, height: 50)
                            .background(selectedScore != nil && selectedScore! >= 10 ? Color.orange.opacity(0.2) : Color.white)
                            .foregroundColor(.orange)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(selectedScore != nil && selectedScore! >= 10 ? Color.orange : Color.gray.opacity(0.3), lineWidth: 2)
                            )
                    }
                    Button(action: {
                        // Borrar
                        selectedScore = nil
                    }) {
                        Text("-")
                            .font(.title)
                            .frame(width: 152, height: 50)
                            .background(Color.white)
                            .foregroundColor(.gray)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                            )
                    }
                }
            }
            HStack(spacing: 20) {
                Button("Cancelar") {
                    presentationMode.wrappedValue.dismiss()
                    onCancel()
                }
                .foregroundColor(.red)
                Button("Guardar") {
                    if let score = selectedScore, score > 0 && score <= maxScore {
                        presentationMode.wrappedValue.dismiss()
                        onScoreSelected(score)
                    }
                }
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 10)
                .background((selectedScore ?? 0) > 0 && (selectedScore ?? 0) <= maxScore ? AppColors.primary : Color.gray)
                .cornerRadius(8)
                .disabled(selectedScore == nil || selectedScore! <= 0 || selectedScore! > maxScore)
            }
        }
        .padding(32)
        .background(Color.white)
        .cornerRadius(18)
        .shadow(radius: 16)
        .onAppear {
            if initialScore > 0 {
                selectedScore = initialScore
            }
        }
    }
} 