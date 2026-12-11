# WorkoutPlanner

A personal iOS workout planning app built with SwiftUI.

## Features

- **Monthly Calendar Planner** — Full month calendar view as the landing page. Tap any day to assign a workout or rest day. Long press to set up an entire week at once with quick-fill from split templates.
- **Split Templates** — Comes preloaded with Push/Pull/Legs, Arnold Split, Upper/Lower, Bro Split, and Full Body. Create your own custom splits with custom days and muscle groups.
- **Exercise Database** — 8-10 exercises per muscle group across 12 muscle groups (Chest, Back, Shoulders, Biceps, Triceps, Quads, Hamstrings, Glutes, Calves, Abs, Forearms, Traps).
- **Daily Workout Checklist** — Tap a day on the calendar to see your exercises. Check off each exercise as you complete it. Progress ring shows completion at a glance.
- **Weight Tracking** — Expand any exercise during a workout to log weight and reps for each set. Data is saved per exercise per day.
- **Progress Charts** — View weight progression over time for any exercise with line charts, stats (start weight, current, change, PR). Built with Swift Charts.
- **Today Button** — Quickly jump to today's workout from anywhere in the planner.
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
│   ├── WorkoutModels.swift          # Data models (Exercise, SplitDay, CalendarDayPlan, SetLog, etc.)
│   ├── ExerciseDatabase.swift       # Exercise library & preset split templates
│   └── DataStore.swift              # Persistence layer & weight history (UserDefaults)
├── Views/
│   ├── ContentView.swift            # Tab bar (Planner, Splits, Exercises, Progress)
│   ├── WeeklyPlannerView.swift      # Month calendar, day assignment, workout checklist, week setup
│   ├── SplitsListView.swift         # Split management, day editor, muscle group picker
│   ├── ExerciseBrowserView.swift    # Browse exercises by muscle group
│   ├── ProgressView.swift           # Weight progression charts (Swift Charts)
│   └── Components/
│       ├── ExerciseRowView.swift    # Exercise display & inline editing
│       └── AddExerciseSheet.swift   # Add exercise to a split day
└── Assets.xcassets/                 # App icon & custom muscle group icons
```

## License

Personal use.
