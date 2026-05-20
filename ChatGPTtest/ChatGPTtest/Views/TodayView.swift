import SwiftUI
import SwiftData
import Charts

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Workout> { $0.isCompleted },
           sort: \Workout.date, order: .reverse)
    private var completedWorkouts: [Workout]
    @Query private var profiles: [UserProfile]

    @Binding var selectedTab: Int
    @Binding var activeWorkout: Workout?

    private var profile: UserProfile? { profiles.first }

    private var workoutsThisWeek: Int {
        let calendar = Calendar.current
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        return completedWorkouts.filter { $0.date >= startOfWeek }.count
    }

    private var totalHours: Double {
        completedWorkouts.reduce(0) { $0 + $1.duration } / 3600
    }

    private var recentWorkouts: [Workout] {
        Array(completedWorkouts.prefix(5))
    }

    private var currentStreak: Int {
        let calendar = Calendar.current
        var streak = 0
        var checkDate = calendar.startOfDay(for: .now)

        let todayWorkouts = completedWorkouts.filter { calendar.isDate($0.date, inSameDayAs: checkDate) }
        if todayWorkouts.isEmpty {
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        }

        while true {
            let dayWorkouts = completedWorkouts.filter { calendar.isDate($0.date, inSameDayAs: checkDate) }
            if dayWorkouts.isEmpty { break }
            streak += 1
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        }
        return streak
    }

    private var weeklyData: [(day: String, count: Int)] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let daySymbols = calendar.shortWeekdaySymbols

        return (0..<7).reversed().map { daysAgo in
            let date = calendar.date(byAdding: .day, value: -daysAgo, to: today)!
            let count = completedWorkouts.filter { calendar.isDate($0.date, inSameDayAs: date) }.count
            let weekday = calendar.component(.weekday, from: date) - 1
            return (day: daySymbols[weekday], count: count)
        }
    }

    private var weeklyVolume: Double {
        let calendar = Calendar.current
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        var volume: Double = 0
        for workout in completedWorkouts where workout.date >= startOfWeek {
            volume += workout.totalWeight
        }
        return volume
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Greeting & streak
                    VStack(alignment: .leading, spacing: 6) {
                        Text(greeting)
                            .font(.largeTitle.bold())
                        if currentStreak > 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "flame.fill")
                                    .foregroundStyle(.orange)
                                Text("\(currentStreak) day streak")
                                    .foregroundStyle(.secondary)
                            }
                            .font(.subheadline)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                    // Start Workout button
                    Button {
                        startEmptyWorkout()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "bolt.fill")
                            Text("Start Workout")
                        }
                        .font(.headline)
                        .padding(.vertical, 14)
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.horizontal)

                    // Stats row
                    HStack(spacing: 12) {
                        MiniStatCard(value: "\(workoutsThisWeek)", label: "This Week", icon: "calendar", color: .blue)
                        MiniStatCard(value: "\(completedWorkouts.count)", label: "Total", icon: "flame.fill", color: .orange)
                        MiniStatCard(value: String(format: "%.0f", totalHours), label: "Hours", icon: "clock.fill", color: .purple)
                    }
                    .padding(.horizontal)

                    // Weekly activity chart
                    VStack(alignment: .leading, spacing: 10) {
                        Text("This Week")
                            .font(.headline)

                        Chart(Array(weeklyData.enumerated()), id: \.offset) { _, item in
                            BarMark(
                                x: .value("Day", item.day),
                                y: .value("Workouts", item.count)
                            )
                            .foregroundStyle(item.count > 0 ? .blue : Color(.systemGray4))
                            .cornerRadius(4)
                        }
                        .chartYAxis(.hidden)
                        .frame(height: 80)

                        if weeklyVolume > 0 {
                            HStack {
                                Text("Volume")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(formatWeight(weeklyVolume))
                                    .font(.caption.bold())
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                    .padding()
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)

                    // Recent workouts
                    if !recentWorkouts.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recent")
                                .font(.headline)
                                .padding(.horizontal)

                            ForEach(recentWorkouts) { workout in
                                NavigationLink {
                                    WorkoutDetailView(workout: workout)
                                } label: {
                                    WorkoutRowView(workout: workout)
                                }
                            }
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Today")
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        let name = profile?.name ?? "there"
        let firstName = name.components(separatedBy: " ").first ?? name
        switch hour {
        case 5..<12: return "Good morning, \(firstName)"
        case 12..<17: return "Good afternoon, \(firstName)"
        default: return "Good evening, \(firstName)"
        }
    }

    private func startEmptyWorkout() {
        let workout = Workout(name: "Workout")
        modelContext.insert(workout)
        try? modelContext.save()
        activeWorkout = workout
    }

    private func formatWeight(_ weight: Double) -> String {
        if weight >= 1_000_000 {
            return String(format: "%.1fM lbs", weight / 1_000_000)
        } else if weight >= 1_000 {
            return String(format: "%.0fK lbs", weight / 1_000)
        }
        return String(format: "%.0f lbs", weight)
    }
}

// MARK: - Mini Stat Card

struct MiniStatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            Text(value)
                .font(.title2.bold())
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}

struct StatCard: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title.bold())
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct WorkoutRowView: View {
    let workout: Workout

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(workout.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Spacer()
                Text(workout.formattedDuration)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Text(workout.formattedDate)
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                if !workout.exercises.isEmpty {
                    Label("\(workout.exercises.count) exercises", systemImage: "figure.strengthtraining.traditional")
                }
                if workout.totalReps > 0 {
                    Label("\(workout.totalReps) reps", systemImage: "repeat")
                }
                if workout.totalWeight > 0 {
                    Label(workout.formattedTotalWeight, systemImage: "scalemass")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal)
    }
}
