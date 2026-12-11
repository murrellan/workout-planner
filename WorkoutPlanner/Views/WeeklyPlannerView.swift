import SwiftUI

struct WeeklyPlannerView: View {
    @EnvironmentObject var store: DataStore

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.weeklyPlans) { plan in
                    NavigationLink(destination: WeekDetailView(planID: plan.id).environmentObject(store)) {
                        WeekRowView(plan: plan)
                    }
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        store.deleteWeek(store.weeklyPlans[index])
                    }
                }
            }
            .navigationTitle("Weekly Planner")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        store.addWeek()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .overlay {
                if store.weeklyPlans.isEmpty {
                    ContentUnavailableView("No Weeks", systemImage: "calendar.badge.plus", description: Text("Tap + to add a week"))
                }
            }
        }
    }
}

struct WeekRowView: View {
    let plan: WeeklyPlan

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(plan.weekLabel)
                .font(.headline)

            HStack(spacing: 4) {
                ForEach(plan.assignments) { assignment in
                    VStack(spacing: 2) {
                        Text(assignment.dayOfWeek.short)
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        RoundedRectangle(cornerRadius: 4)
                            .fill(assignment.isRest ? Color(.systemGray5) : Color.blue.opacity(0.7))
                            .frame(height: 24)
                            .overlay {
                                if let splitDay = assignment.splitDay, !splitDay.isRestDay {
                                    Text(String(splitDay.name.prefix(1)))
                                        .font(.caption2.bold())
                                        .foregroundStyle(.white)
                                } else {
                                    Text("R")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct WeekDetailView: View {
    @EnvironmentObject var store: DataStore
    let planID: UUID
    @State private var editingDayIndex: Int?
    @State private var showingSplitPicker = false

    private var planIndex: Int? {
        store.weeklyPlans.firstIndex(where: { $0.id == planID })
    }

    var body: some View {
        Group {
            if let idx = planIndex {
                List {
                    ForEach(Array(store.weeklyPlans[idx].assignments.enumerated()), id: \.element.id) { index, assignment in
                        Button {
                            editingDayIndex = index
                            showingSplitPicker = true
                        } label: {
                            HStack {
                                Text(assignment.dayOfWeek.rawValue)
                                    .font(.headline)
                                    .foregroundStyle(.primary)

                                Spacer()

                                if let splitDay = assignment.splitDay {
                                    if splitDay.isRestDay {
                                        Label("Rest Day", systemImage: "bed.double")
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    } else {
                                        VStack(alignment: .trailing) {
                                            Text(splitDay.name)
                                                .font(.subheadline.bold())
                                                .foregroundStyle(.blue)
                                            Text("\(splitDay.exercises.count) exercises")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                } else {
                                    Text("Tap to assign")
                                        .font(.subheadline)
                                        .foregroundStyle(.tertiary)
                                }

                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                .navigationTitle(store.weeklyPlans[idx].weekLabel)
                .sheet(isPresented: $showingSplitPicker) {
                    if let dayIndex = editingDayIndex, let idx = planIndex {
                        SplitPickerSheet(planIndex: idx, dayIndex: dayIndex)
                            .environmentObject(store)
                    }
                }
            } else {
                Text("Week not found")
            }
        }
    }
}

struct SplitPickerSheet: View {
    @EnvironmentObject var store: DataStore
    let planIndex: Int
    let dayIndex: Int
    @Environment(\.dismiss) var dismiss

    var dayOfWeek: String {
        store.weeklyPlans[planIndex].assignments[dayIndex].dayOfWeek.rawValue
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Rest") {
                    Button {
                        store.weeklyPlans[planIndex].assignments[dayIndex].splitDay = SplitDay.restDay
                        dismiss()
                    } label: {
                        Label("Rest Day", systemImage: "bed.double")
                    }

                    Button {
                        store.weeklyPlans[planIndex].assignments[dayIndex].splitDay = nil
                        dismiss()
                    } label: {
                        Label("Clear", systemImage: "xmark.circle")
                            .foregroundStyle(.red)
                    }
                }

                ForEach(store.splits) { split in
                    Section(split.name) {
                        ForEach(split.days) { day in
                            Button {
                                store.weeklyPlans[planIndex].assignments[dayIndex].splitDay = day
                                dismiss()
                            } label: {
                                HStack {
                                    Text(day.name)
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    Text(day.muscleGroups.map(\.rawValue).joined(separator: ", "))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Assign \(dayOfWeek)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
