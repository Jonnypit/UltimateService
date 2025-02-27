

import XCTest
import SwiftData
@testable import UltimateService

@MainActor
final class JobFormViewModelTests: XCTestCase {

    // MARK: - In-memory SwiftData container
    private func makeInMemoryContainer() throws -> ModelContainer {
        let schema = Schema([ServiceJob.self, ServiceTypeItem.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: config)
    }

    // MARK: - Tests

    func testDefaultIsInvalid() {
        let vm = JobFormViewModel()
        XCTAssertFalse(vm.isValid, "Empty form should not be valid")
    }

    func testBecomesValidWithRequiredFields() {
        let vm = JobFormViewModel()
        vm.customerName = "Jane Doe"
        vm.address = "123 Main St"
        vm.serviceTypeName = "Lawn Mowing"
        XCTAssertTrue(vm.isValid, "Form should be valid once required fields are set")
    }

    func testSaveCreatesServiceJobWithValues() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let vm = JobFormViewModel()
        vm.customerName = "Alex Smith"
        vm.address = "42 Ocean Ave"
        vm.phone = "555-0100"
        vm.email = "alex@example.com"
        vm.serviceTypeName = "Pool Cleaning"
        vm.notes = "Skimmer basket replacement"
        vm.scheduledAt = Date()
        vm.durationMinutes = 90

        XCTAssertTrue(vm.isValid)

        let job = try vm.save(context: context)

        // Assert key fields carried through
        XCTAssertEqual(job.customerName, "Alex Smith")
        XCTAssertEqual(job.address, "42 Ocean Ave")
        XCTAssertEqual(job.serviceTypeName, "Pool Cleaning")
        XCTAssertEqual(job.notes, "Skimmer basket replacement")
        XCTAssertEqual(job.durationMinutes, 90)
        XCTAssertFalse(job.isCompleted)
    }
}
