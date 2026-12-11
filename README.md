# WorkoutPlanner

A personal iOS workout planning app built with SwiftUI.

## Features

- **Split Templates** — Comes preloaded with Push/Pull/Legs, Arnold Split, Upper/Lower, Bro Split, and Full Body. Create your own custom splits.
- **Exercise Database** — 8-10 exercises per muscle group across 12 muscle groups (Chest, Back, Shoulders, Biceps, Triceps, Quads, Hamstrings, Glutes, Calves, Abs, Forearms, Traps).
- **Weekly Planner** — Plan week by week. Assign split days or rest days to each day of the week.
- **Exercise Customization** — Add exercises to split days with configurable sets, rep ranges, and notes. Tap any exercise to edit.
- **Custom Muscle Group Icons** — Hand-drawn line-art icons for each muscle group, color-coded for quick recognition.
- **On-Device Storage** — All data persists locally using UserDefaults. No account or internet required.

## Requirements

- Xcode 15+
- iOS 17.0+
- No paid Apple Developer account needed — sideload with a free Apple ID (apps expire every 7 days)

## Setup

1. Clone the repo
2. Open `WorkoutPlanner.xcodeproj` in Xcode
3. Go to **Signing & Capabilities**, select your personal team
4. Connect your iPhone and select it as the run destination
5. Hit **Cmd+R** to build and run
6. On first launch, go to **Settings > General > VPN & Device Management** on your iPhone and trust the developer certificate

## Project Structure

```
WorkoutPlanner/
├── WorkoutPlannerApp.swift          # App entry point
├── Models/
│   ├── WorkoutModels.swift          # Core data models (Exercise, SplitDay, WeeklyPlan, etc.)
│   ├── ExerciseDatabase.swift       # Exercise library & preset split templates
│   └── DataStore.swift              # Persistence layer (UserDefaults)
├── Views/
│   ├── ContentView.swift            # Tab bar (Planner, Splits, Exercises)
│   ├── WeeklyPlannerView.swift      # Weekly planner & day assignment
│   ├── SplitsListView.swift         # Split management, day editor, muscle group picker
│   ├── ExerciseBrowserView.swift    # Browse exercises by muscle group
│   └── Components/
│       ├── ExerciseRowView.swift    # Exercise display & inline editing
│       └── AddExerciseSheet.swift   # Add exercise to a split day
└── Assets.xcassets/                 # App icon & muscle group icons
```

## License

Personal use.
