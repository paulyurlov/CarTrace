import SwiftUI

struct CarHeaderView: View {
    let car: Car

    var body: some View {
        VStack(spacing: 0) {
            carPhoto

            let details = car.visibleDetails
            if !details.isEmpty {
                FlowLayout(spacing: 8, maxPerRow: 3) {
                    ForEach(details, id: \.key) { detail in
                        detailChip(key: detail.key, value: detail.value)
                    }
                }
                .padding(.top, 12)
            }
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

    private func detailChip(key: String, value: String) -> some View {
        let isBuiltIn = Car.builtInDetailKeys.contains(key)
        return Group {
            if isBuiltIn {
                HStack(spacing: 4) {
                    if let icon = builtInIcon(for: key) {
                        Image(systemName: icon)
                    }
                    Text(value)
                }
            } else {
                HStack(spacing: 4) {
                    Text(key)
                        .foregroundStyle(.tertiary)
                    Text(value)
                }
            }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background {
            Capsule()
                .fill(.quaternary)
        }
    }

    private func builtInIcon(for key: String) -> String? {
        switch key {
        case "Гос. номер": return nil
        case "Год": return "calendar"
        case "Тип топлива": return "fuelpump"
        default: return nil
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    var maxPerRow: Int = .max

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrangeRows(proposal: proposal, subviews: subviews)
        let height = rows.reduce(CGFloat.zero) { max, row in
            max + row.height + (max > 0 ? spacing : 0)
        }
        return CGSize(width: proposal.width ?? 0, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = arrangeRows(proposal: proposal, subviews: subviews)
        var y = bounds.minY
        var subviewIndex = 0
        for row in rows {
            let totalWidth = row.widths.reduce(0, +) + CGFloat(row.widths.count - 1) * spacing
            var x = bounds.midX - totalWidth / 2
            for width in row.widths {
                subviews[subviewIndex].place(
                    at: CGPoint(x: x, y: y),
                    proposal: ProposedViewSize(width: width, height: row.height)
                )
                x += width + spacing
                subviewIndex += 1
            }
            y += row.height + spacing
        }
    }

    private struct Row {
        var widths: [CGFloat] = []
        var height: CGFloat = 0
    }

    private func arrangeRows(proposal: ProposedViewSize, subviews: Subviews) -> [Row] {
        let maxWidth = proposal.width ?? .infinity
        var rows: [Row] = [Row()]
        var currentWidth: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let rowFull = rows[rows.count - 1].widths.count >= maxPerRow
            if (currentWidth + size.width + spacing > maxWidth || rowFull) && !rows[rows.count - 1].widths.isEmpty {
                rows.append(Row())
                currentWidth = 0
            }
            rows[rows.count - 1].widths.append(size.width)
            rows[rows.count - 1].height = max(rows[rows.count - 1].height, size.height)
            currentWidth += size.width + spacing
        }
        return rows
    }
}
