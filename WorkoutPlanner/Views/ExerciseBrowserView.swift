import SwiftUI

struct ExerciseBrowserView: View {
    @State private var searchText = ""

    var filteredGroups: [MuscleGroup] {
        if searchText.isEmpty {
            return MuscleGroup.allCases
        }
        return MuscleGroup.allCases.filter { group in
            group.rawValue.localizedCaseInsensitiveContains(searchText) ||
            ExerciseDatabase.exercises(for: group).contains { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredGroups) { group in
                    NavigationLink {
                        ExerciseListView(muscleGroup: group, searchText: searchText)
                    } label: {
                        HStack(spacing: 12) {
                            MuscleGroupIcon(group: group)

                            VStack(alignment: .leading) {
                                Text(group.rawValue)
                                    .font(.headline)
                                Text("\(ExerciseDatabase.exercises(for: group).count) exercises")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Exercises")
            .searchable(text: $searchText, prompt: "Search exercises")
        }
    }
}

struct MuscleGroupIcon: View {
    let group: MuscleGroup
    var size: CGFloat = 40

    var iconColor: Color {
        switch group {
        case .chest: return .red
        case .back: return .blue
        case .shoulders: return .orange
        case .biceps: return .purple
        case .triceps: return .pink
        case .quads: return .green
        case .hamstrings: return .teal
        case .glutes: return .indigo
        case .calves: return .mint
        case .abs: return .yellow
        case .forearms: return .brown
        case .traps: return .cyan
        }
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.2)
                .fill(iconColor.opacity(0.15))
                .frame(width: size, height: size)

            Image(group.iconAsset)
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: size * 0.6, height: size * 0.6)
                .foregroundStyle(iconColor)
        }
    }
}

struct ExerciseListView: View {
    let muscleGroup: MuscleGroup
    var searchText: String = ""

    var exercises: [String] {
        let all = ExerciseDatabase.exercises(for: muscleGroup)
        if searchText.isEmpty {
            return all
        }
        return all.filter { $0.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        List {
            ForEach(exercises, id: \.self) { exercise in
                HStack {
                    MuscleGroupIcon(group: muscleGroup, size: 28)
                    Text(exercise)
                }
            }
        }
        .navigationTitle(muscleGroup.rawValue)
    }
}
