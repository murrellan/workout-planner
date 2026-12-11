import SwiftUI
import Charts

struct ProgressTabView: View {
    @EnvironmentObject var store: DataStore
    @State private var selectedExercise: String?

    var body: some View {
        NavigationStack {
            Group {
                let exerciseNames = store.loggedExerciseNames()

                if exerciseNames.isEmpty {
                    ContentUnavailableView(
                        "No Data Yet",
                        systemImage: "chart.line.uptrend.xyaxis",
                        description: Text("Log weights in your workouts to see progress charts here")
                    )
                } else {
                    List {
                        if let selected = selectedExercise {
                            Section {
                                WeightChartView(exerciseName: selected)
                                    .environmentObject(store)
                                    .frame(height: 240)
                                    .listRowInsets(EdgeInsets(top: 12, leading: 0, bottom: 12, trailing: 0))
                            }
                        }

                        Section("Exercises") {
                            ForEach(exerciseNames, id: \.self) { name in
                                Button {
                                    withAnimation {
                                        selectedExercise = name
                                    }
                                } label: {
                                    HStack {
                                        Text(name)
                                            .foregroundStyle(.primary)

                                        Spacer()

                                        if let history = lastWeight(for: name) {
                                            Text("\(history) lbs")
                                                .font(.subheadline)
                                                .foregroundStyle(.secondary)
                                        }

                                        if selectedExercise == name {
                                            Image(systemName: "checkmark")
                                                .foregroundStyle(.blue)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Progress")
            .onAppear {
                if selectedExercise == nil {
                    selectedExercise = store.loggedExerciseNames().first
                }
            }
        }
    }

    private func lastWeight(for name: String) -> String? {
        let history = store.weightHistory(exerciseName: name)
        guard let last = history.last else { return nil }
        let w = last.maxWeight
        return w == w.rounded() ? "\(Int(w))" : String(format: "%.1f", w)
    }
}

// MARK: - Weight Chart

struct WeightChartView: View {
    @EnvironmentObject var store: DataStore
    let exerciseName: String

    private var data: [(date: Date, maxWeight: Double)] {
        store.weightHistory(exerciseName: exerciseName)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(exerciseName)
                .font(.headline)
                .padding(.horizontal)

            if data.count < 2 {
                VStack {
                    Spacer()
                    Text("Log this exercise on more days to see a trend")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                    Spacer()
                }
                .frame(maxWidth: .infinity)
            } else {
                Chart {
                    ForEach(data, id: \.date) { entry in
                        LineMark(
                            x: .value("Date", entry.date, unit: .day),
                            y: .value("Weight", entry.maxWeight)
                        )
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(.blue)

                        PointMark(
                            x: .value("Date", entry.date, unit: .day),
                            y: .value("Weight", entry.maxWeight)
                        )
                        .foregroundStyle(.blue)

                        AreaMark(
                            x: .value("Date", entry.date, unit: .day),
                            y: .value("Weight", entry.maxWeight)
                        )
                        .foregroundStyle(
                            .linearGradient(
                                colors: [.blue.opacity(0.2), .blue.opacity(0.02)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    }
                }
                .chartYAxisLabel("lbs")
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: maxStride)) { value in
                        AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                        AxisGridLine()
                    }
                }
                .padding(.horizontal)

                // Stats row
                statsRow
            }
        }
    }

    private var maxStride: Int {
        let count = data.count
        if count <= 7 { return 1 }
        if count <= 14 { return 2 }
        if count <= 30 { return 5 }
        return 7
    }

    private var statsRow: some View {
        HStack(spacing: 20) {
            if let first = data.first, let last = data.last {
                StatBubble(label: "Start", value: "\(Int(first.maxWeight)) lbs")
                StatBubble(label: "Current", value: "\(Int(last.maxWeight)) lbs")

                let diff = last.maxWeight - first.maxWeight
                StatBubble(
                    label: "Change",
                    value: "\(diff >= 0 ? "+" : "")\(Int(diff)) lbs",
                    color: diff >= 0 ? .green : .red
                )
            }

            if let maxW = data.map(\.maxWeight).max() {
                StatBubble(label: "PR", value: "\(Int(maxW)) lbs", color: .orange)
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 4)
    }
}

struct StatBubble: View {
    let label: String
    let value: String
    var color: Color = .primary

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.caption.bold())
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
    }
}
