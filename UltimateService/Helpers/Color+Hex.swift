//
//  Color+Hex.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/27/25.
//
//  Utility extension to convert SwiftUI Color to/from hex string values for storage or reuse.
//


import SwiftUI
import UIKit

/// Extensions on `Color` to support hexadecimal string conversion.
///
/// Provides:
/// - `toHex()`: Convert a Color into a hex string (e.g. "#RRGGBB").
/// - `fromHex(_:)`: Create a Color instance from a hex string.
///
/// These helpers simplify storing, serializing, and restoring colors across app layers.

extension Color {
    /// Converts a `Color` into a hex string in the format `#RRGGBB`.
    /// - Returns: A hex string if conversion succeeds, otherwise `nil`.
    func toHex() -> String? {
        #if canImport(UIKit)
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard ui.getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        return String(format: "#%02lX%02lX%02lX",
                      lroundf(Float(r * 255)),
                      lroundf(Float(g * 255)),
                      lroundf(Float(b * 255)))
        #else
        return nil
        #endif
    }

    /// Creates a `Color` from a hex string (e.g. "#FF0000" or "FF0000").
    /// - Parameter hex: A string representing a 6-digit hex color value.
    /// - Returns: A `Color` if the string is valid, otherwise `nil`.
    static func fromHex(_ hex: String) -> Color? {
        var h = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if h.hasPrefix("#") { h.removeFirst() }
        guard h.count == 6, let v = Int(h, radix: 16) else { return nil }
        let r = Double((v >> 16) & 0xFF) / 255.0
        let g = Double((v >> 8) & 0xFF) / 255.0
        let b = Double(v & 0xFF) / 255.0
        return Color(red: r, green: g, blue: b, opacity: 1.0)
    }
}

