import Foundation
import SwiftData

@Model
final class FoodItem {
    var id: UUID = UUID()
    var fdcId: String?          // USDA FoodData Central ID
    var barcode: String?        // EAN/UPC barcode
    var name: String = ""
    var brand: String?

    // Nutrition per 100 g
    var caloriesPer100g: Double = 0
    var proteinPer100g: Double = 0
    var carbsPer100g: Double = 0
    var fatPer100g: Double = 0
    var fiberPer100g: Double = 0
    var sugarPer100g: Double = 0
    var sodiumPer100g: Double = 0
    var saturatedFatPer100g: Double = 0

    // Default serving
    var servingSizeG: Double = 100
    var servingDescription: String = "100 g"

    var isCustom: Bool = false
    var isFavorite: Bool = false
    var useCount: Int = 0       // for recently used sorting
    var createdAt: Date = Date()

    // MARK: - Computed helpers

    var caloriesPerServing: Double { calories(for: servingSizeG) }
    var proteinPerServing: Double  { protein(for: servingSizeG) }
    var carbsPerServing: Double    { carbs(for: servingSizeG) }
    var fatPerServing: Double      { fat(for: servingSizeG) }

    func calories(for grams: Double) -> Double { caloriesPer100g * grams / 100 }
    func protein(for grams: Double) -> Double  { proteinPer100g  * grams / 100 }
    func carbs(for grams: Double) -> Double    { carbsPer100g    * grams / 100 }
    func fat(for grams: Double) -> Double      { fatPer100g      * grams / 100 }
    func fiber(for grams: Double) -> Double    { fiberPer100g    * grams / 100 }

    // MARK: - Inits

    init(
        name: String,
        caloriesPer100g: Double,
        proteinPer100g: Double,
        carbsPer100g: Double,
        fatPer100g: Double,
        fiberPer100g: Double = 0,
        brand: String? = nil,
        fdcId: String? = nil,
        barcode: String? = nil,
        servingSizeG: Double = 100,
        servingDescription: String = "100 g"
    ) {
        self.name = name
        self.caloriesPer100g = caloriesPer100g
        self.proteinPer100g = proteinPer100g
        self.carbsPer100g = carbsPer100g
        self.fatPer100g = fatPer100g
        self.fiberPer100g = fiberPer100g
        self.brand = brand
        self.fdcId = fdcId
        self.barcode = barcode
        self.servingSizeG = servingSizeG
        self.servingDescription = servingDescription
        self.isCustom = fdcId == nil && barcode == nil
    }
}
