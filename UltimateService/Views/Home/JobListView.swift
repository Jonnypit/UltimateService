//
//  JobListView.swift
//  UltimateToDoList
//
//  Created by Jon Henry on 8/26/25.
//
// Views/Home/JobListView.swift
import SwiftUI
import SwiftData

struct JobListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \ServiceJob.scheduledAt, order: .forward) private var allJobs: [ServiceJob]
    @StateObject private var vm = JobListViewModel()
    @State private var showAdd = false

    private var filtered: [ServiceJob] {
        allJobs.filter { job in
            guard vm.matches(job) else { return false }
            switch vm.filter {
            case .today: return !job.isCompleted && vm.isToday(job.scheduledAt)
            case .upcoming: return !job.isCompleted && vm.isUpcoming(job.scheduledAt)
            case .completed: return job.isCompleted
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Brand.darkCanvas.ignoresSafeArea() // background

                VStack(spacing: 12) {
                    SegmentedFilter(selection: $vm.filter)

                    List {
                        ForEach(filtered) { job in
                            NavigationLink { JobDetailView(job: job) } label: { JobRowView(job: job) }
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                        }
                        .onDelete(perform: delete)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .background(Brand.darkCanvas)

                    // 👇 Logo anchored at the bottom
                    Image("Logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 140, height: 140)
                        .padding(.top, 8)
                        .padding(.bottom, 24)
                }
            }
            .navigationTitle("Ultimate Service")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showAdd = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Brand.green)
                    }
                }

                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        // show settings sheet
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.title2)
                            .foregroundStyle(.gray)
                    }
                }
            }
            .sheet(isPresented: $showAdd) { AddJobSheet() }
        }
        .preferredColorScheme(.dark) // keep dark mock style
    }


    private func delete(at offsets: IndexSet) {
        for index in offsets { context.delete(filtered[index]) }
        try? context.save()
    }
}
#Preview {
    JobListView()
}
