import SwiftUI
import SwiftData

@main
struct CarTraceApp: App {
    var body: some Scene {
        WindowGroup {
            GarageView()
        }
        .modelContainer(for: [Car.self, ExpenseRecord.self, MaintenancePart.self])
    }
}
