import SwiftUI
import PhotosUI

struct EditCarView: View {
    @Bindable var car: Car
    @Environment(\.dismiss) private var dismiss

    @State private var make: String
    @State private var model: String
    @State private var year: Int
    @State private var licensePlate: String
    @State private var fuelType: String
    @State private var currentMileage: String
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var customFields: [DetailFieldEntry]
    @State private var categoryOrder: [ExpenseCategory]

    private let fuelTypes = ["Бензин", "Дизель", "Газ", "Электро", "Гибрид"]
    private let currentYear = Calendar.current.component(.year, from: Date())

    init(car: Car) {
        self.car = car
        _make = State(initialValue: car.make)
        _model = State(initialValue: car.model)
        _year = State(initialValue: car.year)
        _licensePlate = State(initialValue: car.licensePlate)
        _fuelType = State(initialValue: car.fuelType)
        _currentMileage = State(initialValue: car.currentMileage > 0 ? String(car.currentMileage) : "")
        _photoData = State(initialValue: car.photoData)
        _customFields = State(initialValue: car.parsedCustomDetails.map {
            DetailFieldEntry(key: $0.key, value: $0.value)
        })
        _categoryOrder = State(initialValue: car.orderedCategories)
    }

    var body: some View {
        NavigationStack {
            Form {
                photoSection
                mainInfoSection
                detailsSection
                mileageSection
                visibilitySection
                categoryOrderSection
            }
            .navigationTitle("Редактировать")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") { save() }
                        .fontWeight(.semibold)
                        .disabled(make.isEmpty || model.isEmpty)
                }
            }
        }
    }

    private var photoSection: some View {
        Section {
            HStack {
                Spacer()
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    if let photoData, let uiImage = UIImage(data: photoData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 160, height: 120)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    } else {
                        VStack(spacing: 8) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(.secondary)
                            Text("Добавить фото")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(width: 160, height: 120)
                        .background {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(.quaternary)
                        }
                    }
                }
                Spacer()
            }
            .listRowBackground(Color.clear)
        }
        .onChange(of: selectedPhoto) { _, newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self) {
                    photoData = downsampleImage(data: data, maxDimension: 800)
                }
            }
        }
    }

    private var mainInfoSection: some View {
        Section("Основное") {
            TextField("Марка", text: $make)
            TextField("Модель", text: $model)
            Picker("Год выпуска", selection: $year) {
                ForEach((1970...currentYear).reversed(), id: \.self) { y in
                    Text(String(y)).tag(y)
                }
            }
        }
    }

    private var detailsSection: some View {
        Section("Детали") {
            TextField("Гос. номер", text: $licensePlate)
                .textInputAutocapitalization(.characters)
            Picker("Тип топлива", selection: $fuelType) {
                ForEach(fuelTypes, id: \.self) { Text($0) }
            }

            ForEach($customFields) { $field in
                HStack(spacing: 10) {
                    TextField("Название", text: $field.key)
                        .frame(maxWidth: .infinity)
                    Divider()
                    TextField("Значение", text: $field.value)
                        .frame(maxWidth: .infinity)
                }
            }
            .onDelete { indices in
                customFields.remove(atOffsets: indices)
            }

            Button {
                customFields.append(DetailFieldEntry())
            } label: {
                Label("Добавить параметр", systemImage: "plus.circle")
            }
        }
    }

    private var mileageSection: some View {
        Section("Пробег") {
            TextField("Текущий пробег (км)", text: $currentMileage)
                .keyboardType(.numberPad)
        }
    }

    private var allKeys: [String] {
        let customKeys = customFields
            .map { $0.key.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        return Car.builtInDetailKeys + customKeys
    }

    private var visibilitySection: some View {
        Section {
            ForEach(allKeys, id: \.self) { key in
                Toggle(key, isOn: Binding(
                    get: { car.visibleHeaderSet.contains(key) },
                    set: { newValue in
                        var current = car.visibleHeaderSet
                        if newValue {
                            current.insert(key)
                        } else {
                            current.remove(key)
                        }
                        car.visibleHeaderSet = current
                    }
                ))
            }
        } header: {
            Text("Отображение на карточке")
        } footer: {
            Text("Выберите параметры, которые будут видны на экране автомобиля")
        }
    }

    private var categoryOrderSection: some View {
        Section {
            ForEach(categoryOrder, id: \.self) { category in
                HStack(spacing: 10) {
                    Image(systemName: category.icon)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(category.color)
                        .frame(width: 28, height: 28)
                        .background(category.color.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

                    Text(category.rawValue)
                        .font(.subheadline)
                }
            }
            .onMove { from, to in
                categoryOrder.move(fromOffsets: from, toOffset: to)
            }
        } header: {
            Text("Порядок разделов")
        } footer: {
            Text("Перетащите для изменения порядка отображения на экране автомобиля")
        }
        .environment(\.editMode, .constant(.active))
    }

    private func save() {
        car.make = make.trimmingCharacters(in: .whitespaces)
        car.model = model.trimmingCharacters(in: .whitespaces)
        car.year = year
        car.licensePlate = licensePlate.trimmingCharacters(in: .whitespaces)
        car.fuelType = fuelType
        car.currentMileage = Int(currentMileage) ?? car.currentMileage
        car.photoData = photoData
        let details = customFields.map {
            (key: $0.key.trimmingCharacters(in: .whitespaces),
             value: $0.value.trimmingCharacters(in: .whitespaces))
        }
        car.setCustomDetails(details)
        car.categoryOrder = categoryOrder.map(\.rawValue).joined(separator: ",")
        dismiss()
    }

    private func downsampleImage(data: Data, maxDimension: CGFloat) -> Data? {
        guard let uiImage = UIImage(data: data) else { return data }
        let size = uiImage.size
        let scale = min(maxDimension / size.width, maxDimension / size.height, 1.0)
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        let resized = renderer.image { _ in uiImage.draw(in: CGRect(origin: .zero, size: newSize)) }
        return resized.jpegData(compressionQuality: 0.7)
    }
}
