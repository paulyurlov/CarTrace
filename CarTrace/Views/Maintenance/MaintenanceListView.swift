import SwiftUI
import SwiftData

struct MaintenanceListView: View {
    @Bindable var car: Car
    let category: ExpenseCategory
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddMaintenance = false

    private var maintenanceRecords: [ExpenseRecord] {
        car.expenses(for: category).sorted { $0.date > $1.date }
    }

    var body: some View {
        List {
            ForEach(maintenanceRecords) { record in
                NavigationLink {
                    MaintenanceDetailView(expense: record)
                } label: {
                    maintenanceRow(record)
                }
            }
            .onDelete(perform: deleteRecords)
        }
        .navigationTitle(category.rawValue)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingAddMaintenance = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                }
            }
        }
        .sheet(isPresented: $showingAddMaintenance) {
            AddMaintenanceView(car: car, category: category)
        }
        .overlay {
            if maintenanceRecords.isEmpty {
                ContentUnavailableView {
                    Label("Нет записей", systemImage: category.icon)
                } description: {
                    Text("Добавьте запись в категории \"\(category.rawValue)\"")
                }
            }
        }
    }

    private func maintenanceRow(_ record: ExpenseRecord) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(record.note.isEmpty ? category.rawValue : record.note)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                Spacer()
                Text(FormattingHelper.formatCurrency(record.amount))
                    .font(.subheadline.weight(.semibold))
            }

            HStack(spacing: 8) {
                Label(record.date.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                if record.mileage > 0 {
                    Label(FormattingHelper.formatMileage(record.mileage), systemImage: "gauge.open.with.lines.needle.33percent")
                }
                if !record.replacedParts.isEmpty {
                    Label("\(record.replacedParts.count) дет.", systemImage: "gearshape.2")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }

    private func deleteRecords(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(maintenanceRecords[index])
        }
    }
}
