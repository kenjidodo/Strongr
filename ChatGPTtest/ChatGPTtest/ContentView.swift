import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    @State private var selectedTab = 0
    @State private var activeWorkout: Workout?
    @State private var workoutExpanded = false
    @State private var showingWorkoutSummary = false
    @State private var completedWorkout: Workout?
    @State private var showOnboarding = false

    private var hasProfile: Bool { !profiles.isEmpty }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                Tab("Today", systemImage: "house", value: 0) {
                    TodayView(
                        selectedTab: $selectedTab,
                        activeWorkout: $activeWorkout
                    )
                }
                Tab("Workout", systemImage: "figure.strengthtraining.traditional", value: 1) {
                    WorkoutTab(
                        activeWorkout: $activeWorkout
                    )
                }
                Tab("Exercises", systemImage: "figure.strengthtraining.traditional", value: 2) {
                    ExercisesTab()
                }
                Tab("History", systemImage: "clock", value: 3) {
                    HistoryView()
                }
                Tab("Profile", systemImage: "person", value: 4) {
                    ProfileView()
                }
            }
            .padding(.bottom, activeWorkout != nil && !workoutExpanded ? 60 : 0)

            // Minimized workout bar
            if let workout = activeWorkout, !workoutExpanded {
                MinimizedWorkoutBar(workout: workout) {
                    withAnimation(.spring(response: 0.35)) {
                        workoutExpanded = true
                    }
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: activeWorkout != nil)
        .fullScreenCover(isPresented: $workoutExpanded) {
            if let workout = activeWorkout {
                ActiveWorkoutView(
                    workout: workout,
                    onMinimize: {
                        workoutExpanded = false
                    },
                    onFinish: { finished in
                        workoutExpanded = false
                        completedWorkout = finished
                        activeWorkout = nil
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                            showingWorkoutSummary = true
                        }
                    },
                    onCancel: {
                        workoutExpanded = false
                        if let w = activeWorkout {
                            modelContext.delete(w)
                            try? modelContext.save()
                        }
                        activeWorkout = nil
                    }
                )
            }
        }
        .fullScreenCover(isPresented: $showingWorkoutSummary) {
            if let workout = completedWorkout {
                WorkoutSummaryView(
                    workout: workout,
                    isPresented: $showingWorkoutSummary
                )
            }
        }
        .onChange(of: activeWorkout) { _, newValue in
            if newValue != nil && !workoutExpanded {
                withAnimation(.spring(response: 0.35)) {
                    workoutExpanded = true
                }
            }
        }
        .onAppear {
            if !hasProfile {
                showOnboarding = true
            }
        }
        .sheet(isPresented: $showOnboarding, onDismiss: {
            // If they dismissed without creating, that's fine
        }) {
            OnboardingView()
                .interactiveDismissDisabled(!hasProfile)
        }
    }
}

// MARK: - Minimized Workout Bar

struct MinimizedWorkoutBar: View {
    let workout: Workout
    let onTap: () -> Void

    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.body.bold())
                    .foregroundStyle(.blue)

                VStack(alignment: .leading, spacing: 2) {
                    Text(workout.name)
                        .font(.subheadline.bold())
                        .foregroundStyle(.primary)
                    Text("\(workout.exercises.count) exercises")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(formattedElapsed)
                    .font(.subheadline.bold().monospacedDigit())
                    .foregroundStyle(.blue)

                Image(systemName: "chevron.up")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.1), radius: 8, y: 2)
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 4)
        .onAppear { startTimer() }
        .onDisappear { stopTimer() }
    }

    private var formattedElapsed: String {
        let hours = Int(elapsedTime) / 3600
        let minutes = (Int(elapsedTime) % 3600) / 60
        let seconds = Int(elapsedTime) % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func startTimer() {
        elapsedTime = Date.now.timeIntervalSince(workout.date)
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            elapsedTime = Date.now.timeIntervalSince(workout.date)
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            ExerciseDefinition.self,
            WorkoutTemplate.self,
            Workout.self,
            UserProfile.self
        ])
}
