import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID = UUID()
    var name: String = ""
    var birthDate: Date = Calendar.current.date(byAdding: .year, value: -25, to: Date()) ?? Date()
    var genderRaw: String = Gender.other.rawValue
    var heightCm: Double = 170.0
    var currentWeightKg: Double = 70.0
    var goalWeightKg: Double = 65.0
    var activityLevelRaw: String = ActivityLevel.moderatelyActive.rawValue
    var dailyCalorieGoal: Int = 2000
    var proteinGoalG: Double = 150.0
    var carbGoalG: Double = 200.0
    var fatGoalG: Double = 65.0
    var waterGoalML: Double = 2000.0
    var isActive: Bool = false
    var avatarSymbol: String = "person.circle.fill"
    var createdAt: Date = Date()

    var gender: Gender {
        get { Gender(rawValue: genderRaw) ?? .other }
        set { genderRaw = newValue.rawValue }
    }

    var activityLevel: ActivityLevel {
        get { ActivityLevel(rawValue: activityLevelRaw) ?? .moderatelyActive }
        set { activityLevelRaw = newValue.rawValue }
    }

    var age: Int {
        Calendar.current.dateComponents([.year], from: birthDate, to: Date()).year ?? 25
    }

    // Mifflin-St Jeor × activity multiplier
    var tdee: Double {
        let w = 10 * currentWeightKg
        let h = 6.25 * heightCm
        let a = 5.0 * Double(age)
        let base = gender == .male ? (w + h - a + 5) : (w + h - a - 161)
        return max(1200, base * activityLevel.multiplier)
    }

    init(name: String, gender: Gender = .other, heightCm: Double = 170, weightKg: Double = 70) {
        self.name = name
        self.genderRaw = gender.rawValue
        self.heightCm = heightCm
        self.currentWeightKg = weightKg
        self.goalWeightKg = max(50, weightKg - 5)
    }

    // MARK: - Enums

    enum Gender: String, CaseIterable, Codable {
        case male, female, other

        var displayName: String {
            switch self {
            case .male: return "Male"
            case .female: return "Female"
            case .other: return "Other"
            }
        }
    }

    enum ActivityLevel: String, CaseIterable, Codable {
        case sedentary, lightlyActive, moderatelyActive, veryActive, extraActive

        var displayName: String {
            switch self {
            case .sedentary: return "Sedentary (desk job, no exercise)"
            case .lightlyActive: return "Lightly Active (1-3 days/week)"
            case .moderatelyActive: return "Moderately Active (3-5 days/week)"
            case .veryActive: return "Very Active (6-7 days/week)"
            case .extraActive: return "Extra Active (physical job + training)"
            }
        }

        var shortName: String {
            switch self {
            case .sedentary: return "Sedentary"
            case .lightlyActive: return "Light"
            case .moderatelyActive: return "Moderate"
            case .veryActive: return "Very Active"
            case .extraActive: return "Extra Active"
            }
        }

        var multiplier: Double {
            switch self {
            case .sedentary: return 1.2
            case .lightlyActive: return 1.375
            case .moderatelyActive: return 1.55
            case .veryActive: return 1.725
            case .extraActive: return 1.9
            }
        }
    }
}
