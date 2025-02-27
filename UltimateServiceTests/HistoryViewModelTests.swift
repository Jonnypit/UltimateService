//
//  HistoryViewModelTests.swift
//  UltimateServiceTests
//
//  Created by Jon Henry on 8/27/25.
//
//  Unit tests for HistoryViewModel filtering, searching, and grouping.
//

import XCTest
@testable import UltimateService

@MainActor
final class HistoryViewModelTests: XCTestCase {

    var vm: HistoryViewModel! = nil
    let cal = Calendar.current

    @MainActor
    override func setUpWithError() throws {
        vm = HistoryViewModel()
    }

    @MainActor
    override func tearDownWithError() throws {
        vm = nil
    }

    // MARK: - Helpers
    private func makeJob(
        name: String,
        type: String = "Lawn Mowing",
        address: String = "123 Main St",
        notes: String = "",
        scheduledAt: Date,
        completed: Bool = false
    ) -> ServiceJob {
        var j = ServiceJob(
            customerName: name,
            address: address,
            serviceTypeName: type,
            notes: notes, scheduledAt: scheduledAt,
            durationMinutes: 60
        )
        j.isCompleted = completed
        j.completedAt = completed ? scheduledAt : nil
        return j
    }

    // MARK: - Tests

    func testDefaultFilters() {
        XCTAssertEqual(vm.range, .last30)
        XCTAssertEqual(vm.search, "")
        XCTAssertTrue(vm.showCompletedOnly)
    }

    func testSetAllJobs() {
        let now = Date()
        let jobs = [
            makeJob(name: "A", scheduledAt: now),
            makeJob(name: "B", scheduledAt: now),
            makeJob(name: "C", scheduledAt: now)
        ]
        vm.setAllJobs(jobs)
        XCTAssertEqual(vm.allJobs.count, 3)
    }

    func testFilterCompletedOnly() {
        let now = Date()
        let jobs = [
            makeJob(name: "Open1", scheduledAt: now, completed: false),
            makeJob(name: "Done1", scheduledAt: now, completed: true),
            makeJob(name: "Open2", scheduledAt: now, completed: false),
            makeJob(name: "Done2", scheduledAt: now, completed: true)
        ]
        vm.setAllJobs(jobs)
        vm.showCompletedOnly = true
        let filtered = vm.filtered
        XCTAssertTrue(filtered.allSatisfy { $0.isCompleted })
        XCTAssertEqual(filtered.count, 2)
    }

    func testRangeFiltering_Last30() {
        let now = Date()
        let fortyDaysAgo = cal.date(byAdding: .day, value: -40, to: now)!
        let jobs = [
            makeJob(name: "Recent", scheduledAt: now, completed: true),
            makeJob(name: "Old", scheduledAt: fortyDaysAgo, completed: true)
        ]
        vm.setAllJobs(jobs)
        vm.range = .last30
        let filtered = vm.filtered
        XCTAssertTrue(filtered.contains { $0.customerName == "Recent" })
        XCTAssertFalse(filtered.contains { $0.customerName == "Old" })
    }

    func testSearchFiltering_ByCustomerName() {
        let now = Date()
        let jobs = [
            makeJob(name: "Alpha", scheduledAt: now, completed: true),
            makeJob(name: "Beta", scheduledAt: now, completed: true),
            makeJob(name: "Alphonso", scheduledAt: now, completed: true)
        ]
        vm.setAllJobs(jobs)
        vm.search = "Alph"
        let filtered = vm.filtered
        XCTAssertEqual(filtered.count, 2)
        XCTAssertTrue(filtered.allSatisfy { $0.customerName.contains("Alph") })
    }

    func testGroupedByMonth() {
        let fmt = DateFormatter(); fmt.dateFormat = "yyyy-MM-dd"
        let jan = fmt.date(from: "2025-01-15")!
        let feb = fmt.date(from: "2025-02-10")!
        let mar = fmt.date(from: "2025-03-20")!
        let jobs = [
            makeJob(name: "Jan1", scheduledAt: jan, completed: true),
            makeJob(name: "Jan2", scheduledAt: jan, completed: true),
            makeJob(name: "Feb1", scheduledAt: feb, completed: true),
            makeJob(name: "Mar1", scheduledAt: mar, completed: true)
        ]
        vm.setAllJobs(jobs)
        vm.range = .all
        let grouped = vm.groupedByMonth
        XCTAssertGreaterThanOrEqual(grouped.count, 3)
        // Spot check January has two
        let january = grouped.first { (_, jobs) in
            jobs.contains(where: { $0.customerName == "Jan1" })
        }
        XCTAssertNotNil(january)
        if let (_, jobsInJan) = january {
            XCTAssertEqual(jobsInJan.count, 2)
        }
    }
}
