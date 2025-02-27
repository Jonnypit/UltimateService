//
//  AddServiceTypeView.swift
//  UltimateToDoList
//
//  Created by Jon Henry on 8/27/25.
//
// Views/Settings/AddServiceTypeView.swift
import SwiftUI
import SwiftData

struct AddServiceTypeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var name = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Service name", text: $name)
            }
            .navigationTitle("New Service Type")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        context.insert(ServiceTypeItem(name: name))
                        try? context.save()
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

#Preview {
    AddServiceTypeView()
}
