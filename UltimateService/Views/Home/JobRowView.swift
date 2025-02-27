//
//  JobRowView.swift
//  UltimateToDoList
//
//  Created by Jon Henry on 8/26/25.
//
// Views/Home/JobRowView.swift
import SwiftUI

struct JobRowView: View {
  let job: ServiceJob
  var body: some View {
    HStack(spacing: 12) {
      Circle().fill(job.isCompleted ? Brand.green : Color.gray.opacity(0.5))
        .frame(width: 16, height: 16)

      VStack(alignment: .leading, spacing: 4) {
        Text("Customer: \(job.customerName)").font(.headline).foregroundStyle(Brand.textPriD)
        Text("\(job.serviceTypeName) • \(job.address)")
          .font(.subheadline).foregroundStyle(Brand.textSecD)
        Text(job.scheduledAt.formatted(date: .abbreviated, time: .shortened))
          .font(.caption).foregroundStyle(Brand.textTertD)
      }
      Spacer()
      Image(systemName: "chevron.right").foregroundStyle(Brand.textTertD)
    }
    .padding(16)
    .background(Brand.darkCard)
    .overlay(RoundedRectangle(cornerRadius: 22).stroke(Brand.darkStroke, lineWidth: 1))
    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
  }
}

#Preview {
    let mock = ServiceJob(
        customerName: "Sara",
        phone: "",
        email: "",
        address: "Bayside",
        serviceTypeName: "Pool Cleaning",
        notes: "",
        scheduledAt: .now,
        durationMinutes: 60
    )
    JobRowView(job: mock)
}
