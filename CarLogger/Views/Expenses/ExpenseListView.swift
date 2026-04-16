import SwiftUI
import SwiftData

struct ExpenseListView: View {
    @Bindable var car: Car
    let category: ExpenseCategory
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddExpense = false

    private var filteredExpenses: [ExpenseRecord] {
        car.expenses(for: category).sorted { $0.date > $1.date }
    }

    private var totalAmount: Double {
        filteredExpenses.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        List {
            Section {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Итого")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(FormattingHelper.formatCurrency(totalAmount))
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                    }
                    Spacer()
                    Image(systemName: category.icon)
                        .font(.system(size: 28))
                        .foregroundStyle(category.color)
                        .frame(width: 52, height: 52)
                        .background(category.color.opacity(0.1))
                        .clipShape(Circle())
                }
                .listRowBackground(Color.clear)
            }

            if filteredExpenses.isEmpty {
                Section {
                    ContentUnavailableView {
                        Label("Нет записей", systemImage: category.icon)
                    } description: {
                        Text("Добавьте первую запись в категории \"\(category.rawValue)\"")
                    }
                    .listRowBackground(Color.clear)
                }
            } else {
                Section("Записи") {
                    ForEach(filteredExpenses) { expense in
                        if category.hasParts {
                            NavigationLink {
                                MaintenanceDetailView(expense: expense)
                            } label: {
                                ExpenseRowView(expense: expense)
                            }
                        } else {
                            ExpenseRowView(expense: expense)
                        }
                    }
                    .onDelete(perform: deleteExpenses)
                }
            }
        }
        .navigationTitle(category.rawValue)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingAddExpense = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                }
            }
        }
        .sheet(isPresented: $showingAddExpense) {
            if category.hasParts {
                AddMaintenanceView(car: car, category: category)
            } else if category.hasSubcategories {
                AddSubcategoryExpenseView(car: car, category: category)
            } else {
                AddExpenseView(car: car, preselectedCategory: category)
            }
        }
    }

    private func deleteExpenses(at offsets: IndexSet) {
        for index in offsets {
            let expense = filteredExpenses[index]
            modelContext.delete(expense)
        }
    }
}
