import SwiftUI
import SwiftData

struct GarageView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Car.dateAdded, order: .reverse) private var cars: [Car]
    @State private var showingAddCar = false
    @State private var showingSettings = false

    var body: some View {
        NavigationStack {
            Group {
                if cars.isEmpty {
                    emptyState
                } else {
                    carList
                }
            }
            .background(Color(.systemGray6))
            .navigationTitle("Гараж")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddCar = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showingAddCar) {
                AddCarView()
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("Гараж пуст", systemImage: "car.fill")
        } description: {
            Text("Добавьте ваш первый автомобиль, чтобы начать вести учёт расходов")
        } actions: {
            Button {
                showingAddCar = true
            } label: {
                Text("Добавить автомобиль")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
    }

    private var carList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(cars) { car in
                    NavigationLink(value: car) {
                        CarCardView(car: car)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
        .navigationDestination(for: Car.self) { car in
            CarDetailView(car: car)
        }
    }
}
