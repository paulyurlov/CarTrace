import SwiftUI
import PhotosUI

struct EditCarView: View {
    @Bindable var car: Car
    @Environment(\.dismiss) private var dismiss

    @State private var make: String
    @State private var model: String
    @State private var year: Int
    @State private var licensePlate: String
    @State private var vin: String
    @State private var color: String
    @State private var fuelType: String
    @State private var engineVolume: String
    @State private var currentMileage: String
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?

    private let fuelTypes = ["Бензин", "Дизель", "Газ", "Электро", "Гибрид"]
    private let currentYear = Calendar.current.component(.year, from: Date())

    init(car: Car) {
        self.car = car
        _make = State(initialValue: car.make)
        _model = State(initialValue: car.model)
        _year = State(initialValue: car.year)
        _licensePlate = State(initialValue: car.licensePlate)
        _vin = State(initialValue: car.vin)
        _color = State(initialValue: car.color)
        _fuelType = State(initialValue: car.fuelType)
        _engineVolume = State(initialValue: car.engineVolume)
        _currentMileage = State(initialValue: car.currentMileage > 0 ? String(car.currentMileage) : "")
        _photoData = State(initialValue: car.photoData)
    }

    var body: some View {
        NavigationStack {
            Form {
                photoSection
                mainInfoSection
                detailsSection
                mileageSection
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
            TextField("VIN", text: $vin)
                .textInputAutocapitalization(.characters)
            TextField("Цвет", text: $color)
            Picker("Тип топлива", selection: $fuelType) {
                ForEach(fuelTypes, id: \.self) { Text($0) }
            }
            TextField("Объём двигателя (л)", text: $engineVolume)
                .keyboardType(.decimalPad)
        }
    }

    private var mileageSection: some View {
        Section("Пробег") {
            TextField("Текущий пробег (км)", text: $currentMileage)
                .keyboardType(.numberPad)
        }
    }

    private func save() {
        car.make = make.trimmingCharacters(in: .whitespaces)
        car.model = model.trimmingCharacters(in: .whitespaces)
        car.year = year
        car.licensePlate = licensePlate.trimmingCharacters(in: .whitespaces)
        car.vin = vin.trimmingCharacters(in: .whitespaces)
        car.color = color.trimmingCharacters(in: .whitespaces)
        car.fuelType = fuelType
        car.engineVolume = engineVolume.trimmingCharacters(in: .whitespaces)
        car.currentMileage = Int(currentMileage) ?? car.currentMileage
        car.photoData = photoData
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
