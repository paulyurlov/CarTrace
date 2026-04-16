import SwiftUI

struct CarHeaderView: View {
    let car: Car

    var body: some View {
        VStack(spacing: 0) {
            carPhoto

            VStack(spacing: 8) {
                if !car.licensePlate.isEmpty {
                    Text(car.licensePlate)
                        .font(.system(size: 14, weight: .medium, design: .monospaced))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background {
                            Capsule()
                                .fill(.ultraThinMaterial)
                        }
                }

                HStack(spacing: 16) {
                    infoChip(icon: "calendar", text: String(car.year))
                    if !car.fuelType.isEmpty {
                        infoChip(icon: "fuelpump", text: car.fuelType)
                    }
                    if !car.engineVolume.isEmpty {
                        infoChip(icon: "engine.combustion", text: "\(car.engineVolume) л")
                    }
                    if !car.color.isEmpty {
                        infoChip(icon: "paintpalette", text: car.color)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .padding(.top, 12)
        }
    }

    @ViewBuilder
    private var carPhoto: some View {
        if let data = car.photoData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        } else {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.quaternary)
                Image(systemName: "car.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.secondary)
            }
            .frame(height: 160)
        }
    }

    private func infoChip(icon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
            Text(text)
        }
    }
}
