import Foundation
import SwiftData

enum ExpenseCategory: String, CaseIterable, Codable {
    case osago = "ОСАГО"
    case kasko = "КАСКО"
    case fuel = "Топливо"
    case carWash = "Мойка"
    case repair = "Ремонт"
    case service = "ТО"

    var hasParts: Bool {
        self == .repair || self == .service
    }
}

@Model
final class ExpenseRecord {
    var category: String
    var amount: Double
    var mileage: Int
    var date: Date
    var note: String
    var car: Car?

    @Relationship(deleteRule: .cascade, inverse: \MaintenancePart.expense)
    var replacedParts: [MaintenancePart] = []

    init(
        category: ExpenseCategory = .fuel,
        amount: Double = 0,
        mileage: Int = 0,
        date: Date = Date(),
        note: String = "",
        car: Car? = nil
    ) {
        self.category = category.rawValue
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
}
