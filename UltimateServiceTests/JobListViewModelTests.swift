//
//  JobListViewModelTests.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/27/25.
//

import XCTest
@testable import UltimateService

@MainActor
final class JobListViewModelTests: XCTestCase {
    // MARK: - Helpers
    private func makeJob(
        name: String,
        type: String,
        notes: String = "",
        scheduledAt: Date,
        completed: Bool = false
    ) -> ServiceJob {
        var job = ServiceJob(
            customerName: name,
            address: "123 Main St",
            serviceTypeName: type,
            notes: notes,
            scheduledAt: scheduledAt,
            durationMinutes: 60
        )
        job.isCompleted = completed
        job.completedAt = completed ? scheduledAt : nil
        return job
    }

    // MARK: - Tests
    func testDefaultState() {
        let vm = JobListViewModel()
        XCTAssertEqual(vm.filter, .today)
        XCTAssertEqual(vm.search, "")
    }
}
