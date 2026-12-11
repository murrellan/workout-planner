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
    var reps: String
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
    var name: String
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

// MARK: - Set Log (weight per set)

struct SetLog: Codable, Equatable, Identifiable {
    var id = UUID()
    var setNumber: Int
    var weight: Double // lbs
    var reps: Int

    init(setNumber: Int, weight: Double = 0, reps: Int = 0) {
        self.setNumber = setNumber
        self.weight = weight
        self.reps = reps
    }
}

// MARK: - Exercise Log (all sets for one exercise on one date)

struct ExerciseLog: Codable, Equatable, Identifiable {
    var id: UUID // matches Exercise.id
    var sets: [SetLog]

    init(exerciseID: UUID, numberOfSets: Int) {
        self.id = exerciseID
        self.sets = (1...numberOfSets).map { SetLog(setNumber: $0) }
    }
}

// MARK: - Calendar Day Assignment (date-keyed)

struct CalendarDayPlan: Codable, Equatable {
    var splitDay: SplitDay?
    var completedExerciseIDs: Set<UUID>
    var exerciseLogs: [UUID: ExerciseLog] // exerciseID -> log

    init(splitDay: SplitDay? = nil, completedExerciseIDs: Set<UUID> = [], exerciseLogs: [UUID: ExerciseLog] = [:]) {
        self.splitDay = splitDay
        self.completedExerciseIDs = completedExerciseIDs
        self.exerciseLogs = exerciseLogs
    }

    var isRest: Bool {
        splitDay == nil || (splitDay?.isRestDay ?? true)
    }
}

// MARK: - Date Helpers

extension Date {
    var dateKey: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: self)
    }

    static func from(key: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: key)
    }

    var startOfMonth: Date {
        Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: self))!
    }

    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    var dayNumber: Int {
        Calendar.current.component(.day, from: self)
    }

    var weekdayIndex: Int {
        // 0 = Sunday, 1 = Monday, etc.
        Calendar.current.component(.weekday, from: self) - 1
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    func daysInMonth() -> Int {
        Calendar.current.range(of: .day, in: .month, for: self)!.count
    }

    func monthYearString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: self)
    }

    func adding(months: Int) -> Date {
        Calendar.current.date(byAdding: .month, value: months, to: self)!
    }

    func startWeekday() -> Int {
        Calendar.current.component(.weekday, from: startOfMonth) - 1 // 0 = Sunday
    }

    func allDatesInMonth() -> [Date] {
        let range = Calendar.current.range(of: .day, in: .month, for: self)!
        return range.compactMap { day in
            Calendar.current.date(bySetting: .day, value: day, of: startOfMonth)
        }
    }

    func weekOfMonth() -> Int {
        Calendar.current.component(.weekOfMonth, from: self)
    }

    func startOfWeek() -> Date {
        let cal = Calendar.current
        let components = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)
        return cal.date(from: components)!
    }
}

// MARK: - Legacy (kept for compatibility but no longer used by planner)

struct WeeklyPlan: Identifiable, Codable, Equatable {
    var id = UUID()
    var weekLabel: String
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
