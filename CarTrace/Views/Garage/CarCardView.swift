import SwiftUI

struct CarCardView: View {
    let car: Car

    var body: some View {
        HStack(spacing: 14) {
            carImage
            carInfo
            Spacer(minLength: 0)
            chevron
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.tertiarySystemBackground))
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(.separator, lineWidth: 0.5)
        }
    }

    private var carImage: some View {
        Group {
            if let data = car.photoData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "car.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 72, height: 56)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var carInfo: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(car.displayName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)

            HStack(spacing: 12) {
                Label(String(car.year), systemImage: "calendar")
                Label(FormattingHelper.formatMileage(car.currentMileage), systemImage: "gauge.open.with.lines.needle.33percent")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(.tertiary)
    }
}
