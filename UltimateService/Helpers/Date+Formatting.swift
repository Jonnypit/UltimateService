//
//  Date+Formatting.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/26/25.
//
//  Utility extension adding common date formatting helpers for consistent UI display.
//

import Foundation

/// Extensions on `Date` to provide common formatting utilities.
/// 
/// These helpers simplify converting `Date` values into user-facing strings
/// (e.g., short date, long date, or time-only) and enforce consistent style across the app.
extension Date {
    /// Formats the date into a user-friendly string using a short style.
    func formattedShort() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: self)
    }
}
