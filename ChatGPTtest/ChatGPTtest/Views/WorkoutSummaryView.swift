import SwiftUI

struct WorkoutSummaryView: View {
    let workout: Workout
    @Binding var isPresented: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 12) {
                        Image(systemName: "trophy.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.yellow)
                        Text("Great Workout!")
                            .font(.title.bold())
                        HStack(spacing: 24) {
                            VStack {
                                Text(workout.formattedDuration)
                                    .font(.headline)
                                Text("Duration")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            VStack {
                                Text("\(workout.exercises.count)")
                                    .font(.headline)
                                Text("Exercises")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            VStack {
                                let totalSets = workout.exercises.reduce(0) { $0 + $1.sets.filter(\.isCompleted).count }
                                Text("\(totalSets)")
                                    .font(.headline)
                                Text("Sets")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                }

                Section("Exercises") {
                    ForEach(workout.sortedExercises) { exercise in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(exercise.displayName)
                                    .font(.body)
                                if let best = exercise.bestSet {
                                    Text("Best: \(Int(best.weight)) lbs × \(best.reps)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Text("\(exercise.sets.filter(\.isCompleted).count) sets")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle(workout.name)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        isPresented = false
                    }
                    .bold()
                }
            }
        }
    }
}
