import SwiftUI

extension ExpenseCategory {
    var icon: String {
        switch self {
        case .osago: return "shield.checkered"
        case .kasko: return "shield.lefthalf.filled"
        case .fuel: return "fuelpump.fill"
        case .carWash: return "drop.fill"
        case .repair: return "wrench.and.screwdriver.fill"
        case .service: return "gearshape.2.fill"
        }
    }

    var color: Color {
        switch self {
        case .osago: return .blue
        case .kasko: return .indigo
        case .fuel: return .orange
        case .carWash: return .cyan
        case .repair: return .red
        case .service: return .purple
        }
    }
}
