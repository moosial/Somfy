import Foundation
import SwiftData

@Model
final class MealEntry {
    var id: UUID = UUID()
    var profileId: UUID = UUID()
    var mealTypeRaw: String = MealType.breakfast.rawValue
    var foodName: String = ""
    var brand: String?
    var amountG: Double = 100
    var calories: Double = 0
    var protein: Double = 0
    var carbs: Double = 0
    var fat: Double = 0
    var fiber: Double = 0
    var fdcId: String?
    var barcode: String?
    var addedViaSpeech: Bool = false
    var loggedAt: Date = Date()

    var mealType: MealType {
        get { MealType(rawValue: mealTypeRaw) ?? .breakfast }
        set { mealTypeRaw = newValue.rawValue }
    }

    // MARK: - Init from FoodItem

    init(foodItem: FoodItem, amountG: Double, mealType: MealType, profileId: UUID, viaSpeech: Bool = false) {
        self.profileId = profileId
        self.foodName = foodItem.name
        self.brand = foodItem.brand
        self.amountG = amountG
        self.calories = foodItem.calories(for: amountG)
        self.protein = foodItem.protein(for: amountG)
        self.carbs = foodItem.carbs(for: amountG)
        self.fat = foodItem.fat(for: amountG)
        self.fiber = foodItem.fiber(for: amountG)
        self.fdcId = foodItem.fdcId
        self.barcode = foodItem.barcode
        self.mealTypeRaw = mealType.rawValue
        self.addedViaSpeech = viaSpeech
    }

    // MARK: - MealType

    enum MealType: String, CaseIterable, Codable {
        case breakfast, lunch, dinner, snacks

        var displayName: String {
            switch self {
            case .breakfast: return "Breakfast"
            case .lunch: return "Lunch"
            case .dinner: return "Dinner"
            case .snacks: return "Snacks"
            }
        }

        var icon: String {
            switch self {
            case .breakfast: return "sunrise.fill"
            case .lunch: return "sun.max.fill"
            case .dinner: return "moon.stars.fill"
            case .snacks: return "leaf.fill"
            }
        }

        var sortOrder: Int {
            switch self {
            case .breakfast: return 0
            case .lunch: return 1
            case .dinner: return 2
            case .snacks: return 3
            }
        }
    }
}
