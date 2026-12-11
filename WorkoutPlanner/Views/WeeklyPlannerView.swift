import SwiftUI

// MARK: - Month Calendar Landing Page

struct CalendarPlannerView: View {
    @EnvironmentObject var store: DataStore
    @State private var currentMonth = Date().startOfMonth
    @State private var selectedDate: Date?
    @State private var showingDayDetail = false
    @State private var showingAssignSheet = false
    @State private var showingWeekSetup = false
    @State private var weekSetupDate = Date()
    @State private var showingTodayWorkout = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 7)
    private let weekdays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    monthHeader
                    weekdayHeader
                    calendarGrid
                }
                .padding(.horizontal)
            }
            .navigationTitle("Planner")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        currentMonth = Date().startOfMonth
                        selectedDate = Date()
                        let plan = store.plan(for: Date())
                        if let splitDay = plan.splitDay, !splitDay.isRestDay, !splitDay.exercises.isEmpty {
                            showingTodayWorkout = true
                        } else {
                            showingAssignSheet = true
                        }
                    } label: {
                        Text("Today")
                            .font(.subheadline)
                    }
                }
            }
            .sheet(isPresented: $showingAssignSheet) {
                if let date = selectedDate {
                    DayAssignSheet(date: date)
                        .environmentObject(store)
                }
            }
            .sheet(isPresented: $showingDayDetail) {
                if let date = selectedDate {
                    DayWorkoutView(date: date)
                        .environmentObject(store)
                }
            }
            .sheet(isPresented: $showingTodayWorkout) {
                DayWorkoutView(date: Date())
                    .environmentObject(store)
            }
            .sheet(isPresented: $showingWeekSetup) {
                WeekSetupSheet(weekStart: weekSetupDate)
                    .environmentObject(store)
            }
        }
    }

    private var monthHeader: some View {
        HStack {
            Button {
                withAnimation { currentMonth = currentMonth.adding(months: -1) }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title3.bold())
            }

            Spacer()

            Text(currentMonth.monthYearString())
                .font(.title2.bold())

            Spacer()

            Button {
                withAnimation { currentMonth = currentMonth.adding(months: 1) }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.title3.bold())
            }
        }
        .padding(.top, 8)
    }

    private var weekdayHeader: some View {
        LazyVGrid(columns: columns, spacing: 2) {
            ForEach(weekdays, id: \.self) { day in
                Text(day)
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var calendarGrid: some View {
        let dates = calendarDates()

        return LazyVGrid(columns: columns, spacing: 4) {
            ForEach(Array(dates.enumerated()), id: \.offset) { _, date in
                if let date = date {
                    CalendarDayCell(
                        date: date,
                        plan: store.plan(for: date),
                        isToday: date.isToday,
                        onTap: { handleDayTap(date) },
                        onLongPress: {
                            weekSetupDate = date
                            showingWeekSetup = true
                        }
                    )
                } else {
                    Color.clear
                        .frame(height: 72)
                }
            }
        }
    }

    private func calendarDates() -> [Date?] {
        let startWeekday = currentMonth.startWeekday()
        let allDates = currentMonth.allDatesInMonth()

        var dates: [Date?] = Array(repeating: nil, count: startWeekday)
        dates.append(contentsOf: allDates)

        let remainder = dates.count % 7
        if remainder > 0 {
            dates.append(contentsOf: Array(repeating: nil as Date?, count: 7 - remainder))
        }

        return dates
    }

    private func handleDayTap(_ date: Date) {
        selectedDate = date
        let plan = store.plan(for: date)
        if let splitDay = plan.splitDay, !splitDay.isRestDay, !splitDay.exercises.isEmpty {
            showingDayDetail = true
        } else {
            showingAssignSheet = true
        }
    }
}

// MARK: - Calendar Day Cell

struct CalendarDayCell: View {
    let date: Date
    let plan: CalendarDayPlan
    let isToday: Bool
    var onTap: () -> Void
    var onLongPress: () -> Void

    var body: some View {
        Button {
            onTap()
        } label: {
            VStack(spacing: 2) {
                Text("\(date.dayNumber)")
                    .font(.caption.bold())
                    .foregroundStyle(isToday ? .white : .primary)
                    .frame(width: 24, height: 24)
                    .background(isToday ? Color.blue : Color.clear)
                    .clipShape(Circle())

                if let splitDay = plan.splitDay {
                    if splitDay.isRestDay {
                        Text("Rest")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(.secondary)
                    } else {
                        Text(splitDay.name)
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.blue)
                            .lineLimit(1)

                        if !splitDay.exercises.isEmpty {
                            completionDots(splitDay: splitDay)
                        }
                    }
                } else {
                    Text("")
                        .font(.system(size: 9))
                }

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 72)
            .background(cellBackground)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.5).onEnded { _ in onLongPress() }
        )
    }

    private var cellBackground: some View {
        Group {
            if let splitDay = plan.splitDay, !splitDay.isRestDay {
                Color.blue.opacity(0.08)
            } else if plan.splitDay?.isRestDay == true {
                Color(.systemGray6)
            } else {
                Color(.systemGray6).opacity(0.5)
            }
        }
    }

    @ViewBuilder
    private func completionDots(splitDay: SplitDay) -> some View {
        let total = splitDay.exercises.count
        let done = plan.completedExerciseIDs.count
        if total > 0 {
            HStack(spacing: 1) {
                if done == total {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 8))
                        .foregroundStyle(.green)
                } else {
                    Text("\(done)/\(total)")
                        .font(.system(size: 8))
                        .foregroundStyle(done > 0 ? Color.orange : Color.gray)
                }
            }
        }
    }
}

// MARK: - Day Assign Sheet

struct DayAssignSheet: View {
    @EnvironmentObject var store: DataStore
    let date: Date
    @Environment(\.dismiss) var dismiss

    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date)
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Rest") {
                    Button {
                        store.assignSplitDay(.restDay, to: date)
                        dismiss()
                    } label: {
                        Label("Rest Day", systemImage: "bed.double")
                    }

                    Button {
                        store.clearDay(date)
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
                                store.assignSplitDay(day, to: date)
                                dismiss()
                            } label: {
                                HStack {
                                    Text(day.name)
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    if !day.exercises.isEmpty {
                                        Text("\(day.exercises.count) exercises")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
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
            .navigationTitle(dateString)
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

// MARK: - Day Workout View (exercise checklist + weight logging)

struct DayWorkoutView: View {
    @EnvironmentObject var store: DataStore
    let date: Date
    @Environment(\.dismiss) var dismiss
    @State private var expandedExerciseID: UUID?

    private var plan: CalendarDayPlan {
        store.plan(for: date)
    }

    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date)
    }

    var body: some View {
        NavigationStack {
            List {
                if let splitDay = plan.splitDay {
                    Section {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(splitDay.name)
                                    .font(.title2.bold())
                                Text(splitDay.muscleGroups.map(\.rawValue).joined(separator: " · "))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            completionBadge(splitDay: splitDay)
                        }
                    }

                    let grouped = Dictionary(grouping: splitDay.exercises, by: \.muscleGroup)
                    ForEach(splitDay.muscleGroups, id: \.self) { group in
                        if let exercises = grouped[group] {
                            Section {
                                ForEach(exercises) { exercise in
                                    ExerciseWorkoutRow(
                                        exercise: exercise,
                                        date: date,
                                        isCompleted: store.isExerciseCompleted(date: date, exerciseID: exercise.id),
                                        isExpanded: expandedExerciseID == exercise.id,
                                        onToggle: {
                                            withAnimation(.easeInOut(duration: 0.2)) {
                                                store.toggleExerciseCompletion(date: date, exerciseID: exercise.id)
                                            }
                                        },
                                        onTap: {
                                            withAnimation {
                                                if expandedExerciseID == exercise.id {
                                                    expandedExerciseID = nil
                                                } else {
                                                    expandedExerciseID = exercise.id
                                                }
                                            }
                                        }
                                    )
                                    .environmentObject(store)
                                }
                            } header: {
                                HStack(spacing: 6) {
                                    MuscleGroupIcon(group: group, size: 20)
                                    Text(group.rawValue)
                                }
                            }
                        }
                    }

                    Section {
                        Button {
                            dismiss()
                        } label: {
                            Label("Change Assignment", systemImage: "arrow.triangle.2.circlepath")
                                .foregroundStyle(.orange)
                        }
                    }
                }
            }
            .navigationTitle(dateString)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    @ViewBuilder
    private func completionBadge(splitDay: SplitDay) -> some View {
        let total = splitDay.exercises.count
        let done = plan.completedExerciseIDs.count

        if total > 0 {
            VStack {
                ZStack {
                    Circle()
                        .stroke(Color(.systemGray4), lineWidth: 4)
                    Circle()
                        .trim(from: 0, to: total > 0 ? CGFloat(done) / CGFloat(total) : 0)
                        .stroke(done == total ? Color.green : Color.blue, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }
                .frame(width: 44, height: 44)

                Text("\(done)/\(total)")
                    .font(.caption2.bold())
                    .foregroundStyle(done == total ? .green : .secondary)
            }
        }
    }
}

// MARK: - Exercise Workout Row (check + weight input)

struct ExerciseWorkoutRow: View {
    @EnvironmentObject var store: DataStore
    let exercise: Exercise
    let date: Date
    let isCompleted: Bool
    let isExpanded: Bool
    var onToggle: () -> Void
    var onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Main row
            Button {
                onTap()
            } label: {
                HStack(spacing: 12) {
                    Button {
                        onToggle()
                    } label: {
                        Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(isCompleted ? .green : .secondary)
                    }
                    .buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(exercise.name)
                            .font(.body)
                            .foregroundStyle(isCompleted ? .secondary : .primary)
                            .strikethrough(isCompleted)

                        HStack(spacing: 8) {
                            Text("\(exercise.sets) sets")
                            Text("×")
                            Text("\(exercise.reps) reps")
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .padding(.vertical, 4)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            // Expanded weight input
            if isExpanded {
                SetLogGrid(exercise: exercise, date: date)
                    .environmentObject(store)
                    .padding(.top, 8)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

// MARK: - Set Log Grid

struct SetLogGrid: View {
    @EnvironmentObject var store: DataStore
    let exercise: Exercise
    let date: Date

    private var log: ExerciseLog {
        store.getExerciseLog(date: date, exercise: exercise)
    }

    var body: some View {
        VStack(spacing: 6) {
            // Header
            HStack {
                Text("Set")
                    .frame(width: 32)
                Text("Weight (lbs)")
                    .frame(maxWidth: .infinity)
                Text("Reps")
                    .frame(width: 60)
            }
            .font(.caption.bold())
            .foregroundStyle(.secondary)

            // Set rows
            ForEach(0..<exercise.sets, id: \.self) { setIndex in
                SetInputRow(
                    setNumber: setIndex + 1,
                    currentWeight: setIndex < log.sets.count ? log.sets[setIndex].weight : 0,
                    currentReps: setIndex < log.sets.count ? log.sets[setIndex].reps : 0,
                    onUpdate: { weight, reps in
                        store.updateSetLog(date: date, exerciseID: exercise.id, setIndex: setIndex, weight: weight, reps: reps)
                    }
                )
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct SetInputRow: View {
    let setNumber: Int
    let currentWeight: Double
    let currentReps: Int
    var onUpdate: (Double, Int) -> Void

    @State private var weightText: String = ""
    @State private var repsText: String = ""
    @FocusState private var weightFocused: Bool
    @FocusState private var repsFocused: Bool

    var body: some View {
        HStack {
            Text("\(setNumber)")
                .font(.subheadline.bold())
                .frame(width: 32)
                .foregroundStyle(.secondary)

            TextField("0", text: $weightText)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.center)
                .font(.subheadline)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .focused($weightFocused)
                .onChange(of: weightFocused) { _, focused in
                    if !focused { commitValues() }
                }

            TextField("0", text: $repsText)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.center)
                .font(.subheadline)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .frame(width: 60)
                .focused($repsFocused)
                .onChange(of: repsFocused) { _, focused in
                    if !focused { commitValues() }
                }
        }
        .onAppear {
            weightText = currentWeight > 0 ? formatWeight(currentWeight) : ""
            repsText = currentReps > 0 ? "\(currentReps)" : ""
        }
    }

    private func commitValues() {
        let weight = Double(weightText) ?? 0
        let reps = Int(repsText) ?? 0
        onUpdate(weight, reps)
    }

    private func formatWeight(_ w: Double) -> String {
        w == w.rounded() ? String(Int(w)) : String(format: "%.1f", w)
    }
}

// MARK: - Week Setup Sheet

struct WeekSetupSheet: View {
    @EnvironmentObject var store: DataStore
    let weekStart: Date
    @Environment(\.dismiss) var dismiss
    @State private var selectedSplitIndex: Int?
    @State private var dayAssignments: [SplitDay?] = Array(repeating: nil, count: 7)

    private let dayLabels = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    private var weekDates: [Date] {
        let cal = Calendar.current
        let start = weekStart.startOfWeek()
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
    }

    private var weekRangeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let dates = weekDates
        guard let first = dates.first, let last = dates.last else { return "" }
        return "\(formatter.string(from: first)) – \(formatter.string(from: last))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Quick Fill") {
                    ForEach(store.splits) { split in
                        Button {
                            quickFill(with: split)
                        } label: {
                            HStack {
                                Text(split.name)
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text(split.days.map(\.name).joined(separator: " · "))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }
                    }
                }

                Section("Day by Day") {
                    ForEach(0..<7, id: \.self) { index in
                        WeekSetupDayRow(
                            label: dayLabels[index],
                            assignment: dayAssignments[index],
                            onTap: { selectedSplitIndex = index }
                        )
                    }
                }
            }
            .navigationTitle(weekRangeString)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Apply") {
                        applyAssignments()
                        dismiss()
                    }
                    .bold()
                }
            }
            .sheet(item: $selectedSplitIndex) { index in
                DayPickerForWeek(
                    dayLabel: dayLabels[index],
                    onSelect: { splitDay in
                        dayAssignments[index] = splitDay
                    }
                )
                .environmentObject(store)
            }
            .onAppear {
                for (i, date) in weekDates.enumerated() {
                    dayAssignments[i] = store.plan(for: date).splitDay
                }
            }
        }
    }

    private func quickFill(with split: SplitTemplate) {
        let splitDays = split.days
        guard !splitDays.isEmpty else { return }
        for i in 0..<7 {
            dayAssignments[i] = splitDays[i % splitDays.count]
        }
    }

    private func applyAssignments() {
        for (i, date) in weekDates.enumerated() {
            store.assignSplitDay(dayAssignments[i], to: date)
        }
    }
}

extension Int: @retroactive Identifiable {
    public var id: Int { self }
}

struct WeekSetupDayRow: View {
    let label: String
    let assignment: SplitDay?
    var onTap: () -> Void

    var body: some View {
        HStack {
            Text(label)
                .font(.headline)
                .frame(width: 40, alignment: .leading)
            Spacer()
            if let assignment = assignment {
                Text(assignment.name)
                    .font(.subheadline)
                    .foregroundStyle(assignment.isRestDay ? Color.secondary : Color.blue)
            } else {
                Text("Not set")
                    .font(.subheadline)
                    .foregroundStyle(Color.gray)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
    }
}

struct DayPickerForWeek: View {
    let dayLabel: String
    var onSelect: (SplitDay?) -> Void
    @EnvironmentObject var store: DataStore
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Rest") {
                    Button {
                        onSelect(SplitDay.restDay)
                        dismiss()
                    } label: {
                        Label("Rest Day", systemImage: "bed.double")
                    }

                    Button {
                        onSelect(nil)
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
                                onSelect(day)
                                dismiss()
                            } label: {
                                Text(day.name)
                                    .foregroundStyle(.primary)
                            }
                        }
                    }
                }
            }
            .navigationTitle(dayLabel)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
