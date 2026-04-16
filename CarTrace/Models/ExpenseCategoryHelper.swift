import SwiftUI

extension ExpenseCategory {
    var icon: String {
        switch self {
        case .fuel: return "fuelpump.fill"
        case .care: return "sparkles"
        case .repair: return "wrench.and.screwdriver.fill"
        case .service: return "gearshape.2.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }

    var color: Color {
        switch self {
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

    static let iconPalette: [String] = [
        "car.fill",
        "car.side.fill",
        "key.fill",
        "lock.fill",
        "lightbulb.fill",
        "battery.100percent",
        "bolt.fill",
        "steeringwheel",
        "oilcan.fill",
        "fanblades.fill",
        "paintbrush.fill",
        "star.fill",
        "wrench.fill",
        "hammer.fill",
        "leaf.fill",
        "mappin.circle.fill",
        "flag.checkered",
        "horn.fill",
        "snowflake",
        "sun.max.fill",
        "thermometer.medium",
        "camera.fill",
        "shield.fill",
        "bell.fill",
    ]

    static let builtInIcons: [String: String] = [
        "ОСАГО": "shield.checkered",
        "КАСКО": "shield.lefthalf.filled",
        "Мойка": "drop.fill",
        "Шиномонтаж": "circle.circle",
        "Парковка": "p.circle.fill",
        "Платная дорога": "road.lanes",
        "Другое": "questionmark.circle",
    ]

    static func icon(for subcategory: String, car: Car? = nil) -> String {
        if let builtIn = builtInIcons[subcategory] {
            return builtIn
        }
        if let car, let custom = car.customIcon(for: subcategory) {
            return custom
        }
        return "tag.fill"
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
