import SwiftUI

struct ExpenseRowView: View {
    let expense: ExpenseRecord

    private var category: ExpenseCategory {
        expense.expenseCategory
    }

    private var rowIcon: String {
        if category.hasSubcategories && !expense.subcategory.isEmpty {
            return SubcategoryHelper.icon(for: expense.subcategory, car: expense.car)
        }
        return category.icon
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: rowIcon)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(category.color)
                .frame(width: 32, height: 32)
                .background(category.color.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(expense.displayTitle)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)

                HStack(spacing: 6) {
                    Text(expense.date, style: .date)
                    if expense.mileage > 0 {
                        Text("·")
                        Text(FormattingHelper.formatMileage(expense.mileage))
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                if !expense.note.isEmpty {
                    Text(expense.note)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 0)

            Text(FormattingHelper.formatCurrency(expense.amount))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
        }
        .padding(.vertical, 4)
    }
}
