//
//  AppTheme.swift
//  UltimateToDoList
//
//  Defines the application's color palette and theme constants
//
//  Created by Jon Henry on 8/26/25.
//

import SwiftUI

/// Contains the brand colors used throughout the UltimateToDoList application.
enum Brand {
  /// Core brand green color used for primary UI elements.
  static let green   = Color(red: 28/255, green: 163/255, blue: 101/255)
  
  /// Accent color used for highlights and interactive elements.
  static let accent  = Color(red: 60/255, green: 190/255, blue: 210/255)

  /// Dark mode background color for canvas areas (near-black).
  static let darkCanvas = Color(red: 0.07, green: 0.07, blue: 0.07)
  
  /// Dark mode background color for cards (dark gray).
  static let darkCard   = Color(red: 0.13, green: 0.13, blue: 0.13)
  
  /// Dark mode stroke color for subtle outlines.
  static let darkStroke = Color(red: 0.22, green: 0.22, blue: 0.22)
  
  /// Primary text color in dark mode (white).
  static let textPriD   = Color.white
  
  /// Secondary text color in dark mode with reduced opacity.
  static let textSecD   = Color.white.opacity(0.85)
  
  /// Tertiary text color in dark mode with further reduced opacity.
  static let textTertD  = Color.white.opacity(0.65)

  /// Light mode background color for canvas areas (white).
  static let lightCanvas = Color.white
  
  /// Light mode background color for cards (off-white).
  static let lightCard   = Color(white: 0.96)
  
  /// Light mode stroke color for outlines (light gray).
  static let lightStroke = Color(white: 0.87)
}
