import SwiftUI

func colorForTee(_ color: String) -> Color {
    switch color.lowercased() {
    case "amarillas", "amarillo": return Color.yellow
    case "blancas", "blanco": return Color.white
    case "azules", "azul": return Color.blue
    case "rojas", "rojo": return Color.red
    case "negras", "negro": return Color.black
    case "verdes", "verde": return Color.green
    case "naranjas", "naranja": return Color.orange
    default: return AppColors.primary
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape( RoundedCorner(radius: radius, corners: corners) )
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
} 