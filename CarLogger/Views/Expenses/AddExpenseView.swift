import SwiftUI
import SwiftData

struct AddExpenseView: View {
    let car: Car
    var preselectedCategory: ExpenseCategory?

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var category: ExpenseCategory
    @State private var amount = ""
    @State private var mileage = ""
    @State private var date = Date()
    @State private var note = ""

    private var simpleCategories: [ExpenseCategory] {
        ExpenseCategory.allCases.filter { !$0.hasParts && !$0.hasSubcategories }
    }

    init(car: Car, preselectedCategory: ExpenseCategory? = nil) {
        self.car = car
        self.preselectedCategory = preselectedCategory
        let initial = preselectedCategory ?? .fuel
        let fallback: ExpenseCategory = (initial.hasParts || initial.hasSubcategories) ? .fuel : initial
        _category = State(initialValue: fallback)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Категория") {
                    Picker("Категория", selection: $category) {
                        ForEach(simpleCategories, id: \.self) { cat in
                            Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Сумма") {
                    HStack {
                        TextField("0", text: $amount)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 24, weight: .semibold, design: .rounded))
                        Text("₽")
                            .font(.system(size: 24, weight: .medium, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Детали") {
                    DatePicker("Дата", selection: $date, displayedComponents: .date)
                    HStack {
                        Image(systemName: "gauge.open.with.lines.needle.33percent")
                            .foregroundStyle(.secondary)
                        TextField("Пробег (км)", text: $mileage)
                            .keyboardType(.numberPad)
                    }
                }

                Section("Заметка") {
                    TextField("Комментарий...", text: $note, axis: .vertical)
                        .lineLimit(2...5)
                }
            }
            .navigationTitle("Новая запись")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") { save() }
                        .fontWeight(.semibold)
                        .disabled(amount.isEmpty)
                }
            }
        }
    }

    private func save() {
        let parsedAmount = Double(amount.replacingOccurrences(of: ",", with: ".")) ?? 0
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

        if parsedMileage > car.currentMileage {
            car.currentMileage = parsedMileage
        }

        dismiss()
    }
}
