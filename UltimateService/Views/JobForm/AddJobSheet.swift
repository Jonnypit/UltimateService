//
//  AddJobSheet.swift
//  UltimateToDoList
//
//  Created by Jon Henry on 8/26/25.
//
// Views/JobForm/AddJobSheet.swift
import SwiftUI
import SwiftData

@available(iOS 17.0, *)
struct AddJobSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @StateObject private var vm = JobFormViewModel()
    @State private var showToast = false
    @State private var showNotifDeniedAlert = false
    @Query(sort: [SortDescriptor(\ServiceTypeItem.name, order: .forward)])
    private var serviceTypes: [ServiceTypeItem]

    var body: some View {
        NavigationStack {
            Form {
                customerSection
                serviceTypeSection
                scheduleSection
                notesSection
            }
            .scrollContentBackground(.hidden)
            .background(Brand.darkCanvas)                // dark around the form
            .tint(Brand.green)                           // chips/pickers/buttons accent
            .navigationTitle("Add Job")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let job = vm.save(context: context)
                        // Ask for notification permission and schedule if allowed
                        Task {
                            let ok = await NotificationService.shared.requestAuthorizationIfNeeded()
                            if ok {
                                await NotificationService.shared.scheduleReminder(for: job)
                            } else {
                                showNotifDeniedAlert = true
                            }
                        }
                        Haptics.success()
                        withAnimation { showToast = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                            withAnimation { showToast = false }
                            dismiss()
                        }
                    }
                    .disabled(serviceTypes.isEmpty || !vm.isValid)
                    .buttonStyle(.borderedProminent)
                    .tint(Brand.green)
                }
            }
            .toast(show: $showToast, text: "Job added", style: .success, icon: "checkmark.circle.fill", duration: 0.8, edge: .bottom)
            .alert("Notifications are off", isPresented: $showNotifDeniedAlert) {
                Button("Open Settings") { NotificationService.shared.openAppSettings() }
                Button("OK", role: .cancel) { }
            } message: {
                Text("Turn on notifications to get a reminder 30 minutes before the job.")
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            if vm.serviceTypeName.isEmpty {
                vm.serviceTypeName = serviceTypes.first?.name ?? "General"
            }
        }
        .onChange(of: serviceTypes) { types in
            let names = types.map { $0.name }
            if vm.serviceTypeName.isEmpty || !names.contains(vm.serviceTypeName) {
                vm.serviceTypeName = names.first ?? ""
            }
        }
    }

    // MARK: - Sections split out to help the type-checker

    @ViewBuilder private var customerSection: some View {
        Section("CUSTOMER DETAILS") {
            TextField("Name", text: $vm.customerName)
                .textContentType(.name)
            TextField("Address", text: $vm.address)
                .textContentType(.fullStreetAddress)
            TextField("Phone", text: $vm.phone)
                .keyboardType(.phonePad)
                .textContentType(.telephoneNumber)
            TextField("Email", text: $vm.email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .textContentType(.emailAddress)
        }
    }

    @ViewBuilder private var serviceTypeSection: some View {
        Section("SERVICE TYPE") {
            if serviceTypes.isEmpty {
                Text("No service types yet. Add one in Settings to use here.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            } else {
                Picker("Service", selection: $vm.serviceTypeName) {
                    ForEach(serviceTypes) { type in
                        Text(type.name).tag(type.name)
                    }
                }
                .pickerStyle(.menu)
            }
        }
    }

    @ViewBuilder private var scheduleSection: some View {
        Section("SCHEDULE") {
            DatePicker("When", selection: $vm.scheduledAt, displayedComponents: [.date, .hourAndMinute])
            Picker("Duration", selection: $vm.durationMinutes) {
                Text("30 min").tag(30)
                Text("60 min").tag(60)
                Text("90 min").tag(90)
                Text("120 min").tag(120)
            }
        }
    }

    @ViewBuilder private var notesSection: some View {
        Section("NOTES") {
            TextField("Optional notes…", text: $vm.notes, axis: .vertical)
        }
    }
}


#Preview {
    Preview_AddJobSheet()
}

private struct Preview_AddJobSheet: View {
    let container: ModelContainer

    init() {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try! ModelContainer(for: ServiceJob.self, ServiceTypeItem.self, configurations: config)
        let ctx = ModelContext(container)
        ctx.insert(ServiceTypeItem(name: "Lawn Mowing"))
        ctx.insert(ServiceTypeItem(name: "Pool Cleaning"))
        ctx.insert(ServiceTypeItem(name: "Paint Repair"))
    }

    var body: some View {
        NavigationStack { AddJobSheet() }
            .modelContainer(container)
    }
}
