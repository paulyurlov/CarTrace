import SwiftUI
import PhotosUI
import SwiftData

struct DetailFieldEntry: Identifiable {
    let id = UUID()
    var key: String = ""
    var value: String = ""
}

struct AddCarView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var make = ""
    @State private var model = ""
    @State private var year = Calendar.current.component(.year, from: Date())
    @State private var licensePlate = ""
    @State private var fuelType = "Бензин"
    @State private var currentMileage = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var customFields: [DetailFieldEntry] = []
    @State private var visibleDetails: Set<String> = ["Гос. номер", "Тип топлива"]

    private let fuelTypes = ["Бензин", "Дизель", "Газ", "Электро", "Гибрид"]
    private let currentYear = Calendar.current.component(.year, from: Date())

    var body: some View {
        NavigationStack {
            Form {
                photoSection
                mainInfoSection
                detailsSection
                mileageSection
                visibilitySection
            }
            .navigationTitle("Новый автомобиль")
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
                .textContentType(.organizationName)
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
                    get: { visibleDetails.contains(key) },
                    set: { newValue in
                        if newValue {
                            visibleDetails.insert(key)
                        } else {
                            visibleDetails.remove(key)
                        }
                    }
                ))
            }
        } header: {
            Text("Отображение на карточке")
        } footer: {
            Text("Выберите параметры, которые будут видны на экране автомобиля")
        }
    }

    private func save() {
        let car = Car(
            make: make.trimmingCharacters(in: .whitespaces),
            model: model.trimmingCharacters(in: .whitespaces),
            year: year,
            licensePlate: licensePlate.trimmingCharacters(in: .whitespaces),
            fuelType: fuelType,
            currentMileage: Int(currentMileage) ?? 0,
            photoData: photoData
        )
        let details = customFields.map {
            (key: $0.key.trimmingCharacters(in: .whitespaces),
             value: $0.value.trimmingCharacters(in: .whitespaces))
        }
        car.setCustomDetails(details)
        car.visibleHeaderDetails = visibleDetails.sorted().joined(separator: ",")
        modelContext.insert(car)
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
