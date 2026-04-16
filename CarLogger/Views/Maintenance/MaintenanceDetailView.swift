import SwiftUI

struct MaintenanceDetailView: View {
    let expense: ExpenseRecord

    var body: some View {
        List {
            Section {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Общая стоимость")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(FormattingHelper.formatCurrency(expense.amount))
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                    }
                    Spacer()
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(.red)
                        .frame(width: 52, height: 52)
                        .background(Color.red.opacity(0.1))
                        .clipShape(Circle())
                }
            }

            Section("Информация") {
                LabeledContent("Дата", value: expense.date.formatted(date: .long, time: .omitted))
                if expense.mileage > 0 {
                    LabeledContent("Пробег", value: FormattingHelper.formatMileage(expense.mileage))
                }
            }

            if !expense.note.isEmpty {
                Section("Описание") {
                    Text(expense.note)
                        .font(.body)
                }
            }

            if !expense.replacedParts.isEmpty {
                Section("Замененные детали") {
                    ForEach(expense.replacedParts) { part in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(part.name)
                                    .font(.subheadline.weight(.medium))
                                if part.quantity > 1 {
                                    Text("Кол-во: \(part.quantity)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Text(FormattingHelper.formatCurrency(part.price * Double(part.quantity)))
                                .font(.subheadline.weight(.semibold))
                        }
                        .padding(.vertical, 2)
                    }

                    HStack {
                        Text("Итого за детали")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(FormattingHelper.formatCurrency(expense.partsTotal))
                            .font(.subheadline.weight(.semibold))
                    }
                }
            }
        }
        .navigationTitle("Ремонт/ТО")
        .navigationBarTitleDisplayMode(.inline)
    }
}
