import SwiftUI

struct AddExerciseSheet: View {
    @Binding var day: SplitDay
    var onSave: () -> Void
    @Environment(\.dismiss) var dismiss

    @State private var selectedGroup: MuscleGroup?
    @State private var selectedExercise: String?
    @State private var sets = 3
    @State private var reps = "10"
    @State private var notes = ""
    @State private var customName = ""
    @State private var showCustom = false

    var body: some View {
        NavigationStack {
            Form {
                // Muscle group picker
                Section("Muscle Group") {
                    Picker("Muscle Group", selection: $selectedGroup) {
                        Text("Select").tag(nil as MuscleGroup?)
                        ForEach(day.muscleGroups.isEmpty ? MuscleGroup.allCases : day.muscleGroups) { group in
                            Text(group.rawValue).tag(group as MuscleGroup?)
                        }
                    }
                }

                // Exercise picker
                if let group = selectedGroup {
                    Section("Exercise") {
                        ForEach(ExerciseDatabase.exercises(for: group), id: \.self) { name in
                            Button {
                                selectedExercise = name
                                customName = name
                            } label: {
                                HStack {
                                    Text(name)
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    if selectedExercise == name {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.blue)
                                    }
                                }
                            }
                        }

                        Button {
                            showCustom = true
                            selectedExercise = nil
                        } label: {
                            Label("Custom Exercise", systemImage: "plus")
                        }
                    }

                    if showCustom {
                        Section("Custom Exercise Name") {
                            TextField("Exercise name", text: $customName)
                        }
                    }
                }

                // Sets & reps
                if selectedExercise != nil || (showCustom && !customName.isEmpty) {
                    Section("Details") {
                        Stepper("Sets: \(sets)", value: $sets, in: 1...10)

                        HStack {
                            Text("Reps")
                            Spacer()
                            TextField("e.g. 8-12", text: $reps)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 80)
                        }

                        TextField("Notes (optional)", text: $notes)
                    }
                }
            }
            .navigationTitle("Add Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") {
                        guard let group = selectedGroup else { return }
                        let name = showCustom ? customName : (selectedExercise ?? customName)
                        let exercise = Exercise(name: name, muscleGroup: group, sets: sets, reps: reps, notes: notes)
                        day.exercises.append(exercise)
                        onSave()
                        dismiss()
                    }
                    .disabled(selectedGroup == nil || (selectedExercise == nil && customName.isEmpty))
                }
            }
        }
    }
}
