//
//  JobListViewModel.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/26/25.
//
//  View model for the Job List screen. Exposes filters, search, and helpers
//  for determining job status and toggling completion state.
//

import Foundation
import SwiftData

/// View model that manages job list filtering, searching, and status toggling.
/// 
/// Provides:
/// - Filter options for Today, Upcoming, and Completed jobs.
/// - Text search matching against customer, address, notes, and service type.
/// - Helpers for determining if a date is today or in the future.
/// - Toggle support for job completion.

/// Observable view model that powers the job list UI.
@MainActor
final class JobListViewModel: ObservableObject {
    /// Filter options for narrowing down the job list.
    enum Filter: String, CaseIterable {
        /// Jobs scheduled for today.
        case today
        /// Jobs scheduled after today.
        case upcoming
        /// Jobs marked as completed.
        case completed
    }
    /// Currently selected list filter.
    @Published var filter: Filter = .today
    /// Free-text search applied across customer, address, notes, and service type.
    @Published var search: String = ""

    /// Checks if a job matches the current search string.
    func matches(_ job: ServiceJob) -> Bool {
        guard !search.isEmpty else { return true }
        let hay = "\(job.customerName) \(job.address) \(job.notes) \(job.serviceTypeName)".lowercased()
        return hay.contains(search.lowercased())
    }

    /// Returns true if the given date falls on today.
    func isToday(_ date: Date) -> Bool { Calendar.current.isDateInToday(date) }

    /// Returns true if the given date is after today.
    func isUpcoming(_ date: Date) -> Bool {
        Calendar.current.compare(date, to: Date(), toGranularity: .day) == .orderedDescending
    }

    /// Toggles a job’s completion flag and updates its completion timestamp.
    func toggleComplete(_ job: ServiceJob) {
        job.isCompleted.toggle()
        job.completedAt = job.isCompleted ? .now : nil
    }

    /// Returns the user-facing title string for a given filter.
    func title(for filter: Filter) -> String {
        switch filter { case .today: "Today"; case .upcoming: "Upcoming"; case .completed: "Completed" }
    }
}
