//
//  HistoryViewModel.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/27/25.
//
//  View model for the History screen. Handles loading jobs from SwiftData,
//  applying filters (status, date range, search), and grouping results for display.

import SwiftData
import SwiftUI

/// View model powering the History view.
///
/// Responsible for:
/// 1) Loading `ServiceJob` records from SwiftData.
/// 2) Filtering by completion status, date range, and free-text search.
/// 3) Producing grouped collections for sectioned list rendering.

@available(iOS 17.0, *)
@MainActor
/// Observable view model that exposes filters and derived job collections for the History UI.
final class HistoryViewModel: ObservableObject {
    /// Date windows for filtering history results.
    enum Range: String, CaseIterable { 
        /// Last 7 days.
        case last7
        /// Last 30 days.
        case last30
        /// From January 1 of the current year.
        case thisYear
        /// No time filtering.
        case all 
    }

    /// Current date range filter.
    @Published var range: Range = .last30
    /// Free-text search applied to customer, address, and service type.
    @Published var search: String = ""
    /// When true, only completed jobs are included in results.
    @Published var showCompletedOnly: Bool = true

    /// Backing store for all jobs loaded from SwiftData.
    @Published private(set) var allJobs: [ServiceJob] = []

    /// Replaces the current data source with the provided jobs (useful for previews/tests).
    func setAllJobs(_ jobs: [ServiceJob]) {
        self.allJobs = jobs
    }

    // MARK: - Loading
    /// Loads jobs from SwiftData sorted newest-first. Falls back to an empty array if fetch fails.
    func load(context: ModelContext) {
        // Fetch from SwiftData (sorted newest-first by scheduledAt)
        let descriptor = FetchDescriptor<ServiceJob>(
            sortBy: [SortDescriptor(\.scheduledAt, order: .reverse)] // newest first by scheduled date
        )
        do {
            allJobs = try context.fetch(descriptor)
        } catch {
            allJobs = []
            #if DEBUG
            print("[HistoryViewModel] fetch failed:", error)
            #endif
        }
    }

    // MARK: - Derived collections
    /// Jobs after applying status, date-range, and search filters (in that order).
    var filtered: [ServiceJob] {
        allJobs
            // status filter
            .filter { job in showCompletedOnly ? job.isCompleted : true }
            // date range filter (prefer completedAt, fall back to scheduledAt)
            .filter { job in
                let ref = job.completedAt ?? job.scheduledAt // prefer completion date when available
                switch range {
                case .last7:
                    return ref >= Calendar.current.date(byAdding: .day, value: -7, to: .now)!
                case .last30:
                    return ref >= Calendar.current.date(byAdding: .day, value: -30, to: .now)!
                case .thisYear:
                    let y = Calendar.current.component(.year, from: .now)
                    let start = Calendar.current.date(from: DateComponents(year: y, month: 1, day: 1))!
                    return ref >= start
                case .all:
                    return true
                }
            }
            // search filter
            .filter { job in
                guard !search.isEmpty else { return true }
                let haystack = "\(job.customerName) \(job.address) \(job.serviceTypeName)"
                return haystack.localizedCaseInsensitiveContains(search)
            }
    }

    /// Groups the filtered results by month label (e.g., "Aug 2025"), sorted newest-first.
    var groupedByMonth: [(String, [ServiceJob])] {
        let fmt = DateFormatter(); fmt.dateFormat = "MMM yyyy" // month + year label
        let groups = Dictionary(grouping: filtered) { fmt.string(from: ($0.completedAt ?? $0.scheduledAt)) }
        return groups.keys
            .sorted { $0 > $1 }
            .map { key in (key, groups[key]!.sorted { ($0.completedAt ?? $0.scheduledAt) > ($1.completedAt ?? $1.scheduledAt) }) }
    }
}
