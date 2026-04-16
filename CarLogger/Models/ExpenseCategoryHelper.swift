import SwiftUI

extension ExpenseCategory {
    var icon: String {
        switch self {
        case .osago: return "shield.checkered"
        case .kasko: return "shield.lefthalf.filled"
        case .fuel: return "fuelpump.fill"
        case .care: return "sparkles"
        case .repair: return "wrench.and.screwdriver.fill"
        case .service: return "gearshape.2.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .osago: return .blue
        case .kasko: return .indigo
        case .fuel: return .orange
        case .care: return .cyan
        case .repair: return .red
        case .service: return .purple
        case .other: return .gray
        }
    }
}

struct SubcategoryHelper {
    static let fallbackSubcategory = "Другое"

    static func icon(for subcategory: String) -> String {
        switch subcategory {
        case "Мойка": return "drop.fill"
        case "Шиномонтаж": return "circle.circle"
        case "Парковка": return "p.circle.fill"
        case "Платная дорога": return "road.lanes"
        case "Другое": return "questionmark.circle"
        default: return "tag.fill"
        }
    }

    static func isCustom(_ subcategory: String, for category: ExpenseCategory) -> Bool {
        !category.defaultSubcategories.contains(subcategory) && subcategory != fallbackSubcategory
    }

    static func allSubcategories(for category: ExpenseCategory, from expenses: [ExpenseRecord]) -> [String] {
        let used = Set(
            expenses
                .filter { $0.expenseCategory == category && !$0.subcategory.isEmpty }
                .map { $0.subcategory }
        )
        var result = category.defaultSubcategories
        for sub in used.sorted() where !result.contains(sub) {
            result.append(sub)
        }
        return result
    }
}
