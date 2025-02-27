//
//  HistoryView.swift
//  UltimateToDoList
//
//  Created by Jon Henry on 8/27/25.
//
import SwiftUI
import SwiftData

@available(iOS 17.0, *)
struct HistoryView: View {
    @StateObject private var vm = HistoryViewModel()
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\ServiceJob.scheduledAt, order: .reverse)])
    private var queriedJobs: [ServiceJob]

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                // Filters
                HStack {
                    Picker("Range", selection: Binding(get: { vm.range }, set: { vm.range = $0 })) {
                        ForEach(HistoryViewModel.Range.allCases, id: \.self) { Text($0.rawValue.capitalized).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    Toggle("Completed only", isOn: Binding(get: { vm.showCompletedOnly }, set: { vm.showCompletedOnly = $0 }))
                        .toggleStyle(.switch)
                }
                .padding(.horizontal)

                // Grouped list
                List {
                    ForEach(vm.groupedByMonth, id: \.0) { month, jobs in
                        Section(month) {
                            ForEach(jobs) { job in
                                JobRowView(job: job)
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
            .searchable(text: Binding(get: { vm.search }, set: { vm.search = $0 }))
            .navigationTitle("History")
            .onAppear { vm.setAllJobs(queriedJobs) }
            .onChange(of: queriedJobs) { jobs in vm.setAllJobs(jobs) }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    Preview_HistoryView()
}

private struct Preview_HistoryView: View {
    let container: ModelContainer

    init() {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try! ModelContainer(for: ServiceJob.self, configurations: config)
        let ctx = ModelContext(container)
        // Seed a couple of jobs
        let now = Date()
        let j1 = ServiceJob(customerName: "Alice", phone: "", email: "", address: "123 Palm Ave", serviceTypeName: "Lawn Mowing", notes: "Front yard only", scheduledAt: now.addingTimeInterval(-86_400), durationMinutes: 60)
        j1.isCompleted = true
        j1.completedAt = now.addingTimeInterval(-86_400)
        let j2 = ServiceJob(customerName: "Bob", phone: "", email: "", address: "456 Bay Dr", serviceTypeName: "Pool Cleaning", notes: "Weekly", scheduledAt: now.addingTimeInterval(-2 * 86_400), durationMinutes: 45)
        ctx.insert(j1)
        ctx.insert(j2)
        try? ctx.save()
    }

    var body: some View {
        HistoryView()
            .modelContainer(container)
    }
}
