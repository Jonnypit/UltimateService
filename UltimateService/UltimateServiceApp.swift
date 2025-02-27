//
//  UltimateServiceApp.swift
//  UltimateServices
//
//  Created by Jon Henry on 2/27/25.
//
//  Main application entry point. Sets up the SwiftUI scene, initializes the
//  SwiftData model container, and seeds default service types if needed.
//

/// Main entry point for the UltimateServices app.
///
/// Hosts the root tab navigation and provides a model container for
/// `ServiceJob` and `ServiceTypeItem` entities. Seeds default service
/// categories on first launch if none exist.
import SwiftUI
import SwiftData

/// Root `App` struct for UltimateServices.
@main
struct UltimateServiceApp: App {
    var body: some Scene {
        WindowGroup {
            RootTabs()
        }
        .modelContainer(for: [ServiceJob.self, ServiceTypeItem.self])
    }
}

/// Tab-based root view with Jobs, History, and Settings tabs.
private struct RootTabs: View {
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\ServiceTypeItem.name, order: .forward)]) private var types: [ServiceTypeItem]

    var body: some View {
        TabView {
            JobListView()
                .tabItem { Label("Jobs", systemImage: "list.bullet") }

            HistoryView()
                .tabItem { Label("History", systemImage: "clock.arrow.circlepath") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .preferredColorScheme(.dark)
        .task { seedDefaultsIfNeeded() }
    }

    private func seedDefaultsIfNeeded() {
        /// Insert default service type items if the database is empty.
        guard types.isEmpty else { return }
        let defaults: [String] = [
            "Lawn Mowing",
            "Pool Cleaning",
            "Paint Repair"
        ]
        for name in defaults {
            context.insert(ServiceTypeItem(name: name))
        }
        try? context.save()
    }
}
