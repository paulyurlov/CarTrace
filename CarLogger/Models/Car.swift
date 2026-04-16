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
    var customSubcategoryIcons: String = ""
    var customDetails: String = ""
    var visibleHeaderDetails: String = "Гос. номер,Тип топлива"
    var categoryOrder: String = ""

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
        expenses.filter { $0.expenseCategory == category }
    }

    func totalExpenses(for category: ExpenseCategory) -> Double {
        expenses(for: category).reduce(0) { $0 + $1.amount }
    }

    var orderedCategories: [ExpenseCategory] {
        if categoryOrder.isEmpty {
            return ExpenseCategory.allCases
        }
        let names = categoryOrder.split(separator: ",").map(String.init)
        var result = names.compactMap { ExpenseCategory(rawValue: $0) }
        for cat in ExpenseCategory.allCases where !result.contains(cat) {
            result.append(cat)
        }
        return result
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

    func customIcon(for subcategory: String) -> String? {
        for pair in customSubcategoryIcons.split(separator: "|") {
            let parts = pair.split(separator: ":", maxSplits: 1)
            if parts.count == 2 && String(parts[0]) == subcategory {
                return String(parts[1])
            }
        }
        return nil
    }

    func setCustomIcon(_ icon: String, for subcategory: String) {
        var map = iconMap
        map[subcategory] = icon
        customSubcategoryIcons = map.map { "\($0.key):\($0.value)" }.sorted().joined(separator: "|")
    }

    var parsedCustomDetails: [(key: String, value: String)] {
        guard !customDetails.isEmpty else { return [] }
        return customDetails.split(separator: "|").compactMap { pair in
            let parts = pair.split(separator: ":", maxSplits: 1)
            guard parts.count == 2 else { return nil }
            return (key: String(parts[0]), value: String(parts[1]))
        }
    }

    func setCustomDetails(_ details: [(key: String, value: String)]) {
        let filtered = details.filter { !$0.key.isEmpty && !$0.value.isEmpty }
        customDetails = filtered.map { "\($0.key):\($0.value)" }.joined(separator: "|")
    }

    static let builtInDetailKeys = ["Гос. номер", "Год", "Тип топлива"]

    var allDetailKeys: [String] {
        Self.builtInDetailKeys + parsedCustomDetails.map(\.key)
    }

    var visibleHeaderSet: Set<String> {
        get {
            Set(visibleHeaderDetails.split(separator: ",").map(String.init))
        }
        set {
            visibleHeaderDetails = newValue.sorted().joined(separator: ",")
        }
    }

    func builtInDetailValue(for key: String) -> String? {
        switch key {
        case "Гос. номер": return licensePlate.isEmpty ? nil : licensePlate
        case "Год": return String(year)
        case "Тип топлива": return fuelType.isEmpty ? nil : fuelType
        default: return nil
        }
    }

    var visibleDetails: [(key: String, value: String)] {
        let visible = visibleHeaderSet
        var result: [(key: String, value: String)] = []
        for key in Self.builtInDetailKeys where visible.contains(key) {
            if let val = builtInDetailValue(for: key) {
                result.append((key: key, value: val))
            }
        }
        for detail in parsedCustomDetails where visible.contains(detail.key) {
            result.append(detail)
        }
        return result
    }

    private var iconMap: [String: String] {
        var result: [String: String] = [:]
        for pair in customSubcategoryIcons.split(separator: "|") {
            let parts = pair.split(separator: ":", maxSplits: 1)
            if parts.count == 2 {
                result[String(parts[0])] = String(parts[1])
            }
        }
        return result
    }
}
