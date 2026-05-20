import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Workout> { $0.isCompleted },
           sort: \Workout.date, order: .reverse)
    private var workouts: [Workout]

    private var groupedWorkouts: [(String, [Workout])] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        let grouped = Dictionary(grouping: workouts) { formatter.string(from: $0.date) }
        return grouped.sorted { lhs, rhs in
            guard let lhsDate = lhs.value.first?.date, let rhsDate = rhs.value.first?.date else {
                return false
            }
            return lhsDate > rhsDate
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if workouts.isEmpty {
                    ContentUnavailableView(
                        "No Workouts Yet",
                        systemImage: "figure.strengthtraining.traditional",
                        description: Text("Complete a workout to see it here.")
                    )
                } else {
                    List {
                        ForEach(groupedWorkouts, id: \.0) { month, monthWorkouts in
                            Section(month) {
                                ForEach(monthWorkouts) { workout in
                                    NavigationLink {
                                        WorkoutDetailView(workout: workout)
                                    } label: {
                                        WorkoutHistoryRow(workout: workout)
                                    }
                                }
                                .onDelete { offsets in
                                    deleteWorkouts(monthWorkouts, at: offsets)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("History")
        }
    }

    private func deleteWorkouts(_ monthWorkouts: [Workout], at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(monthWorkouts[index])
        }
    }
}

struct WorkoutHistoryRow: View {
    let workout: Workout

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(workout.name)
                    .font(.headline)
                Spacer()
                Text(workout.formattedDuration)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Text(workout.date.formatted(date: .abbreviated, time: .shortened))
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: 4) {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.caption2)
                Text("\(workout.exercises.count) exercises")
                    .font(.caption)
            }
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}

struct WorkoutDetailView: View {
    @Bindable var workout: Workout
    @State private var editingName = false
    @State private var nameText = ""

    var body: some View {
        List {
            Section {
                HStack {
                    Text("Name")
                    Spacer()
                    if editingName {
                        TextField("Workout Name", text: $nameText, onCommit: {
                            workout.name = nameText
                            editingName = false
                        })
                        .multilineTextAlignment(.trailing)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 200)
                    } else {
                        Button {
                            nameText = workout.name
                            editingName = true
                        } label: {
                            HStack {
                                Text(workout.name)
                                    .foregroundStyle(.primary)
                                Image(systemName: "pencil")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                LabeledContent("Date", value: workout.formattedDate)
                LabeledContent("Duration", value: workout.formattedDuration)
                LabeledContent("Exercises", value: "\(workout.exercises.count)")
            }

            ForEach(workout.sortedExercises) { exercise in
                Section(exercise.displayName) {
                    ForEach(exercise.sortedSets) { set in
                        HStack {
                            Text("Set \(set.setNumber)")
                                .foregroundStyle(.secondary)
                            Spacer()
                            if set.weight > 0 {
                                Text("\(Int(set.weight)) lbs")
                            }
                            Text("×")
                                .foregroundStyle(.secondary)
                            Text("\(set.reps) reps")
                            if set.isCompleted {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                            }
                        }
                        .font(.subheadline)
                    }
                    if let best = exercise.bestSet {
                        HStack {
                            Text("Best Set")
                                .font(.caption.bold())
                            Spacer()
                            Text("\(Int(best.weight)) lbs × \(best.reps) reps")
                                .font(.caption)
                        }
                        .foregroundStyle(.blue)
                    }
                }
            }
        }
        .navigationTitle(workout.name)
    }
}
