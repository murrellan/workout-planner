import Foundation
import SwiftUI

@MainActor
class DataStore: ObservableObject {
    @Published var splits: [SplitTemplate] = []
    @Published var calendarPlans: [String: CalendarDayPlan] = [:]

    private let splitsKey = "saved_splits"
    private let calendarKey = "saved_calendar_plans"

    init() {
        loadData()
        if splits.isEmpty {
            splits = SplitPresets.all
            saveSplits()
        }
    }

    // MARK: - Splits

    func addSplit(_ split: SplitTemplate) {
        splits.append(split)
        saveSplits()
    }

    func updateSplit(_ split: SplitTemplate) {
        if let index = splits.firstIndex(where: { $0.id == split.id }) {
            splits[index] = split
            saveSplits()
        }
    }

    func deleteSplit(_ split: SplitTemplate) {
        splits.removeAll { $0.id == split.id }
        saveSplits()
    }

    // MARK: - Calendar Plans

    func plan(for date: Date) -> CalendarDayPlan {
        calendarPlans[date.dateKey] ?? CalendarDayPlan()
    }

    func assignSplitDay(_ splitDay: SplitDay?, to date: Date) {
        let key = date.dateKey
        var plan = calendarPlans[key] ?? CalendarDayPlan()
        plan.splitDay = splitDay
        plan.completedExerciseIDs = []
        plan.exerciseLogs = [:]
        calendarPlans[key] = plan
        saveCalendar()
    }

    func clearDay(_ date: Date) {
        calendarPlans.removeValue(forKey: date.dateKey)
        saveCalendar()
    }

    func toggleExerciseCompletion(date: Date, exerciseID: UUID) {
        let key = date.dateKey
        var plan = calendarPlans[key] ?? CalendarDayPlan()
        if plan.completedExerciseIDs.contains(exerciseID) {
            plan.completedExerciseIDs.remove(exerciseID)
        } else {
            plan.completedExerciseIDs.insert(exerciseID)
        }
        calendarPlans[key] = plan
        saveCalendar()
    }

    func isExerciseCompleted(date: Date, exerciseID: UUID) -> Bool {
        plan(for: date).completedExerciseIDs.contains(exerciseID)
    }

    // MARK: - Weight Logging

    func getExerciseLog(date: Date, exercise: Exercise) -> ExerciseLog {
        let plan = self.plan(for: date)
        if let log = plan.exerciseLogs[exercise.id] {
            return log
        }
        return ExerciseLog(exerciseID: exercise.id, numberOfSets: exercise.sets)
    }

    func updateSetLog(date: Date, exerciseID: UUID, setIndex: Int, weight: Double, reps: Int) {
        let key = date.dateKey
        var plan = calendarPlans[key] ?? CalendarDayPlan()
        if plan.exerciseLogs[exerciseID] == nil {
            if let splitDay = plan.splitDay,
               let exercise = splitDay.exercises.first(where: { $0.id == exerciseID }) {
                plan.exerciseLogs[exerciseID] = ExerciseLog(exerciseID: exerciseID, numberOfSets: exercise.sets)
            }
        }
        guard var log = plan.exerciseLogs[exerciseID],
              setIndex < log.sets.count else { return }
        log.sets[setIndex].weight = weight
        log.sets[setIndex].reps = reps
        plan.exerciseLogs[exerciseID] = log
        calendarPlans[key] = plan
        saveCalendar()
    }

    // MARK: - Weight History (for graphing)

    /// Returns all logged dates + max weight for a given exercise name, sorted by date
    func weightHistory(exerciseName: String) -> [(date: Date, maxWeight: Double)] {
        var results: [(Date, Double)] = []

        for (dateKey, plan) in calendarPlans {
            guard let date = Date.from(key: dateKey),
                  let splitDay = plan.splitDay else { continue }

            for exercise in splitDay.exercises {
                if exercise.name == exerciseName,
                   let log = plan.exerciseLogs[exercise.id] {
                    let maxWeight = log.sets.map(\.weight).max() ?? 0
                    if maxWeight > 0 {
                        results.append((date, maxWeight))
                    }
                }
            }
        }

        return results.sorted { $0.0 < $1.0 }
    }

    /// Returns all unique exercise names that have been logged
    func loggedExerciseNames() -> [String] {
        var names = Set<String>()
        for plan in calendarPlans.values {
            guard let splitDay = plan.splitDay else { continue }
            for exercise in splitDay.exercises {
                if plan.exerciseLogs[exercise.id] != nil {
                    let hasWeight = plan.exerciseLogs[exercise.id]?.sets.contains(where: { $0.weight > 0 }) ?? false
                    if hasWeight {
                        names.insert(exercise.name)
                    }
                }
            }
        }
        return names.sorted()
    }

    // MARK: - Week Template

    func applyWeekTemplate(splitDays: [SplitDay], startingFrom date: Date) {
        let cal = Calendar.current
        let weekStart = date.startOfWeek()
        for dayOffset in 0..<7 {
            guard let dayDate = cal.date(byAdding: .day, value: dayOffset, to: weekStart) else { continue }
            if dayOffset < splitDays.count {
                assignSplitDay(splitDays[dayOffset], to: dayDate)
            }
        }
    }

    // MARK: - Persistence

    private func saveSplits() {
        if let data = try? JSONEncoder().encode(splits) {
            UserDefaults.standard.set(data, forKey: splitsKey)
        }
    }

    private func saveCalendar() {
        if let data = try? JSONEncoder().encode(calendarPlans) {
            UserDefaults.standard.set(data, forKey: calendarKey)
        }
    }

    private func loadData() {
        if let data = UserDefaults.standard.data(forKey: splitsKey),
           let decoded = try? JSONDecoder().decode([SplitTemplate].self, from: data) {
            splits = decoded
        }
        if let data = UserDefaults.standard.data(forKey: calendarKey),
           let decoded = try? JSONDecoder().decode([String: CalendarDayPlan].self, from: data) {
            calendarPlans = decoded
        }
    }
}
