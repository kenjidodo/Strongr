import SwiftUI
import SwiftData

@main
struct ChatGPTtestApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            ExerciseDefinition.self,
            WorkoutTemplate.self,
            Workout.self,
            UserProfile.self
        ])
    }

    init() {
        do {
            let container = try ModelContainer(for:
                ExerciseDefinition.self,
                WorkoutTemplate.self,
                TemplateExercise.self,
                Workout.self,
                WorkoutExercise.self,
                ExerciseSet.self,
                UserProfile.self
            )
            let context = ModelContext(container)
            SeedData.seedIfNeeded(context: context)
        } catch {
            print("Failed to seed data: \(error)")
        }
    }
}
