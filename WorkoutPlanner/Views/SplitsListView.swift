import SwiftUI

struct SplitsListView: View {
    @EnvironmentObject var store: DataStore
    @State private var showingNewSplit = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.splits) { split in
                    NavigationLink(destination: SplitDetailView(split: split)) {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(split.name)
                                    .font(.headline)
                                if split.isCustom {
                                    Text("Custom")
                                        .font(.caption2)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(.blue.opacity(0.15))
                                        .foregroundStyle(.blue)
                                        .clipShape(Capsule())
                                }
                            }
                            Text(split.days.map(\.name).joined(separator: " · "))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        store.deleteSplit(store.splits[index])
                    }
                }
            }
            .navigationTitle("Splits")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewSplit = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewSplit) {
                NewSplitView()
                    .environmentObject(store)
            }
        }
    }
}

// MARK: - Split Detail

struct SplitDetailView: View {
    @EnvironmentObject var store: DataStore
    @State var split: SplitTemplate
    @State private var showingAddDay = false

    var body: some View {
        List {
            ForEach(split.days) { day in
                NavigationLink(destination: DayEditorView(split: $split, day: day)) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(day.name)
                            .font(.headline)
                        if !day.muscleGroups.isEmpty {
                            HStack(spacing: 4) {
                                ForEach(day.muscleGroups) { group in
                                    Text(group.rawValue)
                                        .font(.caption)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.blue.opacity(0.1))
                                        .clipShape(Capsule())
                                }
                            }
                        }
                        if !day.exercises.isEmpty {
                            Text("\(day.exercises.count) exercises")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
            .onDelete { indexSet in
                split.days.remove(atOffsets: indexSet)
                store.updateSplit(split)
            }

            Button {
                showingAddDay = true
            } label: {
                Label("Add Day", systemImage: "plus.circle")
            }
        }
        .navigationTitle(split.name)
        .sheet(isPresented: $showingAddDay) {
            NewDaySheet(split: $split)
                .environmentObject(store)
        }
    }
}

// MARK: - Day Editor

struct DayEditorView: View {
    @EnvironmentObject var store: DataStore
    @Binding var split: SplitTemplate
    @State var day: SplitDay
    @State private var showingAddExercise = false

    var body: some View {
        List {
            Section("Muscle Groups") {
                FlowLayout(spacing: 8) {
                    ForEach(MuscleGroup.allCases) { group in
                        let isSelected = day.muscleGroups.contains(group)
                        Button {
                            if isSelected {
                                day.muscleGroups.removeAll { $0 == group }
                            } else {
                                day.muscleGroups.append(group)
                            }
                            saveDay()
                        } label: {
                            Text(group.rawValue)
                                .font(.subheadline)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(isSelected ? Color.blue : Color(.systemGray5))
                                .foregroundStyle(isSelected ? .white : .primary)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
            }

            Section("Exercises") {
                ForEach(day.exercises) { exercise in
                    ExerciseRowView(exercise: exercise) { updated in
                        if let i = day.exercises.firstIndex(where: { $0.id == updated.id }) {
                            day.exercises[i] = updated
                            saveDay()
                        }
                    }
                }
                .onDelete { indexSet in
                    day.exercises.remove(atOffsets: indexSet)
                    saveDay()
                }
                .onMove { from, to in
                    day.exercises.move(fromOffsets: from, toOffset: to)
                    saveDay()
                }

                Button {
                    showingAddExercise = true
                } label: {
                    Label("Add Exercise", systemImage: "plus.circle")
                }
            }
        }
        .navigationTitle(day.name)
        .sheet(isPresented: $showingAddExercise) {
            AddExerciseSheet(day: $day, onSave: saveDay)
        }
    }

    private func saveDay() {
        if let index = split.days.firstIndex(where: { $0.id == day.id }) {
            split.days[index] = day
            store.updateSplit(split)
        }
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return (CGSize(width: maxWidth, height: y + rowHeight), positions)
    }
}

// MARK: - New Split

struct NewSplitView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.dismiss) var dismiss
    @State private var name = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Split Name", text: $name)
            }
            .navigationTitle("New Split")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Create") {
                        let split = SplitTemplate(name: name, days: [], isCustom: true)
                        store.addSplit(split)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}

// MARK: - New Day Sheet

struct NewDaySheet: View {
    @EnvironmentObject var store: DataStore
    @Binding var split: SplitTemplate
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var selectedGroups: Set<MuscleGroup> = []

    var body: some View {
        NavigationStack {
            Form {
                TextField("Day Name (e.g. Push, Upper)", text: $name)

                Section("Muscle Groups") {
                    ForEach(MuscleGroup.allCases) { group in
                        Button {
                            if selectedGroups.contains(group) {
                                selectedGroups.remove(group)
                            } else {
                                selectedGroups.insert(group)
                            }
                        } label: {
                            HStack {
                                MuscleGroupIcon(group: group, size: 28)
                                Text(group.rawValue)
                                    .foregroundStyle(.primary)
                                Spacer()
                                if selectedGroups.contains(group) {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Day")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") {
                        let day = SplitDay(name: name, muscleGroups: Array(selectedGroups))
                        split.days.append(day)
                        store.updateSplit(split)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
