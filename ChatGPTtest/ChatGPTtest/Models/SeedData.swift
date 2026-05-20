import Foundation
import SwiftData

struct SeedData {
    static func seedIfNeeded(context: ModelContext) {
        // Check if we already have exercises seeded
        let descriptor = FetchDescriptor<ExerciseDefinition>()
        let count = (try? context.fetchCount(descriptor)) ?? 0
        guard count == 0 else { return }

        // Seed exercises
        let exercises = allExercises()
        for exercise in exercises {
            context.insert(exercise)
        }

        // Seed templates
        let templates = allTemplates()
        for template in templates {
            context.insert(template)
        }

        try? context.save()
    }

    static func allExercises() -> [ExerciseDefinition] {
        [
            // Chest
            ExerciseDefinition(name: "Bench Press", equipment: "Barbell", muscleGroup: "Chest"),
            ExerciseDefinition(name: "Incline Bench Press", equipment: "Barbell", muscleGroup: "Chest"),
            ExerciseDefinition(name: "Chest Fly", equipment: "Cable", muscleGroup: "Chest"),
            ExerciseDefinition(name: "Dumbbell Press", equipment: "Dumbbell", muscleGroup: "Chest"),
            ExerciseDefinition(name: "Incline Dumbbell Press", equipment: "Dumbbell", muscleGroup: "Chest"),

            // Back
            ExerciseDefinition(name: "Barbell Row", equipment: "Barbell", muscleGroup: "Back"),
            ExerciseDefinition(name: "Lat Pulldown", equipment: "Cable", muscleGroup: "Back"),
            ExerciseDefinition(name: "Seated Cable Row", equipment: "Cable", muscleGroup: "Back"),
            ExerciseDefinition(name: "Pull-up", equipment: "Bodyweight", muscleGroup: "Back"),
            ExerciseDefinition(name: "Dumbbell Row", equipment: "Dumbbell", muscleGroup: "Back"),

            // Shoulders
            ExerciseDefinition(name: "Overhead Press", equipment: "Barbell", muscleGroup: "Shoulders"),
            ExerciseDefinition(name: "Lateral Raise", equipment: "Dumbbell", muscleGroup: "Shoulders"),
            ExerciseDefinition(name: "Face Pull", equipment: "Cable", muscleGroup: "Shoulders"),
            ExerciseDefinition(name: "Rear Delt Fly", equipment: "Dumbbell", muscleGroup: "Shoulders"),
            ExerciseDefinition(name: "Arnold Press", equipment: "Dumbbell", muscleGroup: "Shoulders"),

            // Legs
            ExerciseDefinition(name: "Squat", equipment: "Barbell", muscleGroup: "Legs"),
            ExerciseDefinition(name: "Romanian Deadlift", equipment: "Barbell", muscleGroup: "Legs"),
            ExerciseDefinition(name: "Leg Press", equipment: "Machine", muscleGroup: "Legs"),
            ExerciseDefinition(name: "Leg Curl", equipment: "Machine", muscleGroup: "Legs"),
            ExerciseDefinition(name: "Leg Extension", equipment: "Machine", muscleGroup: "Legs"),
            ExerciseDefinition(name: "Calf Raise", equipment: "Machine", muscleGroup: "Legs"),
            ExerciseDefinition(name: "Bulgarian Split Squat", equipment: "Dumbbell", muscleGroup: "Legs"),
            ExerciseDefinition(name: "Hip Thrust", equipment: "Barbell", muscleGroup: "Legs"),

            // Arms
            ExerciseDefinition(name: "Barbell Curl", equipment: "Barbell", muscleGroup: "Arms"),
            ExerciseDefinition(name: "Tricep Pushdown", equipment: "Cable", muscleGroup: "Arms"),
            ExerciseDefinition(name: "Hammer Curl", equipment: "Dumbbell", muscleGroup: "Arms"),
            ExerciseDefinition(name: "Skull Crusher", equipment: "Barbell", muscleGroup: "Arms"),
            ExerciseDefinition(name: "Preacher Curl", equipment: "Barbell", muscleGroup: "Arms"),
            ExerciseDefinition(name: "Tricep Dip", equipment: "Bodyweight", muscleGroup: "Arms"),

            // Core
            ExerciseDefinition(name: "Hanging Leg Raise", equipment: "Bodyweight", muscleGroup: "Core"),
            ExerciseDefinition(name: "Cable Crunch", equipment: "Cable", muscleGroup: "Core"),
            ExerciseDefinition(name: "Plank", equipment: "Bodyweight", muscleGroup: "Core"),
        ]
    }

    static func allTemplates() -> [WorkoutTemplate] {
        [upperA(), upperB(), lowerA(), lowerB()]
    }

    private static func upperA() -> WorkoutTemplate {
        let template = WorkoutTemplate(name: "Upper A", category: "Strength Training")
        template.templateExercises = [
            TemplateExercise(exerciseName: "Bench Press", equipment: "Barbell", defaultSets: 4, defaultReps: 8, sortOrder: 0),
            TemplateExercise(exerciseName: "Barbell Row", equipment: "Barbell", defaultSets: 4, defaultReps: 8, sortOrder: 1),
            TemplateExercise(exerciseName: "Overhead Press", equipment: "Barbell", defaultSets: 3, defaultReps: 10, sortOrder: 2),
            TemplateExercise(exerciseName: "Lat Pulldown", equipment: "Cable", defaultSets: 3, defaultReps: 10, sortOrder: 3),
            TemplateExercise(exerciseName: "Lateral Raise", equipment: "Dumbbell", defaultSets: 3, defaultReps: 12, sortOrder: 4),
            TemplateExercise(exerciseName: "Barbell Curl", equipment: "Barbell", defaultSets: 3, defaultReps: 10, sortOrder: 5),
            TemplateExercise(exerciseName: "Tricep Pushdown", equipment: "Cable", defaultSets: 3, defaultReps: 10, sortOrder: 6),
        ]
        return template
    }

    private static func upperB() -> WorkoutTemplate {
        let template = WorkoutTemplate(name: "Upper B", category: "Strength Training")
        template.templateExercises = [
            TemplateExercise(exerciseName: "Incline Bench Press", equipment: "Barbell", defaultSets: 4, defaultReps: 10, sortOrder: 0),
            TemplateExercise(exerciseName: "Seated Cable Row", equipment: "Cable", defaultSets: 4, defaultReps: 10, sortOrder: 1),
            TemplateExercise(exerciseName: "Dumbbell Press", equipment: "Dumbbell", defaultSets: 3, defaultReps: 10, sortOrder: 2),
            TemplateExercise(exerciseName: "Pull-up", equipment: "Bodyweight", defaultSets: 3, defaultReps: 8, sortOrder: 3),
            TemplateExercise(exerciseName: "Face Pull", equipment: "Cable", defaultSets: 3, defaultReps: 15, sortOrder: 4),
            TemplateExercise(exerciseName: "Hammer Curl", equipment: "Dumbbell", defaultSets: 3, defaultReps: 10, sortOrder: 5),
            TemplateExercise(exerciseName: "Skull Crusher", equipment: "Barbell", defaultSets: 3, defaultReps: 10, sortOrder: 6),
        ]
        return template
    }

    private static func lowerA() -> WorkoutTemplate {
        let template = WorkoutTemplate(name: "Lower A", category: "Strength Training")
        template.templateExercises = [
            TemplateExercise(exerciseName: "Squat", equipment: "Barbell", defaultSets: 4, defaultReps: 6, sortOrder: 0),
            TemplateExercise(exerciseName: "Romanian Deadlift", equipment: "Barbell", defaultSets: 3, defaultReps: 10, sortOrder: 1),
            TemplateExercise(exerciseName: "Leg Press", equipment: "Machine", defaultSets: 3, defaultReps: 12, sortOrder: 2),
            TemplateExercise(exerciseName: "Leg Curl", equipment: "Machine", defaultSets: 3, defaultReps: 12, sortOrder: 3),
            TemplateExercise(exerciseName: "Calf Raise", equipment: "Machine", defaultSets: 4, defaultReps: 15, sortOrder: 4),
            TemplateExercise(exerciseName: "Hanging Leg Raise", equipment: "Bodyweight", defaultSets: 3, defaultReps: 12, sortOrder: 5),
        ]
        return template
    }

    private static func lowerB() -> WorkoutTemplate {
        let template = WorkoutTemplate(name: "Lower B", category: "Strength Training")
        template.templateExercises = [
            TemplateExercise(exerciseName: "Leg Press", equipment: "Machine", defaultSets: 4, defaultReps: 10, sortOrder: 0),
            TemplateExercise(exerciseName: "Bulgarian Split Squat", equipment: "Dumbbell", defaultSets: 3, defaultReps: 10, sortOrder: 1),
            TemplateExercise(exerciseName: "Leg Extension", equipment: "Machine", defaultSets: 3, defaultReps: 12, sortOrder: 2),
            TemplateExercise(exerciseName: "Leg Curl", equipment: "Machine", defaultSets: 3, defaultReps: 12, sortOrder: 3),
            TemplateExercise(exerciseName: "Calf Raise", equipment: "Machine", defaultSets: 4, defaultReps: 15, sortOrder: 4),
            TemplateExercise(exerciseName: "Cable Crunch", equipment: "Cable", defaultSets: 3, defaultReps: 15, sortOrder: 5),
        ]
        return template
    }
}
