import SwiftUI

struct ExerciseRowView: View {
    let exercise: Exercise
    var onEdit: ((Exercise) -> Void)?

    @State private var showingEditor = false

    var body: some View {
        Button {
            if onEdit != nil {
                showingEditor = true
            }
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.name)
                    .font(.body.bold())
                    .foregroundStyle(.primary)

                HStack(spacing: 12) {
                    Label("\(exercise.sets) sets", systemImage: "repeat")
                    Label("\(exercise.reps) reps", systemImage: "number")
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                if !exercise.notes.isEmpty {
                    Text(exercise.notes)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.vertical, 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showingEditor) {
            EditExerciseSheet(exercise: exercise) { updated in
                onEdit?(updated)
            }
        }
    }
}

struct EditExerciseSheet: View {
    @Environment(\.dismiss) var dismiss
    @State var exercise: Exercise
    var onSave: (Exercise) -> Void

    init(exercise: Exercise, onSave: @escaping (Exercise) -> Void) {
        _exercise = State(initialValue: exercise)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Exercise") {
                    Text(exercise.name)
                        .foregroundStyle(.primary)
                }

                Section("Sets & Reps") {
                    Stepper("Sets: \(exercise.sets)", value: $exercise.sets, in: 1...10)

                    HStack {
                        Text("Reps")
                        Spacer()
                        TextField("e.g. 8-12", text: $exercise.reps)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                            .keyboardType(.default)
                    }
                }

                Section("Notes") {
                    TextField("Add notes (optional)", text: $exercise.notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Edit Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        onSave(exercise)
                        dismiss()
                    }
                }
            }
        }
    }
}
