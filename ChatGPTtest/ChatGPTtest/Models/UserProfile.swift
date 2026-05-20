import Foundation
import SwiftData

@Model
final class UserProfile {
    var name: String
    var heightInches: Double
    var weightLbs: Double
    var age: Int
    var defaultRestTime: Int // seconds

    init(name: String, heightInches: Double = 70, weightLbs: Double = 160, age: Int = 25, defaultRestTime: Int = 90) {
        self.name = name
        self.heightInches = heightInches
        self.weightLbs = weightLbs
        self.age = age
        self.defaultRestTime = defaultRestTime
    }

    var heightFormatted: String {
        let feet = Int(heightInches) / 12
        let inches = Int(heightInches) % 12
        return "\(feet)'\(inches)\""
    }
}
