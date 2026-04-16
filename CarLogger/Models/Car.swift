import Foundation
import SwiftData

@Model
final class Car {
    var make: String
    var model: String
    var year: Int
    var licensePlate: String
    var vin: String
    var color: String
    var fuelType: String
    var engineVolume: String
    var currentMileage: Int
    var photoData: Data?
    var dateAdded: Date
    var summaryCardCategories: String = "Ремонт,ТО"

    @Relationship(deleteRule: .cascade, inverse: \ExpenseRecord.car)
    var expenses: [ExpenseRecord] = []

    init(
        make: String = "",
        model: String = "",
        year: Int = Calendar.current.component(.year, from: Date()),
        licensePlate: String = "",
        vin: String = "",
        color: String = "",
        fuelType: String = "Бензин",
        engineVolume: String = "",
        currentMileage: Int = 0,
        photoData: Data? = nil
    ) {
        self.make = make
        self.model = model
        self.year = year
        self.licensePlate = licensePlate
        self.vin = vin
        self.color = color
        self.fuelType = fuelType
        self.engineVolume = engineVolume
        self.currentMileage = currentMileage
        self.photoData = photoData
        self.dateAdded = Date()
    }

    var displayName: String {
        "\(make) \(model)"
    }

    var totalExpenses: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    func expenses(for category: ExpenseCategory) -> [ExpenseRecord] {
        expenses.filter { $0.category == category.rawValue }
    }

    func totalExpenses(for category: ExpenseCategory) -> Double {
        expenses(for: category).reduce(0) { $0 + $1.amount }
    }

    var selectedSummaryCategories: Set<ExpenseCategory> {
        get {
            let names = summaryCardCategories.split(separator: ",").map(String.init)
            return Set(names.compactMap { ExpenseCategory(rawValue: $0) })
        }
        set {
            summaryCardCategories = newValue.map(\.rawValue).sorted().joined(separator: ",")
        }
    }

    var summaryCardTotal: Double {
        selectedSummaryCategories.reduce(0) { $0 + totalExpenses(for: $1) }
    }

    static let fixedStatCategories: Set<ExpenseCategory> = [.fuel]
}
