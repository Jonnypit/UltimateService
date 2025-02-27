//
//  JobDetailView.swift
//  UltimateToDoList
//
//  Created by Jon Henry on 8/26/25.
//
// Views/JobDetail/JobDetailView.swift
import SwiftUI
import SwiftData

struct JobDetailView: View {
    @Environment(\.modelContext) private var context
    @Bindable var job: ServiceJob

    var body: some View {
        Form {
            Section("Customer") {
                Text(job.customerName).font(.headline)
                if !job.phone.isEmpty { Text(job.phone) }
                if !job.email.isEmpty { Text(job.email) }
                if !job.address.isEmpty { Text(job.address) }
            }
            Section("Work Order") {
                Text(job.serviceTypeName)
                Text(job.scheduledAt.formatted(date: .abbreviated, time: .shortened))
                Text("Duration \(job.durationMinutes) min")
            }
            Section("Notes") {
                TextField("Notes…", text: $job.notes, axis: .vertical)
                    .onChange(of: job.notes) { _ in
                        try? context.save()   // persist edits as they are made
                    }
                    .onSubmit {
                        try? context.save()   // persist when user hits return
                    }
            }
            Section {
                Button(job.isCompleted ? "Mark as Incomplete" : "Mark Complete") {
                    withAnimation {
                        job.isCompleted.toggle()
                        job.completedAt = job.isCompleted ? .now : nil
                        try? context.save()
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(Brand.green)

                Button("Share Summary") {
                    // hook up ExportService later
                }
            }
        }
        .onDisappear {
            try? context.save()      // final safety save when leaving
        }
        .navigationTitle("Job Details")
    }
}
#Preview {
    Preview_JobDetailView()
}

private struct Preview_JobDetailView: View {
    let container: ModelContainer
    let job: ServiceJob

    init() {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try! ModelContainer(for: ServiceJob.self, configurations: config)
        let context = ModelContext(container)
        let mock = ServiceJob(
            customerName: "Bob",
            phone: "941-286-3050",
            email: "jonny@example.com",
            address: "22222 Sunset",
            serviceTypeName: "Lawn Mowing",
            notes: "Gate code 1234. Back yard only.",
            scheduledAt: .now.addingTimeInterval(60*60),
            durationMinutes: 60
        )
        context.insert(mock)
        self.job = mock
    }

    var body: some View {
        NavigationStack { JobDetailView(job: job) }
            .modelContainer(container)
    }
}
