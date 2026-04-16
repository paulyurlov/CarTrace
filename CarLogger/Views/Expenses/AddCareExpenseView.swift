import SwiftUI
import SwiftData

struct AddSubcategoryExpenseView: View {
    @Bindable var car: Car
    let category: ExpenseCategory
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var selectedSubcategory: String
    @State private var customSubcategory = ""
    @State private var customIcon = "car.fill"
    @State private var isCustom = false
    @State private var amount = ""
    @State private var mileage = ""
    @State private var date = Date()
    @State private var note = ""
    @State private var subcategoryToDelete: String?
    @State private var showingDeleteAlert = false

    init(car: Car, category: ExpenseCategory) {
        self.car = car
        self.category = category
        _selectedSubcategory = State(initialValue: category.defaultSubcategories.first ?? "")
    }

    private var availableSubcategories: [String] {
        SubcategoryHelper.allSubcategories(for: category, from: car.expenses)
    }

    private var resolvedSubcategory: String {
        isCustom ? customSubcategory.trimmingCharacters(in: .whitespaces) : selectedSubcategory
    }

    private var affectedCount: Int {
        guard let sub = subcategoryToDelete else { return 0 }
        return car.expenses.filter { $0.expenseCategory == category && $0.subcategory == sub }.count
    }

    var body: some View {
        NavigationStack {
            Form {
                subcategorySection
                if isCustom {
                    iconPickerSection
                }
                amountSection
                detailsSection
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
                        .disabled(amount.isEmpty || resolvedSubcategory.isEmpty)
                }
            }
            .alert("Удалить категорию «\(subcategoryToDelete ?? "")»?", isPresented: $showingDeleteAlert) {
                Button("Удалить", role: .destructive) {
                    deleteSubcategory()
                }
                Button("Отмена", role: .cancel) {
                    subcategoryToDelete = nil
                }
            } message: {
                if affectedCount > 0 {
                    Text("Записи (\(affectedCount) шт.) будут перенесены в категорию «Другое»")
                } else {
                    Text("Категория будет удалена")
                }
            }
        }
    }

    private var subcategorySection: some View {
        Section("Тип") {
            ForEach(availableSubcategories, id: \.self) { sub in
                Button {
                    isCustom = false
                    selectedSubcategory = sub
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: SubcategoryHelper.icon(for: sub, car: car))
                            .font(.system(size: 14))
                            .foregroundStyle(category.color)
                            .frame(width: 28, height: 28)
                            .background(category.color.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

                        Text(sub)
                            .foregroundStyle(.primary)

                        Spacer()

                        if !isCustom && selectedSubcategory == sub {
                            Image(systemName: "checkmark")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.accent)
                        }
                    }
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    if SubcategoryHelper.isCustom(sub, for: category) {
                        Button(role: .destructive) {
                            subcategoryToDelete = sub
                            showingDeleteAlert = true
                        } label: {
                            Label("Удалить", systemImage: "trash")
                        }
                    }
                }
            }

            Button {
                isCustom = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(category.color)
                        .frame(width: 28, height: 28)
                        .background(category.color.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

                    Text("Своя категория")
                        .foregroundStyle(.primary)

                    Spacer()

                    if isCustom {
                        Image(systemName: "checkmark")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.accent)
                    }
                }
            }

            if isCustom {
                TextField("Название категории", text: $customSubcategory)
                    .textInputAutocapitalization(.sentences)
            }
        }
    }

    private var iconPickerSection: some View {
        Section("Иконка") {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 6), spacing: 12) {
                ForEach(SubcategoryHelper.iconPalette, id: \.self) { icon in
                    Button {
                        customIcon = icon
                    } label: {
                        Image(systemName: icon)
                            .font(.system(size: 18))
                            .foregroundStyle(customIcon == icon ? .white : category.color)
                            .frame(width: 40, height: 40)
                            .background {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(customIcon == icon ? category.color : category.color.opacity(0.1))
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var amountSection: some View {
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
    }

    private var detailsSection: some View {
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

    private var noteSection: some View {
        Section("Заметка") {
            TextField("Комментарий...", text: $note, axis: .vertical)
                .lineLimit(2...5)
        }
    }

    private func deleteSubcategory() {
        guard let sub = subcategoryToDelete else { return }
        let affected = car.expenses.filter { $0.expenseCategory == category && $0.subcategory == sub }
        for expense in affected {
            expense.subcategory = SubcategoryHelper.fallbackSubcategory
        }
        if selectedSubcategory == sub {
            selectedSubcategory = category.defaultSubcategories.first ?? SubcategoryHelper.fallbackSubcategory
            isCustom = false
        }
        subcategoryToDelete = nil
    }

    private func save() {
        let parsedAmount = Double(amount.replacingOccurrences(of: ",", with: ".")) ?? 0
        let parsedMileage = Int(mileage) ?? 0

        if isCustom && !resolvedSubcategory.isEmpty {
            car.setCustomIcon(customIcon, for: resolvedSubcategory)
        }

        let expense = ExpenseRecord(
            category: category,
            subcategory: resolvedSubcategory,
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
