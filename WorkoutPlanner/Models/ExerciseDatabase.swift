import Foundation

struct ExerciseDatabase {
    static let exercises: [MuscleGroup: [String]] = [
        .chest: [
            "Barbell Bench Press",
            "Incline Dumbbell Press",
            "Decline Bench Press",
            "Dumbbell Flyes",
            "Cable Crossovers",
            "Push-Ups",
            "Chest Dips",
            "Machine Chest Press",
            "Incline Barbell Press",
            "Pec Deck",
        ],
        .back: [
            "Barbell Rows",
            "Pull-Ups",
            "Lat Pulldown",
            "Seated Cable Row",
            "Dumbbell Rows",
            "T-Bar Row",
            "Face Pulls",
            "Deadlift",
            "Chin-Ups",
            "Straight Arm Pulldown",
        ],
        .shoulders: [
            "Overhead Press",
            "Lateral Raises",
            "Front Raises",
            "Reverse Flyes",
            "Arnold Press",
            "Upright Rows",
            "Cable Lateral Raises",
            "Dumbbell Shoulder Press",
            "Machine Shoulder Press",
            "Shrugs",
        ],
        .biceps: [
            "Barbell Curls",
            "Dumbbell Curls",
            "Hammer Curls",
            "Preacher Curls",
            "Incline Dumbbell Curls",
            "Cable Curls",
            "Concentration Curls",
            "EZ-Bar Curls",
            "Spider Curls",
            "21s",
        ],
        .triceps: [
            "Tricep Pushdowns",
            "Overhead Tricep Extension",
            "Skull Crushers",
            "Close-Grip Bench Press",
            "Tricep Dips",
            "Cable Overhead Extension",
            "Diamond Push-Ups",
            "Tricep Kickbacks",
            "JM Press",
            "French Press",
        ],
        .quads: [
            "Barbell Squats",
            "Leg Press",
            "Leg Extensions",
            "Front Squats",
            "Hack Squats",
            "Bulgarian Split Squats",
            "Goblet Squats",
            "Walking Lunges",
            "Sissy Squats",
            "Wall Sits",
        ],
        .hamstrings: [
            "Romanian Deadlift",
            "Lying Leg Curls",
            "Seated Leg Curls",
            "Good Mornings",
            "Stiff-Leg Deadlift",
            "Nordic Curls",
            "Glute-Ham Raises",
            "Single-Leg RDL",
            "Cable Pull-Throughs",
            "Kettlebell Swings",
        ],
        .glutes: [
            "Hip Thrusts",
            "Barbell Glute Bridge",
            "Cable Kickbacks",
            "Step-Ups",
            "Sumo Deadlift",
            "Frog Pumps",
            "Curtsy Lunges",
            "Single-Leg Hip Thrust",
            "Banded Walks",
            "Reverse Lunges",
        ],
        .calves: [
            "Standing Calf Raises",
            "Seated Calf Raises",
            "Donkey Calf Raises",
            "Leg Press Calf Raises",
            "Single-Leg Calf Raises",
            "Smith Machine Calf Raises",
            "Jump Rope",
            "Box Jumps",
        ],
        .abs: [
            "Crunches",
            "Hanging Leg Raises",
            "Cable Crunches",
            "Planks",
            "Russian Twists",
            "Ab Wheel Rollouts",
            "Bicycle Crunches",
            "Decline Sit-Ups",
            "Dragon Flags",
            "Leg Raises",
        ],
        .forearms: [
            "Wrist Curls",
            "Reverse Wrist Curls",
            "Farmer's Walks",
            "Dead Hangs",
            "Plate Pinch",
            "Gripper Squeezes",
            "Reverse Curls",
            "Towel Pull-Ups",
        ],
        .traps: [
            "Barbell Shrugs",
            "Dumbbell Shrugs",
            "Face Pulls",
            "Rack Pulls",
            "Upright Rows",
            "Farmer's Walks",
            "Cable Shrugs",
            "Behind-the-Back Shrugs",
        ],
    ]

    static func exercises(for group: MuscleGroup) -> [String] {
        exercises[group] ?? []
    }
}

// MARK: - Preset Split Templates

struct SplitPresets {
    static let pushPullLegs = SplitTemplate(
        name: "Push / Pull / Legs",
        days: [
            SplitDay(name: "Push", muscleGroups: [.chest, .shoulders, .triceps]),
            SplitDay(name: "Pull", muscleGroups: [.back, .biceps, .forearms, .traps]),
            SplitDay(name: "Legs", muscleGroups: [.quads, .hamstrings, .glutes, .calves]),
        ]
    )

    static let arnoldSplit = SplitTemplate(
        name: "Arnold Split",
        days: [
            SplitDay(name: "Chest & Back", muscleGroups: [.chest, .back]),
            SplitDay(name: "Shoulders & Arms", muscleGroups: [.shoulders, .biceps, .triceps]),
            SplitDay(name: "Legs", muscleGroups: [.quads, .hamstrings, .glutes, .calves]),
        ]
    )

    static let upperLower = SplitTemplate(
        name: "Upper / Lower",
        days: [
            SplitDay(name: "Upper", muscleGroups: [.chest, .back, .shoulders, .biceps, .triceps]),
            SplitDay(name: "Lower", muscleGroups: [.quads, .hamstrings, .glutes, .calves]),
        ]
    )

    static let broSplit = SplitTemplate(
        name: "Bro Split",
        days: [
            SplitDay(name: "Chest", muscleGroups: [.chest]),
            SplitDay(name: "Back", muscleGroups: [.back, .traps]),
            SplitDay(name: "Shoulders", muscleGroups: [.shoulders]),
            SplitDay(name: "Arms", muscleGroups: [.biceps, .triceps, .forearms]),
            SplitDay(name: "Legs", muscleGroups: [.quads, .hamstrings, .glutes, .calves]),
        ]
    )

    static let fullBody = SplitTemplate(
        name: "Full Body",
        days: [
            SplitDay(name: "Full Body", muscleGroups: MuscleGroup.allCases.filter { $0 != .forearms && $0 != .traps }),
        ]
    )

    static let all: [SplitTemplate] = [pushPullLegs, arnoldSplit, upperLower, broSplit, fullBody]
}
