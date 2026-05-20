import SwiftUI
import SwiftData
import Charts
import UserNotifications

struct ActiveWorkoutView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var workout: Workout
    @Query private var profiles: [UserProfile]

    var onMinimize: () -> Void
    var onFinish: (Workout) -> Void
    var onCancel: () -> Void

    @State private var showingExercisePicker = false
    @State private var showingCancelConfirmation = false
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var workoutName: String = ""

    // Rest timer
    @State private var restTimerActive = false
    @State private var restTimeRemaining: Int = 0
    @State private var restTimer: Timer?
    @State private var restDuration: Int = 90
    @State private var showingRestSettings = false

    // Exercise detail
    @State private var selectedExerciseForDetail: WorkoutExercise?

    private var defaultRestTime: Int {
        profiles.first?.defaultRestTime ?? 90
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                List {
                    // Spacer for rest timer when active
                    if restTimerActive {
                        Section {
                            Color.clear.frame(height: 50)
                        }
                        .listRowBackground(Color.clear)
                    }

                    Section {
                        HStack {
                            Image(systemName: "clock")
                                .foregroundStyle(.blue)
                            Text(formattedElapsedTime)
                                .font(.headline.monospacedDigit())
                            Spacer()
                            TextField("Workout Name", text: $workoutName)
                                .font(.subheadline)
                                .multilineTextAlignment(.trailing)
                                .foregroundStyle(.secondary)
                                .onChange(of: workoutName) { _, newValue in
                                    workout.name = newValue
                                }
                        }
                    }

                    ForEach(workout.sortedExercises) { exercise in
                        ExerciseSection(
                            exercise: exercise,
                            onCompletedSet: { startRestTimer() },
                            onTapExerciseName: { selectedExerciseForDetail = exercise }
                        )
                    }

                    Section {
                        Button {
                            showingExercisePicker = true
                        } label: {
                            Label("Add Exercise", systemImage: "plus.circle.fill")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(.blue, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                    }

                    Section {
                        Button(role: .destructive) {
                            showingCancelConfirmation = true
                        } label: {
                            Text("Cancel Workout")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(.red, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                    }
                }

                // Rest timer at top
                if restTimerActive {
                    RestTimerBar(
                        timeRemaining: restTimeRemaining,
                        totalDuration: restDuration,
                        onDismiss: { stopRestTimer() },
                        onAddTime: { addRestTime(30) },
                        onSettings: { showingRestSettings = true }
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.easeInOut, value: restTimerActive)
            .navigationTitle(workout.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        onMinimize()
                    } label: {
                        Image(systemName: "chevron.down")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Finish") {
                        finishWorkout()
                    }
                    .bold()
                    .disabled(workout.exercises.isEmpty)
                }
            }
            .sheet(isPresented: $showingExercisePicker) {
                ExercisePickerView { definition in
                    addExercise(from: definition)
                }
            }
            .sheet(item: $selectedExerciseForDetail) { exercise in
                ExerciseDetailPopup(exercise: exercise)
                    .presentationDetents([.medium])
            }
            .sheet(isPresented: $showingRestSettings) {
                RestTimeSettingsView(
                    restDuration: $restDuration,
                    profile: profiles.first
                )
                .presentationDetents([.medium])
            }
            .confirmationDialog("Cancel Workout?", isPresented: $showingCancelConfirmation, titleVisibility: .visible) {
                Button("Cancel Workout", role: .destructive) {
                    cancelWorkout()
                }
                Button("Keep Going", role: .cancel) {}
            } message: {
                Text("This will discard the current workout.")
            }
        }
        .onAppear {
            workoutName = workout.name
            restDuration = defaultRestTime
            startTimer()
            requestNotificationPermission()
        }
        .onDisappear {
            stopTimer()
            stopRestTimer()
        }
    }

    private var formattedElapsedTime: String {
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

    private func startRestTimer() {
        stopRestTimer()
        restTimeRemaining = restDuration
        restTimerActive = true
        restTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if restTimeRemaining > 0 {
                restTimeRemaining -= 1
            } else {
                stopRestTimer()
            }
        }

        // Schedule notification
        scheduleRestNotification(seconds: restDuration)
    }

    private func stopRestTimer() {
        restTimer?.invalidate()
        restTimer = nil
        restTimerActive = false
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["rest-timer"])
    }

    private func addRestTime(_ seconds: Int) {
        restTimeRemaining += seconds
        // Reschedule notification
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["rest-timer"])
        scheduleRestNotification(seconds: restTimeRemaining)
    }

    private func addExercise(from definition: ExerciseDefinition) {
        let sortOrder = workout.exercises.count
        let exercise = WorkoutExercise(
            name: definition.name,
            equipment: definition.equipment,
            sortOrder: sortOrder
        )
        exercise.workout = workout

        let set = ExerciseSet(setNumber: 1)
        set.exercise = exercise
    }

    private func finishWorkout() {
        stopTimer()
        stopRestTimer()
        workout.duration = elapsedTime
        workout.isCompleted = true
        try? modelContext.save()
        onFinish(workout)
    }

    private func cancelWorkout() {
        stopTimer()
        stopRestTimer()
        onCancel()
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    private func scheduleRestNotification(seconds: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Rest Timer Done"
        content.body = "Time to start your next set!"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(seconds), repeats: false)
        let request = UNNotificationRequest(identifier: "rest-timer", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}

// MARK: - Rest Timer Bar (Top)

struct RestTimerBar: View {
    let timeRemaining: Int
    let totalDuration: Int
    let onDismiss: () -> Void
    let onAddTime: () -> Void
    var onSettings: (() -> Void)? = nil

    private var progress: Double {
        guard totalDuration > 0 else { return 0 }
        return Double(totalDuration - timeRemaining) / Double(totalDuration)
    }

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Image(systemName: "timer")
                    .foregroundStyle(.blue)
                Text("Rest Timer")
                    .font(.subheadline.bold())

                Spacer()

                Text(formatTime(timeRemaining))
                    .font(.title3.bold().monospacedDigit())

                Spacer()

                Button("+30s") {
                    onAddTime()
                }
                .font(.caption.bold())
                .buttonStyle(.bordered)

                if let onSettings {
                    Button {
                        onSettings()
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                Button {
                    onDismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
            }

            ProgressView(value: progress)
                .tint(.blue)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
    }

    private func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
}

// MARK: - Rest Time Settings

struct RestTimeSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var restDuration: Int
    var profile: UserProfile?

    private let presets = [30, 60, 90, 120, 180, 300]

    var body: some View {
        NavigationStack {
            List {
                Section("Default Rest Time") {
                    ForEach(presets, id: \.self) { seconds in
                        Button {
                            restDuration = seconds
                            profile?.defaultRestTime = seconds
                            dismiss()
                        } label: {
                            HStack {
                                Text(formatTime(seconds))
                                    .foregroundStyle(.primary)
                                Spacer()
                                if restDuration == seconds {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                    }
                }

                Section {
                    Stepper(value: $restDuration, in: 10...600, step: 10) {
                        Text("Custom: \(formatTime(restDuration))")
                    }
                    .onChange(of: restDuration) { _, newValue in
                        profile?.defaultRestTime = newValue
                    }
                }
            }
            .navigationTitle("Rest Timer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        if s == 0 {
            return "\(m) min"
        }
        return "\(m):\(String(format: "%02d", s))"
    }
}

// MARK: - Exercise Section

struct ExerciseSection: View {
    @Bindable var exercise: WorkoutExercise
    @Environment(\.modelContext) private var modelContext
    var onCompletedSet: () -> Void
    var onTapExerciseName: () -> Void

    var body: some View {
        Section {
            // Column headers
            HStack {
                Text("Set")
                    .frame(width: 35, alignment: .leading)
                Text("Previous")
                    .frame(maxWidth: .infinity, alignment: .center)
                Text("lbs")
                    .frame(width: 65, alignment: .center)
                Text("Reps")
                    .frame(width: 50, alignment: .center)
                Image(systemName: "checkmark")
                    .frame(width: 30)
            }
            .font(.caption.bold())
            .foregroundStyle(.secondary)

            ForEach(exercise.sortedSets) { set in
                SetRow(set: set, onCompleted: onCompletedSet)
            }
            .onDelete { offsets in
                deleteSet(at: offsets)
            }

            Button {
                addSet()
            } label: {
                Label("Add Set", systemImage: "plus")
                    .font(.subheadline)
            }
        } header: {
            Button {
                onTapExerciseName()
            } label: {
                Text(exercise.displayName)
                    .font(.headline)
                    .foregroundStyle(.blue)
            }
        }
    }

    private func addSet() {
        let nextNumber = (exercise.sets.map { $0.setNumber }.max() ?? 0) + 1
        let set = ExerciseSet(setNumber: nextNumber)
        set.exercise = exercise
    }

    private func deleteSet(at offsets: IndexSet) {
        let sorted = exercise.sortedSets
        for index in offsets {
            let set = sorted[index]
            modelContext.delete(set)
        }
        DispatchQueue.main.async {
            for (i, set) in exercise.sortedSets.enumerated() {
                set.setNumber = i + 1
            }
        }
    }
}

// MARK: - Set Row

struct SetRow: View {
    @Bindable var set: ExerciseSet
    var onCompleted: () -> Void

    var body: some View {
        HStack {
            Text("\(set.setNumber)")
                .frame(width: 35, alignment: .leading)
                .font(.subheadline.bold())

            Text("—")
                .frame(maxWidth: .infinity, alignment: .center)
                .font(.caption)
                .foregroundStyle(.tertiary)

            TextField("0", value: $set.weight, format: .number)
                .keyboardType(.decimalPad)
                .textFieldStyle(.roundedBorder)
                .frame(width: 65)
                .multilineTextAlignment(.center)

            TextField("0", value: $set.reps, format: .number)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .frame(width: 50)
                .multilineTextAlignment(.center)

            Button {
                set.isCompleted.toggle()
                if set.isCompleted {
                    onCompleted()
                }
            } label: {
                Image(systemName: set.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(set.isCompleted ? .green : .secondary)
                    .font(.title3)
            }
            .frame(width: 30)
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Exercise Detail Popup

struct ExerciseDetailPopup: View {
    let exercise: WorkoutExercise
    @Environment(\.dismiss) private var dismiss

    @Query(filter: #Predicate<Workout> { $0.isCompleted },
           sort: \Workout.date, order: .reverse)
    private var allWorkouts: [Workout]

    private var previousSessions: [(date: Date, sets: [ExerciseSet])] {
        var results: [(date: Date, sets: [ExerciseSet])] = []
        for workout in allWorkouts {
            let matching = workout.exercises.filter { $0.name == exercise.name && $0.equipment == exercise.equipment }
            for match in matching {
                let completedSets = match.sets.filter { $0.isCompleted }
                if !completedSets.isEmpty {
                    results.append((date: workout.date, sets: completedSets.sorted { $0.setNumber < $1.setNumber }))
                }
            }
            if results.count >= 20 { break }
        }
        return results.reversed()
    }

    private var chartData: [ExerciseChartPoint] {
        previousSessions.map { session in
            let maxWeight = session.sets.map(\.weight).max() ?? 0
            let totalVolume = session.sets.reduce(0.0) { $0 + $1.weight * Double($1.reps) }
            return ExerciseChartPoint(
                date: session.date,
                maxWeight: maxWeight,
                totalVolume: totalVolume
            )
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if chartData.count >= 2 {
                    Section("Weight Progression") {
                        Chart(chartData) { point in
                            LineMark(
                                x: .value("Date", point.date),
                                y: .value("Weight", point.maxWeight)
                            )
                            .foregroundStyle(.blue)
                            .interpolationMethod(.catmullRom)

                            PointMark(
                                x: .value("Date", point.date),
                                y: .value("Weight", point.maxWeight)
                            )
                            .foregroundStyle(.blue)
                        }
                        .chartYAxisLabel("lbs")
                        .frame(height: 160)
                        .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                    }

                    Section("Volume Over Time") {
                        Chart(chartData) { point in
                            BarMark(
                                x: .value("Date", point.date),
                                y: .value("Volume", point.totalVolume)
                            )
                            .foregroundStyle(.blue.opacity(0.7))
                            .cornerRadius(4)
                        }
                        .chartYAxisLabel("lbs")
                        .frame(height: 160)
                        .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                    }
                }

                Section("Current") {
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
                                    .font(.caption)
                            }
                        }
                        .font(.subheadline)
                    }
                }

                if !previousSessions.isEmpty {
                    Section("Previous Sessions") {
                        ForEach(Array(previousSessions.reversed().prefix(5).enumerated()), id: \.offset) { _, session in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(session.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption.bold())
                                    .foregroundStyle(.secondary)
                                ForEach(session.sets) { set in
                                    Text("\(Int(set.weight)) lbs × \(set.reps) reps")
                                        .font(.subheadline)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }
                } else {
                    Section {
                        Text("No previous data for this exercise.")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(exercise.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct ExerciseChartPoint: Identifiable {
    let id = UUID()
    let date: Date
    let maxWeight: Double
    let totalVolume: Double
}
