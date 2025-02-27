//
//  Haptics.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/26/25.
//
//  Lightweight helper class for triggering system haptic feedback events
//  (impact, selection, and notification) across the UltimateServices app.
//

import Foundation

/// Centralized manager for UIKit haptic feedback generators.
///
/// Provides convenience methods for impact, selection, and notification feedback
/// to keep usage consistent across the app. Exposed via a shared singleton instance
/// and static helper functions.

import UIKit

/// Singleton-based manager for system haptic feedback.
@MainActor
final class Haptics {
    static let shared = Haptics()
    private init() {}

    // MARK: - Impact
    /// Triggers an impact feedback.
    /// - Parameter style: The impact style (light, medium, heavy, soft, rigid).
    func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        let gen = UIImpactFeedbackGenerator(style: style)
        gen.prepare()
        gen.impactOccurred()
    }

    /// Triggers a selection change feedback (e.g., toggling segmented controls).
    func selection() {
        let gen = UISelectionFeedbackGenerator()
        gen.prepare()
        gen.selectionChanged()
    }

    // MARK: - Notifications
    /// Triggers a notification feedback.
    /// - Parameter type: The notification type (`.success`, `.warning`, `.error`).
    func notify(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let gen = UINotificationFeedbackGenerator()
        gen.prepare()
        gen.notificationOccurred(type)
    }

    // MARK: - Convenience statics
    /// Convenience static helper for a light tap impact.
    static func tap() { shared.impact(.light) }
    /// Convenience static helper for a soft impact.
    static func soft() { shared.impact(.soft) }
    /// Convenience static helper for a medium impact.
    static func medium() { shared.impact(.medium) }
    /// Convenience static helper for a heavy impact.
    static func heavy() { shared.impact(.heavy) }

    /// Convenience static helper for a selection change feedback.
    static func selectionChanged() { shared.selection() }

    /// Convenience static helper for a success notification feedback.
    static func success() { shared.notify(.success) }
    /// Convenience static helper for a warning notification feedback.
    static func warning() { shared.notify(.warning) }
    /// Convenience static helper for an error notification feedback.
    static func error() { shared.notify(.error) }
}
