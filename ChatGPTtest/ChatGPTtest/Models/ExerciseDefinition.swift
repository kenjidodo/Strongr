import Foundation
import SwiftData

@Model
final class ExerciseDefinition {
    var name: String
    var equipment: String
    var muscleGroup: String

    init(name: String, equipment: String, muscleGroup: String) {
        self.name = name
        self.equipment = equipment
        self.muscleGroup = muscleGroup
    }

    var displayName: String {
        "\(name) (\(equipment))"
    }
}
