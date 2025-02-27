//
//  SettingsView.swift
//  UltimateToDoList
//
//  Created by Jon Henry on 8/27/25.
//
// Views/Settings/SettingsView.swift
import SwiftUI
import SwiftData
import UniformTypeIdentifiers

@available(iOS 17.0, *)
struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\ServiceTypeItem.name, order: .forward)])
    private var types: [ServiceTypeItem]

    @State private var showAdd = false
    @State private var showConfirmClearCompleted = false
    @State private var showConfirmClearAll = false
    @State private var isWorking = false
    @State private var lastResult: String?

    // DEV: optional auto-seed control
    @AppStorage("devAutoSeedEnabled") private var devAutoSeedEnabled: Bool = false

    // Export state
    @State private var isExportingCSV = false
    @State private var csvDocument: CSVDocument? = nil

    var body: some View {
        NavigationStack {
            List {
                ForEach(types) { type in
                    HStack {
                        Text(type.name)
                        Spacer()
                        NavigationLink("", destination: EditServiceTypeView(type: type)).opacity(0)
                    }
                }
                .onDelete { idx in
                    idx.map { types[$0] }.forEach(context.delete)
                    try? context.save()
                }
                Section("Admin") {
                    Button(role: .destructive) { showConfirmClearCompleted = true } label: {
                        Label("Clear Completed Jobs", systemImage: "checkmark.circle.trianglebadge.exclamationmark")
                    }
                    Button(role: .destructive) { showConfirmClearAll = true } label: {
                        Label("Clear ALL Jobs", systemImage: "trash")
                    }
                    if let msg = lastResult {
                        Text(msg).font(.footnote).foregroundStyle(.secondary)
                    }
                    #if DEBUG
                    Toggle(isOn: $devAutoSeedEnabled) {
                        Label("Auto-seed defaults when empty (DEV)", systemImage: "leaf")
                    }
                    .onChange(of: devAutoSeedEnabled) { enabled in
                        if enabled { seedDefaultsIfNeeded() }
                    }

                    Button {
                        seedDefaultsIfNeeded()
                    } label: {
                        Label("Seed Defaults Now (DEV)", systemImage: "leaf.fill")
                    }
                    #endif

                    Button {
                        exportHistoryCSV()
                    } label: {
                        Label("Export History (CSV)", systemImage: "square.and.arrow.up")
                    }
                }
            }
            .navigationTitle("Settings")
            #if DEBUG
            .onAppear {
                if devAutoSeedEnabled { seedDefaultsIfNeeded() }
            }
            #endif
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showAdd = true } label: {
                        Image(systemName: "plus.circle.fill").font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showAdd) { AddServiceTypeView() }
            .confirmationDialog("This action cannot be undone",
                                isPresented: Binding(
                                    get: { showConfirmClearCompleted || showConfirmClearAll },
                                    set: { _ in showConfirmClearCompleted = false; showConfirmClearAll = false }
                                ),
                                titleVisibility: .visible) {
                if showConfirmClearCompleted {
                    Button("Delete Completed Jobs", role: .destructive) { clearCompleted() }
                }
                if showConfirmClearAll {
                    Button("Delete ALL Jobs", role: .destructive) { clearAll() }
                }
                Button("Cancel", role: .cancel) { }
            }
            .fileExporter(isPresented: $isExportingCSV,
                          document: csvDocument,
                          contentType: .commaSeparatedText,
                          defaultFilename: "History_Export") { result in
                switch result {
                case .success:
                    lastResult = "Exported history CSV."
                case .failure(let error):
                    lastResult = "Export failed: \(error.localizedDescription)"
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Admin actions
    private func clearCompleted() {
        Task { await delete(where: #Predicate<ServiceJob> { $0.isCompleted == true }, label: "Cleared completed jobs.") }
    }

    private func clearAll() {
        Task { await delete(where: nil, label: "Cleared ALL jobs.") }
    }

    private func delete(where predicate: Predicate<ServiceJob>?, label: String) async {
        isWorking = true
        defer { isWorking = false }
        do {
            let desc = FetchDescriptor<ServiceJob>(predicate: predicate)
            let jobs = try context.fetch(desc)
            jobs.forEach { context.delete($0) }
            try context.save()
            lastResult = label
        } catch {
            lastResult = "Delete failed: \(error.localizedDescription)"
        }
    }

    // MARK: - DEV seeding
    private func seedDefaultsIfNeeded() {
        // Only seed when there are no service types
        guard types.isEmpty else { return }
        let defaults = ["Lawn Mowing", "Pool Cleaning", "Paint Repair"]
        for name in defaults { context.insert(ServiceTypeItem(name: name)) }
        try? context.save()
        lastResult = "Seeded default service types."
    }

    // MARK: - CSV Export
    private func exportHistoryCSV() {
        do {
            // Fetch all jobs (you can change this to completed-only if you prefer)
            let desc = FetchDescriptor<ServiceJob>(predicate: #Predicate { $0.isCompleted == true }, sortBy: [SortDescriptor(\ServiceJob.completedAt, order: .reverse)])
            let jobs = try context.fetch(desc)
            var rows: [String] = []
            // Header
            rows.append(["Customer","Service Type","Address","Phone","Email","Scheduled At","Completed","Completed At","Notes"].joined(separator: ","))
            let df = ISO8601DateFormatter()
            for j in jobs {
                let scheduled = df.string(from: j.scheduledAt)
                let completed = j.isCompleted ? "Yes" : "No"
                let completedAt = j.completedAt.map { df.string(from: $0) } ?? ""
                rows.append([
                    j.customerName,
                    j.serviceTypeName,
                    j.address,
                    j.phone,
                    j.email,
                    scheduled,
                    completed,
                    completedAt,
                    j.notes
                ].map { escapeCSV($0) }.joined(separator: ","))
            }
            let csv = rows.joined(separator: "\n")
            self.csvDocument = CSVDocument(csv)
            self.isExportingCSV = true
        } catch {
            lastResult = "Export failed: \(error.localizedDescription)"
        }
    }

    private func escapeCSV(_ s: String) -> String {
        // Wrap with quotes if field contains comma, quote, or newline and escape quotes
        if s.contains(",") || s.contains("\n") || s.contains("\"") {
            let escaped = s.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(escaped)\""
        }
        return s
    }

    // Simple FileDocument for CSV export
    struct CSVDocument: FileDocument {
        static var readableContentTypes: [UTType] { [.commaSeparatedText] }
        static var writableContentTypes: [UTType] { [.commaSeparatedText] }

        var data: Data

        init(_ string: String) {
            self.data = Data(string.utf8)
        }

        init(configuration: ReadConfiguration) throws {
            if let d = configuration.file.regularFileContents {
                self.data = d
            } else {
                self.data = Data()
            }
        }

        func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
            return .init(regularFileWithContents: data)
        }
    }
}

#if DEBUG
private struct SettingsPreviewHost: View {
    let container: ModelContainer

    init() {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        self.container = try! ModelContainer(for: ServiceJob.self, ServiceTypeItem.self, configurations: config)
        let ctx = ModelContext(container)
        // Seed a few service types for preview
        ctx.insert(ServiceTypeItem(name: "Lawn Mowing"))
        ctx.insert(ServiceTypeItem(name: "Pool Cleaning"))
        ctx.insert(ServiceTypeItem(name: "Paint Repair"))
        try? ctx.save()
    }

    var body: some View {
        SettingsView()
            .modelContainer(container)
    }
}

#Preview {
    SettingsPreviewHost()
}
#endif
