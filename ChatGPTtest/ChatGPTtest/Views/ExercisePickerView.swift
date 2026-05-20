import SwiftUI
import SwiftData

struct ExercisePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \ExerciseDefinition.name)
    private var exercises: [ExerciseDefinition]

    @State private var searchText = ""
    let onSelect: (ExerciseDefinition) -> Void

    private var muscleGroups: [String] {
        let groups = Set(exercises.map { $0.muscleGroup })
        return groups.sorted()
    }

    private var filteredExercises: [ExerciseDefinition] {
        if searchText.isEmpty {
            return exercises
        }
        return exercises.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.muscleGroup.localizedCaseInsensitiveContains(searchText) ||
            $0.equipment.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var groupedFiltered: [(String, [ExerciseDefinition])] {
        let grouped = Dictionary(grouping: filteredExercises) { $0.muscleGroup }
        return muscleGroups.compactMap { group in
            guard let exercises = grouped[group], !exercises.isEmpty else { return nil }
            return (group, exercises)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(groupedFiltered, id: \.0) { group, exercises in
                    Section(group) {
                        ForEach(exercises) { exercise in
                            Button {
                                onSelect(exercise)
                                dismiss()
                            } label: {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(exercise.name)
                                            .font(.body)
                                        Text(exercise.equipment)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "plus.circle")
                                        .foregroundStyle(.blue)
                                }
                            }
                            .tint(.primary)
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search exercises")
            .navigationTitle("Add Exercise")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
