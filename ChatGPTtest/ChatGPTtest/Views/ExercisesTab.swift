import SwiftUI
import SwiftData
import Charts

struct ExercisesTab: View {
    @Query(sort: \ExerciseDefinition.muscleGroup)
    private var exercises: [ExerciseDefinition]

    @State private var searchText = ""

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

    private var groupedExercises: [(String, [ExerciseDefinition])] {
        let grouped = Dictionary(grouping: filteredExercises) { $0.muscleGroup }
        return grouped.sorted { $0.key < $1.key }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(groupedExercises, id: \.0) { group, exercises in
                    Section(group) {
                        ForEach(exercises) { exercise in
                            NavigationLink {
                                ExerciseProgressView(exercise: exercise)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(exercise.name)
                                            .font(.body)
                                        Text(exercise.equipment)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Exercises")
            .searchable(text: $searchText, prompt: "Search exercises")
        }
    }
}

// MARK: - Exercise Progress View

struct ExerciseProgressView: View {
    let exercise: ExerciseDefinition

    @Query(filter: #Predicate<Workout> { $0.isCompleted },
           sort: \Workout.date, order: .reverse)
    private var allWorkouts: [Workout]

    private var sessions: [ExerciseSession] {
        var results: [ExerciseSession] = []
        for workout in allWorkouts {
            let matching = workout.exercises.filter {
                $0.name == exercise.name && $0.equipment == exercise.equipment
            }
            for match in matching {
                let completed = match.sets.filter { $0.isCompleted }
                if !completed.isEmpty {
                    let sorted = completed.sorted { $0.setNumber < $1.setNumber }
                    let maxWeight = sorted.map(\.weight).max() ?? 0
                    let totalVolume = sorted.reduce(0.0) { $0 + $1.weight * Double($1.reps) }
                    let totalReps = sorted.reduce(0) { $0 + $1.reps }
                    let bestSet = sorted.max { ($0.weight * Double($0.reps)) < ($1.weight * Double($1.reps)) }
                    results.append(ExerciseSession(
                        date: workout.date,
                        maxWeight: maxWeight,
                        totalVolume: totalVolume,
                        totalReps: totalReps,
                        totalSets: sorted.count,
                        bestWeight: bestSet?.weight ?? 0,
                        bestReps: bestSet?.reps ?? 0,
                        sets: sorted
                    ))
                }
            }
        }
        return results.reversed()
    }

    private var chartPoints: [ExerciseChartPoint] {
        sessions.map {
            ExerciseChartPoint(date: $0.date, maxWeight: $0.maxWeight, totalVolume: $0.totalVolume)
        }
    }

    private var personalRecord: Double {
        sessions.map(\.maxWeight).max() ?? 0
    }

    private var averageVolume: Double {
        guard !sessions.isEmpty else { return 0 }
        return sessions.map(\.totalVolume).reduce(0, +) / Double(sessions.count)
    }

    var body: some View {
        List {
            // Stats summary
            Section {
                HStack(spacing: 16) {
                    ProgressStatCard(
                        value: sessions.count > 0 ? "\(Int(personalRecord))" : "—",
                        unit: "lbs",
                        label: "PR Weight",
                        icon: "trophy.fill",
                        color: .yellow
                    )
                    ProgressStatCard(
                        value: "\(sessions.count)",
                        unit: "",
                        label: "Sessions",
                        icon: "calendar",
                        color: .blue
                    )
                    ProgressStatCard(
                        value: sessions.count > 0 ? "\(Int(averageVolume))" : "—",
                        unit: "lbs",
                        label: "Avg Volume",
                        icon: "chart.bar.fill",
                        color: .green
                    )
                }
                .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
            }

            // Weight progression chart
            if chartPoints.count >= 2 {
                Section("Weight Progression") {
                    Chart(chartPoints) { point in
                        LineMark(
                            x: .value("Date", point.date),
                            y: .value("Weight", point.maxWeight)
                        )
                        .foregroundStyle(.blue)
                        .interpolationMethod(.catmullRom)

                        AreaMark(
                            x: .value("Date", point.date),
                            y: .value("Weight", point.maxWeight)
                        )
                        .foregroundStyle(.blue.opacity(0.1))
                        .interpolationMethod(.catmullRom)

                        PointMark(
                            x: .value("Date", point.date),
                            y: .value("Weight", point.maxWeight)
                        )
                        .foregroundStyle(.blue)
                    }
                    .chartYAxisLabel("lbs")
                    .frame(height: 180)
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                }

                Section("Volume Over Time") {
                    Chart(chartPoints) { point in
                        BarMark(
                            x: .value("Date", point.date),
                            y: .value("Volume", point.totalVolume)
                        )
                        .foregroundStyle(.blue.opacity(0.7))
                        .cornerRadius(4)
                    }
                    .chartYAxisLabel("lbs")
                    .frame(height: 180)
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                }
            }

            // Session history
            if sessions.isEmpty {
                Section {
                    ContentUnavailableView(
                        "No Data Yet",
                        systemImage: "chart.line.downtrend.xyaxis",
                        description: Text("Complete a workout with this exercise to see your progress.")
                    )
                }
            } else {
                Section("History") {
                    ForEach(Array(sessions.reversed().prefix(10).enumerated()), id: \.offset) { _, session in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(session.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.subheadline.bold())
                                Spacer()
                                Text("\(session.totalSets) sets")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            ForEach(session.sets) { set in
                                HStack {
                                    Text("Set \(set.setNumber)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .frame(width: 40, alignment: .leading)
                                    Text("\(Int(set.weight)) lbs")
                                        .font(.caption)
                                    Text("×")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text("\(set.reps) reps")
                                        .font(.caption)
                                    Spacer()
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .navigationTitle(exercise.displayName)
    }
}

// MARK: - Supporting Types

struct ExerciseSession {
    let date: Date
    let maxWeight: Double
    let totalVolume: Double
    let totalReps: Int
    let totalSets: Int
    let bestWeight: Double
    let bestReps: Int
    let sets: [ExerciseSet]
}

struct ProgressStatCard: View {
    let value: String
    let unit: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.title2.bold())
                if !unit.isEmpty {
                    Text(unit)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
