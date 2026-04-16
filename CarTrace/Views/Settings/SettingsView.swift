import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Car.dateAdded, order: .reverse) private var cars: [Car]

    @AppStorage("appTheme") private var appTheme: String = AppTheme.system.rawValue

    @State private var showingExporter = false
    @State private var showingImporter = false
    @State private var showingRestoreAlert = false
    @State private var showingResultAlert = false
    @State private var resultMessage = ""
    @State private var resultIsError = false
    @State private var exportData: Data?
    @State private var pendingImportURL: URL?

    var body: some View {
        NavigationStack {
            List {
                Section("Оформление") {
                    ForEach(AppTheme.allCases, id: \.rawValue) { theme in
                        Button {
                            appTheme = theme.rawValue
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: theme.icon)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(.primary)
                                    .frame(width: 28, height: 28)
                                    .background(.quaternary)
                                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

                                Text(theme.rawValue)
                                    .foregroundStyle(.primary)

                                Spacer()

                                if appTheme == theme.rawValue {
                                    Image(systemName: "checkmark")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.accent)
                                }
                            }
                        }
                    }
                }

                Section {
                    Button {
                        exportBackup()
                    } label: {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Создать резервную копию")
                                Text("Сохранить все данные в файл")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundStyle(.blue)
                        }
                    }

                    Button {
                        showingImporter = true
                    } label: {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Восстановить из копии")
                                Text("Загрузить данные из файла")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: "square.and.arrow.down")
                                .foregroundStyle(.green)
                        }
                    }
                } header: {
                    Text("Резервное копирование")
                } footer: {
                    Text("Файл бэкапа можно сохранить в iCloud Drive, Google Drive или любое другое хранилище через приложение Файлы")
                }

                Section("Информация") {
                    HStack {
                        Text("Автомобилей")
                        Spacer()
                        Text("\(cars.count)")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Записей расходов")
                        Spacer()
                        let totalExpenses = cars.reduce(0) { $0 + $1.expenses.count }
                        Text("\(totalExpenses)")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .fileExporter(
                isPresented: $showingExporter,
                document: BackupDocument(data: exportData ?? Data()),
                contentType: .json,
                defaultFilename: backupFilename
            ) { result in
                switch result {
                case .success:
                    resultMessage = "Резервная копия сохранена"
                    resultIsError = false
                case .failure(let error):
                    resultMessage = "Ошибка: \(error.localizedDescription)"
                    resultIsError = true
                }
                showingResultAlert = true
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    if let url = urls.first {
                        pendingImportURL = url
                        showingRestoreAlert = true
                    }
                case .failure(let error):
                    resultMessage = "Ошибка: \(error.localizedDescription)"
                    resultIsError = true
                    showingResultAlert = true
                }
            }
            .alert("Восстановить данные?", isPresented: $showingRestoreAlert) {
                Button("Восстановить", role: .destructive) {
                    performImport()
                }
                Button("Отмена", role: .cancel) {
                    pendingImportURL = nil
                }
            } message: {
                Text("Все текущие данные будут заменены данными из резервной копии")
            }
            .alert(resultIsError ? "Ошибка" : "Готово", isPresented: $showingResultAlert) {
                Button("OK") { }
            } message: {
                Text(resultMessage)
            }
        }
    }

    private var backupFilename: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return "CarTrace-\(formatter.string(from: Date()))"
    }

    private func exportBackup() {
        do {
            exportData = try BackupService.exportBackup(cars: cars)
            showingExporter = true
        } catch {
            resultMessage = "Ошибка экспорта: \(error.localizedDescription)"
            resultIsError = true
            showingResultAlert = true
        }
    }

    private func performImport() {
        guard let url = pendingImportURL else { return }
        defer { pendingImportURL = nil }

        let accessing = url.startAccessingSecurityScopedResource()
        defer {
            if accessing { url.stopAccessingSecurityScopedResource() }
        }

        do {
            let data = try Data(contentsOf: url)
            try BackupService.importBackup(data: data, into: modelContext)
            resultMessage = "Данные восстановлены"
            resultIsError = false
        } catch {
            resultMessage = "Ошибка импорта: \(error.localizedDescription)"
            resultIsError = true
        }
        showingResultAlert = true
    }
}

struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }

    let data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
