import Foundation
import SwiftData

@Model
final class MaintenancePart {
    var name: String
    var price: Double
    var quantity: Int
    var expense: ExpenseRecord?

    init(name: String = "", price: Double = 0, quantity: Int = 1, expense: ExpenseRecord? = nil) {
        self.name = name
        self.price = price
        self.quantity = quantity
        self.expense = expense
    }
}
