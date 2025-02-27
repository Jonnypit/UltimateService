//
//  UIStyles.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/26/25.
//
//  This file centralizes reusable UI styles and components (cards, buttons, etc.)
//  to keep SwiftUI views clean and consistent across the UltimateServices app.
//
/// Reusable SwiftUI styles and components used throughout the app.
///
/// This file provides common building blocks—such as card containers
/// and primary buttons—to ensure a consistent look and feel while
/// reducing duplication across feature views.
import SwiftUI

/// A reusable card container that adapts to light/dark mode.
///
/// Wraps arbitrary content in a padded, rounded rectangle with a subtle
/// stroke. Colors are derived from the current `ColorScheme` via `Brand`.
///
/// - Note: Uses a generic `Content` view builder so you can compose any
///   child content without extra wrappers.
struct Card<Content: View>: View {
  @Environment(\.colorScheme) private var scheme
  let content: Content
  init(@ViewBuilder content: () -> Content) { self.content = content() }
  var body: some View {
    let cardColor = scheme == .dark ? Brand.darkCard : Brand.lightCard    // background color
    let strokeColor = scheme == .dark ? Brand.darkStroke : Brand.lightStroke  // 1pt outline
    content
      .padding(16)
      .background(cardColor)
      .overlay(RoundedRectangle(cornerRadius: 22).stroke(strokeColor, lineWidth: 1))
      .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
  }
}

/// A prominent, full-width primary action button.
///
/// - Parameters:
///   - title: The button label text.
///   - action: The closure executed when the button is tapped.
///
/// The button uses brand styling (rounded corners, filled background)
/// and expands to the container width for emphasis.
struct PrimaryButton: View {
  let title: String; let action: () -> Void
  var body: some View {
    Button(action: action) {
      Text(title).font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity).padding(.vertical, 14)
    }
    .background(Brand.green)
    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
  }
}

//// Segmented filter styled like the mock
//struct SegmentedFilter: View {
//  @Binding var selection: JobListViewModel.Filter
//  var body: some View {
//    let labels: [(JobListViewModel.Filter, String)] = [(.today,"Today"),(.upcoming,"Upcoming"),(.completed,"Completed")]
//    HStack(spacing: 8) {
//      ForEach(labels, id: \.0) { f, title in
//        Text(title)
//          .font(.headline)
//          .foregroundStyle(selection == f ? .white : Brand.textSec)
//          .frame(maxWidth: .infinity)
//          .padding(.vertical, 12)
//          .background(selection == f ? Brand.green : Color(white: 0.92))
//          .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
//          .onTapGesture { selection = f }
//      }
//    }
//    .padding(.horizontal)
//  }

