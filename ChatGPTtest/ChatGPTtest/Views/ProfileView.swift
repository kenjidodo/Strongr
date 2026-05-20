import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Query(filter: #Predicate<Workout> { $0.isCompleted },
           sort: \Workout.date, order: .reverse)
    private var completedWorkouts: [Workout]

    @State private var showingEditor = false

    private var profile: UserProfile? { profiles.first }

    private var totalHours: Double {
        completedWorkouts.reduce(0) { $0 + $1.duration } / 3600
    }

    private var totalSets: Int {
        completedWorkouts.reduce(0) { total, workout in
            total + workout.exercises.reduce(0) { $0 + $1.sets.filter(\.isCompleted).count }
        }
    }

    private var totalWeight: Double {
        var weight: Double = 0
        for workout in completedWorkouts {
            for exercise in workout.exercises {
                for set in exercise.sets where set.isCompleted {
                    weight += set.weight * Double(set.reps)
                }
            }
        }
        return weight
    }

    private var workoutsThisWeek: Int {
        let calendar = Calendar.current
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        return completedWorkouts.filter { $0.date >= startOfWeek }.count
    }

    private var workoutsThisMonth: Int {
        let calendar = Calendar.current
        let startOfMonth = calendar.dateInterval(of: .month, for: .now)?.start ?? .now
        return completedWorkouts.filter { $0.date >= startOfMonth }.count
    }

    private var favoriteExercise: String? {
        var counts: [String: Int] = [:]
        for workout in completedWorkouts {
            for exercise in workout.exercises {
                counts[exercise.name, default: 0] += 1
            }
        }
        return counts.max(by: { $0.value < $1.value })?.key
    }

    private var memberSince: String {
        if let oldest = completedWorkouts.last {
            return oldest.date.formatted(date: .abbreviated, time: .omitted)
        }
        return "Today"
    }

    var body: some View {
        NavigationStack {
            List {
                // Profile header — tappable to edit
                Section {
                    Button {
                        showingEditor = true
                    } label: {
                        HStack(spacing: 16) {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(.blue)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(profile?.name ?? "User")
                                    .font(.title2.bold())
                                    .foregroundStyle(.primary)

                                if let p = profile {
                                    HStack(spacing: 12) {
                                        Label(p.heightFormatted, systemImage: "ruler")
                                        Label("\(Int(p.weightLbs)) lbs", systemImage: "scalemass")
                                        Label("\(p.age)", systemImage: "calendar")
                                    }
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }

                                Text("Member since \(memberSince)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 8)
                    }
                }

                // Stats overview
                Section("Stats") {
                    StatRow(icon: "flame.fill", color: .orange, label: "Total Workouts", value: "\(completedWorkouts.count)")
                    StatRow(icon: "clock.fill", color: .blue, label: "Total Hours", value: String(format: "%.1f", totalHours))
                    StatRow(icon: "number", color: .purple, label: "Total Sets", value: "\(totalSets)")
                    StatRow(icon: "scalemass.fill", color: .red, label: "Total Volume", value: formatWeight(totalWeight))
                }

                // Activity
                Section("Activity") {
                    StatRow(icon: "calendar", color: .green, label: "This Week", value: "\(workoutsThisWeek) workouts")
                    StatRow(icon: "calendar.badge.clock", color: .teal, label: "This Month", value: "\(workoutsThisMonth) workouts")
                    if let fav = favoriteExercise {
                        StatRow(icon: "star.fill", color: .yellow, label: "Most Performed", value: fav)
                    }
                }

                // Settings
                Section("Settings") {
                    if let p = profile {
                        HStack {
                            Label("Default Rest Time", systemImage: "timer")
                            Spacer()
                            Text(formatRestTime(p.defaultRestTime))
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // Recent workouts
                if !completedWorkouts.isEmpty {
                    Section("Recent Workouts") {
                        ForEach(completedWorkouts.prefix(3)) { workout in
                            NavigationLink {
                                WorkoutDetailView(workout: workout)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(workout.name)
                                            .font(.body)
                                        Text(workout.formattedDate)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text(workout.formattedDuration)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Profile")
            .sheet(isPresented: $showingEditor) {
                if let p = profile {
                    ProfileEditorView(profile: p)
                }
            }
        }
    }

    private func formatWeight(_ weight: Double) -> String {
        if weight >= 1_000_000 {
            return String(format: "%.1fM lbs", weight / 1_000_000)
        } else if weight >= 1_000 {
            return String(format: "%.0fK lbs", weight / 1_000)
        }
        return String(format: "%.0f lbs", weight)
    }

    private func formatRestTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        if s == 0 { return "\(m) min" }
        return "\(m):\(String(format: "%02d", s))"
    }
}

struct StatRow: View {
    let icon: String
    let color: Color
    let label: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)
            Text(label)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Profile Editor

struct ProfileEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var profile: UserProfile

    @State private var name: String = ""
    @State private var heightFeet: Int = 5
    @State private var heightInches: Int = 10
    @State private var weight: String = ""
    @State private var age: String = ""
    @State private var restTime: Int = 90

    var body: some View {
        NavigationStack {
            List {
                Section("Personal Info") {
                    HStack {
                        Text("Name")
                        Spacer()
                        TextField("Name", text: $name)
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section("Body Metrics") {
                    HStack {
                        Text("Height")
                        Spacer()
                        Picker("Feet", selection: $heightFeet) {
                            ForEach(4...7, id: \.self) { ft in
                                Text("\(ft)'").tag(ft)
                            }
                        }
                        .pickerStyle(.menu)
                        Picker("Inches", selection: $heightInches) {
                            ForEach(0...11, id: \.self) { inch in
                                Text("\(inch)\"").tag(inch)
                            }
                        }
                        .pickerStyle(.menu)
                    }

                    HStack {
                        Text("Weight")
                        Spacer()
                        TextField("160", text: $weight)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 80)
                            .multilineTextAlignment(.center)
                        Text("lbs")
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("Age")
                        Spacer()
                        TextField("25", text: $age)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 80)
                            .multilineTextAlignment(.center)
                    }
                }

                Section("Workout Settings") {
                    Stepper(value: $restTime, in: 10...600, step: 10) {
                        HStack {
                            Text("Default Rest Time")
                            Spacer()
                            Text(formatRestTime(restTime))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                    }
                    .bold()
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear {
                name = profile.name
                heightFeet = Int(profile.heightInches) / 12
                heightInches = Int(profile.heightInches) % 12
                weight = "\(Int(profile.weightLbs))"
                age = "\(profile.age)"
                restTime = profile.defaultRestTime
            }
        }
    }

    private func saveChanges() {
        profile.name = name.trimmingCharacters(in: .whitespaces)
        profile.heightInches = Double(heightFeet * 12 + heightInches)
        profile.weightLbs = Double(weight) ?? profile.weightLbs
        profile.age = Int(age) ?? profile.age
        profile.defaultRestTime = restTime
        dismiss()
    }

    private func formatRestTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        if s == 0 { return "\(m) min" }
        return "\(m):\(String(format: "%02d", s))"
    }
}
