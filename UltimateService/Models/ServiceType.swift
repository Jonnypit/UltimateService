//
//  ServiceType.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/26/25.
//
//  Enumeration of available service types offered in the UltimateServices app.
//  Used for categorizing jobs and driving UI selections.
//

// Models/ServiceType.swift
import Foundation

/// Enumeration defining the types of services that can be scheduled.
///
/// Conforms to `Codable` and `CaseIterable` for persistence and iteration,
/// and `Identifiable` for use in SwiftUI lists.

/// Supported service categories for `ServiceJob`.
enum ServiceType: String, Codable, CaseIterable, Identifiable {
    /// Lawn mowing services.
    case lawnMowing = "Lawn Mowing"
    /// Pool cleaning services.
    case poolCleaning = "Pool Cleaning"
    /// Paint repair services.
    case paintRepair = "Paint Repair"
    /// Unique identifier derived from the raw value.
    var id: String { rawValue }
}
