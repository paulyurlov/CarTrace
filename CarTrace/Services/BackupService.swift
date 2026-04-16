import Foundation
import SwiftData

struct BackupFile: Codable {
    let version: Int
    let date: Date
    let cars: [CarBackup]
}

struct CarBackup: Codable {
    let make: String
    let model: String
    let year: Int
    let licensePlate: String
    let vin: String
    let color: String
    let fuelType: String
    let engineVolume: String
    let currentMileage: Int
    let photoBase64: String?
    let dateAdded: Date
    let summaryCardCategories: String
    let customSubcategoryIcons: String
    let customDetails: String
    let visibleHeaderDetails: String
    let categoryOrder: String
    let expenses: [ExpenseBackup]
}

struct ExpenseBackup: Codable {
    let category: String
    let subcategory: String
    let amount: Double
    let mileage: Int
    let date: Date
    let note: String
    let parts: [PartBackup]
}

struct PartBackup: Codable {
    let name: String
    let price: Double
    let quantity: Int
}

enum BackupService {

    static func exportBackup(cars: [Car]) throws -> Data {
        let carBackups = cars.map { car in
            let expenseBackups = car.expenses.map { expense in
                let partBackups = expense.replacedParts.map { part in
                    PartBackup(name: part.name, price: part.price, quantity: part.quantity)
                }
                return ExpenseBackup(
                    category: expense.category,
                    subcategory: expense.subcategory,
                    amount: expense.amount,
                    mileage: expense.mileage,
                    date: expense.date,
                    note: expense.note,
                    parts: partBackups
                )
            }
            return CarBackup(
                make: car.make,
                model: car.model,
                year: car.year,
                licensePlate: car.licensePlate,
                vin: car.vin,
                color: car.color,
                fuelType: car.fuelType,
                engineVolume: car.engineVolume,
                currentMileage: car.currentMileage,
                photoBase64: car.photoData?.base64EncodedString(),
                dateAdded: car.dateAdded,
                summaryCardCategories: car.summaryCardCategories,
                customSubcategoryIcons: car.customSubcategoryIcons,
                customDetails: car.customDetails,
                visibleHeaderDetails: car.visibleHeaderDetails,
                categoryOrder: car.categoryOrder,
                expenses: expenseBackups
            )
        }

        let backup = BackupFile(version: 1, date: Date(), cars: carBackups)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(backup)
    }

    static func importBackup(data: Data, into context: ModelContext) throws {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let backup = try decoder.decode(BackupFile.self, from: data)

        let fetchDescriptor = FetchDescriptor<Car>()
        let existingCars = try context.fetch(fetchDescriptor)
        for car in existingCars {
            context.delete(car)
        }

        for carBackup in backup.cars {
            let car = Car(
                make: carBackup.make,
                model: carBackup.model,
                year: carBackup.year,
                licensePlate: carBackup.licensePlate,
                vin: carBackup.vin,
                color: carBackup.color,
                fuelType: carBackup.fuelType,
                engineVolume: carBackup.engineVolume,
                currentMileage: carBackup.currentMileage,
                photoData: carBackup.photoBase64.flatMap { Data(base64Encoded: $0) }
            )
            car.dateAdded = carBackup.dateAdded
            car.summaryCardCategories = carBackup.summaryCardCategories
            car.customSubcategoryIcons = carBackup.customSubcategoryIcons
            car.customDetails = carBackup.customDetails
            car.visibleHeaderDetails = carBackup.visibleHeaderDetails
            car.categoryOrder = carBackup.categoryOrder

            context.insert(car)

            for expenseBackup in carBackup.expenses {
                let category = ExpenseCategory.resolve(rawValue: expenseBackup.category)
                let expense = ExpenseRecord(
                    category: category,
                    subcategory: expenseBackup.subcategory,
                    amount: expenseBackup.amount,
                    mileage: expenseBackup.mileage,
                    date: expenseBackup.date,
                    note: expenseBackup.note,
                    car: car
                )
                expense.category = expenseBackup.category
                context.insert(expense)

                for partBackup in expenseBackup.parts {
                    let part = MaintenancePart(
                        name: partBackup.name,
                        price: partBackup.price,
                        quantity: partBackup.quantity,
                        expense: expense
                    )
                    context.insert(part)
                }
            }
        }

        try context.save()
    }
}
