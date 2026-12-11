import Foundation
import SwiftUI

@MainActor
class DataStore: ObservableObject {
    @Published var splits: [SplitTemplate] = []
    @Published var calendarPlans: [String: CalendarDayPlan] = [:] // dateKey -> plan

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
        plan.completedExerciseIDs = [] // reset completions when reassigning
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

    /// Apply a split template to a full week starting from a given date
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
