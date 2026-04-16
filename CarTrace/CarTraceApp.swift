import SwiftUI
import SwiftData

enum AppTheme: String, CaseIterable {
    case system = "Системная"
    case light = "Светлая"
    case dark = "Тёмная"

    var uiStyle: UIUserInterfaceStyle {
        switch self {
        case .system: return .unspecified
        case .light: return .light
        case .dark: return .dark
        }
    }

    var icon: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        }
    }

    static func apply(_ theme: AppTheme) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
        for window in windowScene.windows {
            window.overrideUserInterfaceStyle = theme.uiStyle
        }
    }
}

@main
struct CarTraceApp: App {
    @AppStorage("appTheme") private var appTheme: String = AppTheme.system.rawValue

    var body: some Scene {
        WindowGroup {
            GarageView()
                .onAppear {
                    AppTheme.apply(AppTheme(rawValue: appTheme) ?? .system)
                }
                .onChange(of: appTheme) { _, newValue in
                    AppTheme.apply(AppTheme(rawValue: newValue) ?? .system)
                }
        }
        .modelContainer(for: [Car.self, ExpenseRecord.self, MaintenancePart.self])
    }
}
