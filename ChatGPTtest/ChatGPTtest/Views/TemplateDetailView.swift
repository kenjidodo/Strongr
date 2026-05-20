import SwiftUI
import SwiftData

struct TemplateOverlay: View {
    @Environment(\.modelContext) private var modelContext
    let template: WorkoutTemplate

    @Binding var activeWorkout: Workout?
    @Binding var showingActiveWorkout: Bool
    var onDismiss: () -> Void

    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            // Card
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text(template.name)
                        .font(.title2.bold())
                    Spacer()
                    Button {
                        onDismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 12)

                Divider()

                // Exercise list
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(template.sortedExercises) { exercise in
                            HStack {
                                Text(exercise.displayName)
                                    .font(.body)
                                Spacer()
                                Text("\(exercise.defaultSets)×\(exercise.defaultReps)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    .padding(.vertical, 12)
                }
                .frame(maxHeight: 300)

                Divider()

                // Start button
                Button {
                    startFromTemplate()
                } label: {
                    Text("Start Workout")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(.blue, in: RoundedRectangle(cornerRadius: 12))
                }
                .padding(20)
            }
            .background(.background, in: RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.15), radius: 20, y: 10)
            .padding(.horizontal, 24)
        }
        .transition(.opacity)
        .animation(.easeInOut(duration: 0.2), value: true)
    }

    private func startFromTemplate() {
        let workout = Workout(name: template.name)
        modelContext.insert(workout)

        for templateExercise in template.sortedExercises {
            let exercise = WorkoutExercise(
                name: templateExercise.exerciseName,
                equipment: templateExercise.equipment,
                sortOrder: templateExercise.sortOrder
            )
            exercise.workout = workout

            for setNum in 1...templateExercise.defaultSets {
                let set = ExerciseSet(setNumber: setNum)
                set.exercise = exercise
            }
        }

        onDismiss()
        activeWorkout = workout
        showingActiveWorkout = true
    }
}
