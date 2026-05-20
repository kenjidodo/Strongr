import Foundation
import SwiftData

@Model
final class WorkoutTemplate {
    var name: String
    var category: String

    @Relationship(deleteRule: .cascade, inverse: \TemplateExercise.template)
    var templateExercises: [TemplateExercise] = []

    init(name: String, category: String) {
        self.name = name
        self.category = category
    }

    var sortedExercises: [TemplateExercise] {
        templateExercises.sorted { $0.sortOrder < $1.sortOrder }
    }
}

@Model
final class TemplateExercise {
    var exerciseName: String
    var equipment: String
    var defaultSets: Int
    var defaultReps: Int
    var sortOrder: Int
    var template: WorkoutTemplate?

    init(exerciseName: String, equipment: String, defaultSets: Int, defaultReps: Int, sortOrder: Int) {
        self.exerciseName = exerciseName
        self.equipment = equipment
        self.defaultSets = defaultSets
        self.defaultReps = defaultReps
        self.sortOrder = sortOrder
    }

    var displayName: String {
        "\(exerciseName) (\(equipment))"
    }
}
