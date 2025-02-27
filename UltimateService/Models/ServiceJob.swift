//
//  ServiceJob.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/26/25.
//
//  Data model representing a scheduled service job, including customer details,
//  service type, scheduling info, completion state, and related photos.
//
// Models/ServiceJob.swift

import Foundation
import SwiftData

/// SwiftData model representing a service job entity.
///
/// Captures core fields such as customer info, contact details, service type,
/// scheduling, completion state, and any associated photos. Used for persistence
/// and list rendering throughout the UltimateServices app.

@Model
/// A persistable model for storing information about a single service job.
final class ServiceJob: Identifiable {
    /// Unique identifier for the job.
    @Attribute(.unique) var id: UUID
    /// Name of the customer.
    var customerName: String
    /// Customer phone number.
    var phone: String
    /// Customer email address.
    var email: String
    /// Service address/location.
    var address: String
//    var serviceType: ServiceType
    /// Text description of the service type (e.g., Plumbing, Electrical).
    var serviceTypeName: String
    /// Additional notes related to the job.
    var notes: String
    /// Scheduled date and time for the job.
    var scheduledAt: Date
    /// Estimated duration of the job in minutes.
    var durationMinutes: Int
    /// Flag indicating if the job has been completed.
    var isCompleted: Bool
    /// Date/time when the job was completed, if applicable.
    var completedAt: Date?
    /// File URLs for any photos associated with the job.
    var photos: [URL]

    /// Creates a new `ServiceJob` instance.
    /// - Parameters:
    ///   - id: Unique identifier (default is a new UUID).
    ///   - customerName: Name of the customer.
    ///   - phone: Customer phone number (optional).
    ///   - email: Customer email address (optional).
    ///   - address: Service location (optional).
    ///   - serviceTypeName: Text name of the service type.
    ///   - notes: Notes related to the job (optional).
    ///   - scheduledAt: Scheduled date/time for the job.
    ///   - durationMinutes: Estimated duration in minutes (default 60).
    ///   - isCompleted: Whether the job is completed (default false).
    ///   - completedAt: Completion timestamp, if applicable.
    ///   - photos: Associated photo URLs (optional).
    init(id: UUID = UUID(),
         customerName: String,
         phone: String = "",
         email: String = "",
         address: String = "",
//         serviceType: ServiceType,
         serviceTypeName: String,
         notes: String = "",
         scheduledAt: Date,
         durationMinutes: Int = 60,
         isCompleted: Bool = false,
         completedAt: Date? = nil,
         photos: [URL] = []) {
        self.id = id
        self.customerName = customerName
        self.phone = phone
        self.email = email
        self.address = address
        self.serviceTypeName = serviceTypeName
        self.notes = notes
        self.scheduledAt = scheduledAt
        self.durationMinutes = durationMinutes
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.photos = photos
    }
}
