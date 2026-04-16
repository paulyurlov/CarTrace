import SwiftUI

struct SummaryCardPickerView: View {
    @Bindable var car: Car
    @Environment(\.dismiss) private var dismiss

    private var selectableCategories: [ExpenseCategory] {
        ExpenseCategory.allCases.filter { !Car.fixedStatCategories.contains($0) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(selectableCategories, id: \.self) { category in
                        toggle(for: category)
                    }
                } footer: {
                    Text("Выберите категории для суммарного квадратика на экране автомобиля")
                }
            }
            .navigationTitle("Обслуживание")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func toggle(for category: ExpenseCategory) -> some View {
        let isOn = Binding<Bool>(
            get: { car.selectedSummaryCategories.contains(category) },
            set: { newValue in
                var current = car.selectedSummaryCategories
                if newValue {
                    current.insert(category)
                } else {
                    current.remove(category)
                }
                car.selectedSummaryCategories = current
            }
        )

        return Toggle(isOn: isOn) {
            HStack(spacing: 10) {
                Image(systemName: category.icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(category.color)
                    .frame(width: 30, height: 30)
                    .background(category.color.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                VStack(alignment: .leading, spacing: 1) {
                    Text(category.rawValue)
                        .font(.subheadline.weight(.medium))
                    Text(FormattingHelper.formatCurrency(car.totalExpenses(for: category)))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .tint(.purple)
    }
}
