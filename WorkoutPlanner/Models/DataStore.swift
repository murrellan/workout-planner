import Foundation
import SwiftUI

@MainActor
class DataStore: ObservableObject {
    @Published var splits: [SplitTemplate] = []
    @Published var weeklyPlans: [WeeklyPlan] = []

    private let splitsKey = "saved_splits"
    private let plansKey = "saved_plans"

    init() {
        loadData()
        if splits.isEmpty {
            splits = SplitPresets.all
            saveSplits()
        }
        if weeklyPlans.isEmpty {
            weeklyPlans = [WeeklyPlan(weekLabel: "Week 1")]
            savePlans()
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

    // MARK: - Weekly Plans

    func addWeek() {
        let label = "Week \(weeklyPlans.count + 1)"
        weeklyPlans.append(WeeklyPlan(weekLabel: label))
        savePlans()
    }

    func updatePlan(_ plan: WeeklyPlan) {
        if let index = weeklyPlans.firstIndex(where: { $0.id == plan.id }) {
            weeklyPlans[index] = plan
            savePlans()
        }
    }

    func deleteWeek(_ plan: WeeklyPlan) {
        weeklyPlans.removeAll { $0.id == plan.id }
        savePlans()
    }

    func assignDay(planID: UUID, dayIndex: Int, splitDay: SplitDay?) {
        guard let planIndex = weeklyPlans.firstIndex(where: { $0.id == planID }) else { return }
        weeklyPlans[planIndex].assignments[dayIndex].splitDay = splitDay
        savePlans()
    }

    // MARK: - Persistence

    private func saveSplits() {
        if let data = try? JSONEncoder().encode(splits) {
            UserDefaults.standard.set(data, forKey: splitsKey)
        }
    }

    private func savePlans() {
        if let data = try? JSONEncoder().encode(weeklyPlans) {
            UserDefaults.standard.set(data, forKey: plansKey)
        }
    }

    private func loadData() {
        if let data = UserDefaults.standard.data(forKey: splitsKey),
           let decoded = try? JSONDecoder().decode([SplitTemplate].self, from: data) {
            splits = decoded
        }
        if let data = UserDefaults.standard.data(forKey: plansKey),
           let decoded = try? JSONDecoder().decode([WeeklyPlan].self, from: data) {
            weeklyPlans = decoded
        }
    }
}
