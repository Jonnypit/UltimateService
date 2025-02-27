//
//  EditServiceTypeView.swift
//  UltimateToDoList
//
//  Created by Jon Henry on 8/27/25.
//
// Views/Settings/EditServiceTypeView.swift
import SwiftUI
import SwiftData

struct EditServiceTypeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var name: String
    let type: ServiceTypeItem

    init(type: ServiceTypeItem) {
        self.type = type
        _name = State(initialValue: type.name)
    }

    var body: some View {
        Form {
            TextField("Service name", text: $name)
        }
        .navigationTitle("Edit Service Type")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    type.name = name
                    try? context.save()
                    dismiss()
                }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }
}

#Preview {
    let mock = ServiceTypeItem(name: "Lawn Mowing", color: .green)
    return NavigationStack {
        EditServiceTypeView(type: mock)
    }
}
