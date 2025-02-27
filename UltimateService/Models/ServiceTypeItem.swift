//
//  ServiceTypeItem.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/27/25.
//
//  SwiftData model for representing a service type category with a name, color, and creation date.
//  Allows dynamic customization of service categories beyond the fixed `ServiceType` enum.
//

/// SwiftData model for custom service type categories.
///
/// Unlike the fixed `ServiceType` enum, this model allows runtime definition
/// of categories with associated colors. Used for persisting and displaying
/// customizable service categories in the app.
import SwiftData
import SwiftUI

/// A persistable custom service type definition.
@Model
final class ServiceTypeItem: Identifiable {
    /// Unique identifier for the service type item.
    @Attribute(.unique) var id: UUID
    /// Display name of the service type.
    var name: String
    /// Hex string for the associated color.
    var colorHex: String
    /// Timestamp for when the service type was created.
    var createdAt: Date

    /// Creates a new `ServiceTypeItem`.
    /// - Parameters:
    ///   - name: The display name of the service type.
    ///   - color: The associated color (default is brand green).
    init(name: String, color: Color = .green) {
        self.id = UUID()
        self.name = name
        self.colorHex = color.toHex() ?? "#22C55E" // fallback to brand green
        self.createdAt = .now
    }

    /// Converts the stored hex string back into a `Color` for UI use.
    var color: Color { Color.fromHex(colorHex) ?? .green }
}
