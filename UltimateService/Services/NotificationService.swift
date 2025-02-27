//  NotificationService.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/26/25.
//
//  Lightweight wrapper over UNUserNotificationCenter for scheduling
//  local reminders for upcoming ServiceJob items.
//

import Foundation
import UserNotifications
import UIKit

/// Centralized notification manager built on top of `UNUserNotificationCenter`.
///
/// Provides convenience methods for checking authorization, requesting permission,
/// scheduling job reminders, canceling individual or all notifications, and directing
/// users to system settings when needed.

/// Represents the current notification authorization state of the app.
@MainActor
enum NotificationAuthState: Equatable {
    /// User has not yet been prompted for notification permissions.
    case notDetermined
    /// User explicitly denied notification permissions.
    case denied
    /// User has granted notification permissions (includes provisional/ephemeral).
    case authorized
}

/// Singleton service for handling local notification authorization and scheduling.
@MainActor
final class NotificationService {
    static let shared = NotificationService()
    private init() {}

    // MARK: - Authorization
    /// Retrieves the current notification authorization state asynchronously.
    func currentAuthState() async -> NotificationAuthState {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        switch settings.authorizationStatus {
        case .notDetermined: return .notDetermined
        case .denied:        return .denied
        case .authorized, .provisional, .ephemeral: return .authorized
        @unknown default:    return .denied
        }
    }

    /// Requests notification authorization if not already determined.
    /// - Returns: `true` if authorized, otherwise `false`.
    func requestAuthorizationIfNeeded() async -> Bool {
        switch await currentAuthState() {
        case .authorized:
            return true
        case .denied:
            return false
        case .notDetermined:
            do {
                let ok = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
                return ok
            } catch {
                return false
            }
        }
    }

    // MARK: - Scheduling
    /// Schedules a local notification reminder for a given `ServiceJob`.
    /// - Parameters:
    ///   - job: The `ServiceJob` to schedule a reminder for.
    ///   - minutesBefore: How many minutes before the job time the reminder should fire (default 30).
    func scheduleReminder(for job: ServiceJob, minutesBefore: Int = 30) async {
        guard await requestAuthorizationIfNeeded() else { return }

        // Build content
        let content = UNMutableNotificationContent()
        content.title = "Upcoming job"
        content.body  = "\(job.customerName) • \(job.serviceTypeName)"
        content.sound = .default
        content.userInfo = ["jobID": job.id.uuidString]

        // Compute fire date
        let fireDate = job.scheduledAt.addingTimeInterval(TimeInterval(-minutesBefore * 60))
        let trigger: UNNotificationTrigger

        if fireDate.timeIntervalSinceNow > 60 {
            // Use a calendar trigger for better reliability across reboots
            let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
            trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        } else {
            // If we're within a minute (or past), schedule shortly
            trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(5, fireDate.timeIntervalSinceNow), repeats: false)
        }

        let request = UNNotificationRequest(identifier: job.id.uuidString, content: content, trigger: trigger)
        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
            // Swallow for now; could surface via logger if needed
        }
    }

    /// Cancels any scheduled or delivered notification for the given `ServiceJob`.
    func cancelReminder(for job: ServiceJob) async {
        let id = job.id.uuidString
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [id])
    }

    /// Cancels all scheduled and delivered notifications for the app.
    func cancelAll() async {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }

    /// Opens the app’s system settings screen so the user can adjust notification preferences.
    func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}
