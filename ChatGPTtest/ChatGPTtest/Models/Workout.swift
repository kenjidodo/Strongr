import Foundation
import SwiftData

@Model
final class Workout {
    var name: String
    var date: Date
    var duration: TimeInterval
    var isCompleted: Bool

    @Relationship(deleteRule: .cascade, inverse: \WorkoutExercise.workout)
    var exercises: [WorkoutExercise] = []

    init(name: String, date: Date = .now, duration: TimeInterval = 0, isCompleted: Bool = false) {
        self.name = name
        self.date = date
        self.duration = duration
        self.isCompleted = isCompleted
    }

    var sortedExercises: [WorkoutExercise] {
        exercises.sorted { $0.sortOrder < $1.sortOrder }
    }

    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }

    var formattedDate: String {
        date.formatted(date: .abbreviated, time: .shortened)
    }
}

@Model
final class WorkoutExercise {
    var name: String
    var equipment: String
    var sortOrder: Int
    var workout: Workout?

    @Relationship(deleteRule: .cascade, inverse: \ExerciseSet.exercise)
    var sets: [ExerciseSet] = []

    init(name: String, equipment: String, sortOrder: Int) {
        self.name = name
        self.equipment = equipment
        self.sortOrder = sortOrder
    }

    var sortedSets: [ExerciseSet] {
        sets.sorted { $0.setNumber < $1.setNumber }
    }

    var displayName: String {
        "\(name) (\(equipment))"
    }

    var bestSet: ExerciseSet? {
        sets.filter { $0.isCompleted }.max { ($0.weight * Double($0.reps)) < ($1.weight * Double($1.reps)) }
    }
}

@Model
final class ExerciseSet {
    var setNumber: Int
    var weight: Double
    var reps: Int
    var isCompleted: Bool
    var exercise: WorkoutExercise?

    init(setNumber: Int, weight: Double = 0, reps: Int = 0, isCompleted: Bool = false) {
        self.setNumber = setNumber
        self.weight = weight
        self.reps = reps
        self.isCompleted = isCompleted
    }
}
