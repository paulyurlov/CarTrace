import SwiftUI
import SwiftData

@main
struct CarLoggerApp: App {
    var body: some Scene {
        WindowGroup {
            GarageView()
        }
        .modelContainer(for: [Car.self, ExpenseRecord.self, MaintenancePart.self])
    }
}
