import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            CalendarPlannerView()
                .tabItem {
                    Label("Planner", systemImage: "calendar")
                }

            SplitsListView()
                .tabItem {
                    Label("Splits", systemImage: "rectangle.split.3x1")
                }

            ExerciseBrowserView()
                .tabItem {
                    Label("Exercises", systemImage: "dumbbell")
                }

            ProgressTabView()
                .tabItem {
                    Label("Progress", systemImage: "chart.line.uptrend.xyaxis")
                }
        }
        .tint(.blue)
    }
}
