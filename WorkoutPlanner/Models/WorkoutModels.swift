import Foundation

// MARK: - Muscle Group

enum MuscleGroup: String, Codable, CaseIterable, Identifiable {
    case chest = "Chest"
    case back = "Back"
    case shoulders = "Shoulders"
    case biceps = "Biceps"
    case triceps = "Triceps"
    case quads = "Quads"
    case hamstrings = "Hamstrings"
    case glutes = "Glutes"
    case calves = "Calves"
    case abs = "Abs"
    case forearms = "Forearms"
    case traps = "Traps"

    var id: String { rawValue }

    var iconAsset: String {
        switch self {
        case .chest: return "ChestIcon"
        case .back: return "BackIcon"
        case .shoulders: return "ShouldersIcon"
        case .biceps: return "BicepsIcon"
        case .triceps: return "TricepsIcon"
        case .quads: return "QuadsIcon"
        case .hamstrings: return "HamstringsIcon"
        case .glutes: return "GlutesIcon"
        case .calves: return "CalvesIcon"
        case .abs: return "AbsIcon"
        case .forearms: return "ForearmsIcon"
        case .traps: return "TrapsIcon"
        }
    }

}

// MARK: - Exercise

struct Exercise: Identifiable, Codable, Hashable, Equatable {
    var id = UUID()
    var name: String
    var muscleGroup: MuscleGroup
    var sets: Int
    var reps: String // e.g. "8-12" or "10"
    var notes: String

    init(name: String, muscleGroup: MuscleGroup, sets: Int = 3, reps: String = "10", notes: String = "") {
        self.name = name
        self.muscleGroup = muscleGroup
        self.sets = sets
        self.reps = reps
        self.notes = notes
    }
}

// MARK: - Split Day

struct SplitDay: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String // e.g. "Push", "Pull", "Legs", "Rest"
    var muscleGroups: [MuscleGroup]
    var exercises: [Exercise]
    var isRestDay: Bool

    init(name: String, muscleGroups: [MuscleGroup] = [], exercises: [Exercise] = [], isRestDay: Bool = false) {
        self.name = name
        self.muscleGroups = muscleGroups
        self.exercises = exercises
        self.isRestDay = isRestDay
    }

    static var restDay: SplitDay {
        SplitDay(name: "Rest", isRestDay: true)
    }
}

// MARK: - Split Template

struct SplitTemplate: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var days: [SplitDay]
    var isCustom: Bool

    init(name: String, days: [SplitDay], isCustom: Bool = false) {
        self.name = name
        self.days = days
        self.isCustom = isCustom
    }
}

// MARK: - Weekly Plan

struct WeeklyPlan: Identifiable, Codable, Equatable {
    var id = UUID()
    var weekLabel: String // e.g. "Week 1", "Dec 11 - Dec 17"
    var assignments: [DayAssignment]

    init(weekLabel: String, assignments: [DayAssignment] = DayAssignment.emptyWeek()) {
        self.weekLabel = weekLabel
        self.assignments = assignments
    }
}

struct DayAssignment: Identifiable, Codable, Equatable {
    var id = UUID()
    var dayOfWeek: DayOfWeek
    var splitDay: SplitDay?

    var isRest: Bool {
        splitDay == nil || (splitDay?.isRestDay ?? true)
    }

    static func emptyWeek() -> [DayAssignment] {
        DayOfWeek.allCases.map { DayAssignment(dayOfWeek: $0, splitDay: nil) }
    }
}

enum DayOfWeek: String, Codable, CaseIterable, Identifiable {
    case monday = "Monday"
    case tuesday = "Tuesday"
    case wednesday = "Wednesday"
    case thursday = "Thursday"
    case friday = "Friday"
    case saturday = "Saturday"
    case sunday = "Sunday"

    var id: String { rawValue }

    var short: String {
        String(rawValue.prefix(3))
    }
}
