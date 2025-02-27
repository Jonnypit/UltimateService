//
//  HapticsTests.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/27/25.
//

import XCTest
@testable import UltimateService

final class HapticsTests: XCTestCase {

    // MARK: - Impact
    @MainActor
    func testTapDoesNotCrash() {
        XCTAssertNoThrow(Haptics.tap())
    }

    @MainActor
    func testImpactVariantsDoNotCrash() {
        XCTAssertNoThrow(Haptics.soft())
        XCTAssertNoThrow(Haptics.medium())
        XCTAssertNoThrow(Haptics.heavy())
    }

    // MARK: - Selection
    @MainActor
    func testSelectionDoesNotCrash() {
        XCTAssertNoThrow(Haptics.selectionChanged())
    }

    // MARK: - Notification
    @MainActor
    func testNotificationVariantsDoNotCrash() {
        XCTAssertNoThrow(Haptics.success())
        XCTAssertNoThrow(Haptics.warning())
        XCTAssertNoThrow(Haptics.error())
    }
}

