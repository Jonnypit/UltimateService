//
//  JobDetailViewModel.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/26/25.
//
//  View model for the Job Detail screen, exposing a single `ServiceJob` and
//  providing helpers for formatting and status updates.
//

import Foundation

/// View model that manages and exposes details for a specific `ServiceJob`.
///
/// Provides helpers for formatting display values, toggling completion state,
/// and preparing data for use in the Job Detail UI.

/// Observable view model for a single job’s detail screen.
final class JobDetailViewModel: ObservableObject {
    /// The underlying job being displayed.
    @Published var job: ServiceJob

    /// Creates a new job detail view model.
    /// - Parameter job: The `ServiceJob` to wrap.
    init(job: ServiceJob) {
        self.job = job
    }

    /// Marks the job as completed and sets `completedAt` to now.
    func markCompleted() {
        job.isCompleted = true
        job.completedAt = Date()
    }
}
