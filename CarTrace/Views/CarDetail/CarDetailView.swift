import SwiftUI
import SwiftData

struct CarDetailView: View {
    @Bindable var car: Car
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingAddExpense = false
    @State private var showingAddMaintenance = false
    @State private var showingAddCare = false
    @State private var selectedCategory: ExpenseCategory?
    @State private var showingEditCar = false
    @State private var showingDeleteAlert = false
    @State private var showingSummaryPicker = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                CarHeaderView(car: car)

                statsGrid

                categoriesSection

                recentExpensesSection
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
        .background(Color(.systemGray6))
        .navigationTitle(car.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button { showingEditCar = true } label: {
                        Label("Редактировать", systemImage: "pencil")
                    }
                    Button(role: .destructive) { showingDeleteAlert = true } label: {
                        Label("Удалить", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingAddExpense) {
            AddExpenseView(car: car, preselectedCategory: selectedCategory)
        }
        .sheet(isPresented: $showingAddMaintenance) {
            AddMaintenanceView(car: car, category: selectedCategory ?? .repair)
        }
        .sheet(isPresented: $showingAddCare) {
            AddSubcategoryExpenseView(car: car, category: selectedCategory ?? .care)
        }
        .sheet(isPresented: $showingEditCar) {
            EditCarView(car: car)
        }
        .alert("Удалить автомобиль?", isPresented: $showingDeleteAlert) {
            Button("Удалить", role: .destructive) {
                modelContext.delete(car)
                dismiss()
            }
            Button("Отмена", role: .cancel) { }
        } message: {
            Text("Все записи расходов для этого автомобиля будут удалены")
        }
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            StatCardView(
                title: "Всего расходов",
                value: FormattingHelper.formatCurrency(car.totalExpenses),
                icon: "creditcard.fill",
                color: .blue
            )
            StatCardView(
                title: "Пробег",
                value: FormattingHelper.formatMileage(car.currentMileage),
                icon: "gauge.open.with.lines.needle.33percent",
                color: .green
            )
            StatCardView(
                title: "Топливо",
                value: FormattingHelper.formatCurrency(car.totalExpenses(for: .fuel)),
                icon: ExpenseCategory.fuel.icon,
                color: ExpenseCategory.fuel.color
            )

            Button { showingSummaryPicker = true } label: {
                StatCardView(
                    title: "Обслуживание",
                    value: FormattingHelper.formatCurrency(car.summaryCardTotal),
                    icon: "checklist",
                    color: .purple
                )
                .overlay(alignment: .topTrailing) {
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.purple.opacity(0.6))
                        .padding(8)
                }
            }
            .buttonStyle(.plain)
        }
        .sheet(isPresented: $showingSummaryPicker) {
            SummaryCardPickerView(car: car)
                .presentationDetents([.medium])
        }
    }

    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Категории расходов")
                .font(.headline)

            VStack(spacing: 8) {
                ForEach(car.orderedCategories, id: \.self) { category in
                    NavigationLink {
                        ExpenseListView(car: car, category: category)
                    } label: {
                        categoryRow(category)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func categoryRow(_ category: ExpenseCategory) -> some View {
        HStack(spacing: 12) {
            Image(systemName: category.icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(category.color)
                .frame(width: 36, height: 36)
                .background(category.color.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            Text(category.rawValue)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)

            Spacer()

            Text(FormattingHelper.formatCurrency(car.totalExpenses(for: category)))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Image(systemName: "chevron.right")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(.tertiarySystemBackground))
                .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 1)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(.separator, lineWidth: 0.5)
        }
    }

    private func openAdd(for category: ExpenseCategory) {
        selectedCategory = category
        if category.hasParts {
            showingAddMaintenance = true
        } else if category.hasSubcategories {
            showingAddCare = true
        } else {
            showingAddExpense = true
        }
    }

    private var recentExpensesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Последние записи")
                    .font(.headline)
                Spacer()
                Menu {
                    ForEach(ExpenseCategory.allCases, id: \.self) { category in
                        Button {
                            openAdd(for: category)
                        } label: {
                            Label(category.rawValue, systemImage: category.icon)
                        }
                    }
                } label: {
                    Label("Добавить", systemImage: "plus")
                        .font(.subheadline.weight(.medium))
                }
            }

            let recent = car.expenses.sorted { $0.date > $1.date }.prefix(5)

            if recent.isEmpty {
                Text("Нет записей")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                VStack(spacing: 6) {
                    ForEach(Array(recent), id: \.self) { expense in
                        ExpenseRowView(expense: expense)
                    }
                }
            }
        }
    }
}
