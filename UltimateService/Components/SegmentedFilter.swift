//
//  SegmentedFilter.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/26/25.
//
//  This component provides a segmented control-style filter for job list views.
//  It allows users to toggle between Today, Upcoming, and Completed filters.
//

import SwiftUI

/// A reusable segmented filter control styled to match the UltimateServices design system.
/// 
/// Provides three filter options: Today, Upcoming, Completed. The selected filter
/// updates the bound `JobListViewModel.Filter` property, driving list content updates.
 
/// Segmented control for switching between job list filters.
/// 
/// - Parameter selection: A binding to the current filter selection.
struct SegmentedFilter: View {
  @Binding var selection: JobListViewModel.Filter

  var body: some View {
    // Define the available filter options
    let items: [(JobListViewModel.Filter, String)] = [(.today,"Today"),(.upcoming,"Upcoming"),(.completed,"Completed")]
    HStack(spacing: 8) {
      ForEach(items, id: \.0) { f, title in
        Text(title)
          .font(.headline)
          .foregroundStyle(selection == f ? .black : Brand.textSecD) // Highlight active filter in black, inactive with secondary text color
          .frame(maxWidth: .infinity)
          .padding(.vertical, 12)
          .background(selection == f ? Brand.green : Color(red: 0.16, green: 0.16, blue: 0.16)) // Active gets brand green, inactive uses dark gray background
          .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
          .onTapGesture { selection = f }
      }
    }
    .padding(.horizontal)
  }
}
