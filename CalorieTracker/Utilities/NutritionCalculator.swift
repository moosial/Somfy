import Foundation

/// Pure functions for nutrition math — no SwiftData dependencies.
enum NutritionCalculator {

    // MARK: - Calorie breakdown

    struct MacroCalories {
        let fromProtein: Double
        let fromCarbs: Double
        let fromFat: Double
        var total: Double { fromProtein + fromCarbs + fromFat }

        func percent(of macro: WritableKeyPath<MacroCalories, Double>) -> Double {
            guard total > 0 else { return 0 }
            return self[keyPath: macro] / total
        }
    }

    static func macroCalories(protein: Double, carbs: Double, fat: Double) -> MacroCalories {
        MacroCalories(
            fromProtein: protein * Constants.Nutrition.caloriesPerGramProtein,
            fromCarbs:   carbs   * Constants.Nutrition.caloriesPerGramCarb,
            fromFat:     fat     * Constants.Nutrition.caloriesPerGramFat
        )
    }

    // MARK: - Daily totals from meal entries

    struct DailyTotals {
        var calories: Double = 0
        var protein: Double = 0
        var carbs: Double = 0
        var fat: Double = 0
        var fiber: Double = 0
    }

    static func totals(for entries: [MealEntry]) -> DailyTotals {
        entries.reduce(into: DailyTotals()) { acc, e in
            acc.calories += e.calories
            acc.protein  += e.protein
            acc.carbs    += e.carbs
            acc.fat      += e.fat
            acc.fiber    += e.fiber
        }
    }

    static func totals(for entries: [MealEntry], meal: MealEntry.MealType) -> DailyTotals {
        totals(for: entries.filter { $0.mealType == meal })
    }

    // MARK: - Macro goals from profile

    static func recommendedMacros(calorieGoal: Int) -> (protein: Double, carbs: Double, fat: Double) {
        // Balanced split: 30% protein, 40% carbs, 30% fat
        let kcal = Double(calorieGoal)
        return (
            protein: kcal * 0.30 / Constants.Nutrition.caloriesPerGramProtein,
            carbs:   kcal * 0.40 / Constants.Nutrition.caloriesPerGramCarb,
            fat:     kcal * 0.30 / Constants.Nutrition.caloriesPerGramFat
        )
    }

    // MARK: - Water totals

    static func totalWater(entries: [WaterEntry]) -> Double {
        entries.reduce(0) { $0 + $1.amountML }
    }
}
