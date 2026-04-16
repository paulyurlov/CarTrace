import Foundation
import SwiftData

enum ExpenseCategory: String, CaseIterable, Codable {
    case osago = "ОСАГО"
    case kasko = "КАСКО"
    case fuel = "Топливо"
    case care = "Обслуживание"
    case repair = "Ремонт"
    case service = "ТО"
    case other = "Прочее"

    var hasParts: Bool {
        self == .repair || self == .service
    }

    var hasSubcategories: Bool {
        self == .care || self == .other
    }

    var defaultSubcategories: [String] {
        switch self {
        case .care: return ["Мойка", "Шиномонтаж", "Другое"]
        case .other: return ["Парковка", "Платная дорога", "Другое"]
        default: return []
        }
    }
}

@Model
final class ExpenseRecord {
    var category: String
    var subcategory: String = ""
    var amount: Double
    var mileage: Int
    var date: Date
    var note: String
    var car: Car?

    @Relationship(deleteRule: .cascade, inverse: \MaintenancePart.expense)
    var replacedParts: [MaintenancePart] = []

    init(
        category: ExpenseCategory = .fuel,
        subcategory: String = "",
        amount: Double = 0,
        mileage: Int = 0,
        date: Date = Date(),
        note: String = "",
        car: Car? = nil
    ) {
        self.category = category.rawValue
        self.subcategory = subcategory
        self.amount = amount
        self.mileage = mileage
        self.date = date
        self.note = note
        self.car = car
    }

    var expenseCategory: ExpenseCategory {
        get { ExpenseCategory(rawValue: category) ?? .fuel }
        set { category = newValue.rawValue }
    }

    var isMaintenance: Bool {
        expenseCategory.hasParts
    }

    var partsTotal: Double {
        replacedParts.reduce(0) { $0 + $1.price * Double($1.quantity) }
    }

    var displayTitle: String {
        if !subcategory.isEmpty {
            return subcategory
        }
        return expenseCategory.rawValue
    }
}
