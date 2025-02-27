//
//  JobFormViewModel.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/26/25.
//
//  View model backing the job creation/editing form. Holds bound fields,
//  validates user input, and persists new jobs to SwiftData.
//

import Foundation
import SwiftData

/// View model for creating and editing `ServiceJob` records.
/// 
/// Exposes bindable form fields for customer details, service type, scheduling,
/// and notes. Provides validation and persistence logic through SwiftData.

@available(iOS 17.0, *)
/// Observable view model for job creation and editing forms.
final class JobFormViewModel: ObservableObject {
    /// Customer’s full name.
    @Published var customerName: String = ""
    /// Service address/location.
    @Published var address: String = ""
    /// Customer phone number.
    @Published var phone: String = ""
    /// Customer email address.
    @Published var email: String = ""
    /// Name of the selected service type.
    @Published var serviceTypeName: String = ""
    /// Scheduled date/time for the job.
    @Published var scheduledAt: Date = .now
    /// Estimated duration of the job in minutes.
    @Published var durationMinutes: Int = 60
    /// Additional notes for the job.
    @Published var notes: String = ""

    /// Returns true if the form contains enough data to save a valid job.
    var isValid: Bool {
        !customerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Persists a new `ServiceJob` using the current form values.
    /// - Parameter context: The SwiftData model context.
    /// - Returns: The created and saved `ServiceJob`.
    @discardableResult
    func save(context: ModelContext) -> ServiceJob {
        let job = ServiceJob(
            customerName: customerName,
            phone: phone,
            email: email,
            address: address,
            serviceTypeName: serviceTypeName,
            notes: notes,
            scheduledAt: scheduledAt,
            durationMinutes: durationMinutes
        )
        context.insert(job)
        try? context.save()
        return job
    }
}
