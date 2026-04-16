import SwiftUI
import SwiftData

struct PartEntry: Identifiable {
    let id = UUID()
    var name: String = ""
    var price: String = ""
    var quantity: String = "1"
}

struct AddMaintenanceView: View {
    let car: Car
    let category: ExpenseCategory
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var amount = ""
    @State private var mileage = ""
    @State private var date = Date()
    @State private var note = ""
    @State private var parts: [PartEntry] = [PartEntry()]

    private var partsTotal: Double {
        parts.reduce(0) { sum, part in
            let price = Double(part.price.replacingOccurrences(of: ",", with: ".")) ?? 0
            let qty = Double(part.quantity) ?? 1
            return sum + price * qty
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                summarySection
                dateAndMileageSection
                partsSection
                noteSection
            }
            .navigationTitle(category.rawValue)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") { save() }
                        .fontWeight(.semibold)
                        .disabled(amount.isEmpty && partsTotal == 0)
                }
            }
        }
    }

    private var summarySection: some View {
        Section {
            HStack {
                TextField("Общая сумма", text: $amount)
                    .keyboardType(.decimalPad)
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                Text("₽")
                    .font(.system(size: 24, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            if partsTotal > 0 {
                HStack {
                    Text("Сумма деталей")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(FormattingHelper.formatCurrency(partsTotal))
                        .foregroundStyle(.secondary)
                }
                .font(.subheadline)
            }
        } header: {
            Text("Стоимость")
        }
    }

    private var dateAndMileageSection: some View {
        Section("Детали") {
            DatePicker("Дата", selection: $date, displayedComponents: .date)
            HStack {
                Image(systemName: "gauge.open.with.lines.needle.33percent")
                    .foregroundStyle(.secondary)
                TextField("Пробег (км)", text: $mileage)
                    .keyboardType(.numberPad)
            }
        }
    }

    private var partsSection: some View {
        Section {
            ForEach($parts) { $part in
                VStack(spacing: 8) {
                    TextField("Название детали", text: $part.name)
                    HStack(spacing: 12) {
                        HStack {
                            TextField("Цена", text: $part.price)
                                .keyboardType(.decimalPad)
                            Text("₽")
                                .foregroundStyle(.secondary)
                        }
                        HStack {
                            Text("×")
                                .foregroundStyle(.secondary)
                            TextField("Кол-во", text: $part.quantity)
                                .keyboardType(.numberPad)
                                .frame(width: 50)
                        }
                    }
                    .font(.subheadline)
                }
                .padding(.vertical, 4)
            }
            .onDelete { indices in
                parts.remove(atOffsets: indices)
                if parts.isEmpty { parts.append(PartEntry()) }
            }

            Button {
                parts.append(PartEntry())
            } label: {
                Label("Добавить деталь", systemImage: "plus.circle")
            }
        } header: {
            Text("Замененные детали")
        }
    }

    private var noteSection: some View {
        Section("Описание работ") {
            TextField("Что было сделано...", text: $note, axis: .vertical)
                .lineLimit(3...8)
        }
    }

    private func save() {
        let parsedAmount = Double(amount.replacingOccurrences(of: ",", with: ".")) ?? partsTotal
        let parsedMileage = Int(mileage) ?? 0

        let expense = ExpenseRecord(
            category: category,
            amount: parsedAmount,
            mileage: parsedMileage,
            date: date,
            note: note.trimmingCharacters(in: .whitespaces),
            car: car
        )
        modelContext.insert(expense)

        for part in parts where !part.name.isEmpty {
            let mp = MaintenancePart(
                name: part.name.trimmingCharacters(in: .whitespaces),
                price: Double(part.price.replacingOccurrences(of: ",", with: ".")) ?? 0,
                quantity: Int(part.quantity) ?? 1,
                expense: expense
            )
            modelContext.insert(mp)
        }

        if parsedMileage > car.currentMileage {
            car.currentMileage = parsedMileage
        }

        dismiss()
    }
}
