import Foundation

/// ~80 common foods used for offline search and NLP matching.
/// All values are per 100 g.
enum BuiltInFoodDatabase {
    static let foods: [FoodItem] = [
        // ── Fruits ────────────────────────────────────────────────────
        FoodItem(name: "Apple",            caloriesPer100g: 52,  proteinPer100g: 0.3, carbsPer100g: 14.0, fatPer100g: 0.2, fiberPer100g: 2.4, servingSizeG: 182, servingDescription: "1 medium (182 g)"),
        FoodItem(name: "Banana",           caloriesPer100g: 89,  proteinPer100g: 1.1, carbsPer100g: 23.0, fatPer100g: 0.3, fiberPer100g: 2.6, servingSizeG: 118, servingDescription: "1 medium (118 g)"),
        FoodItem(name: "Orange",           caloriesPer100g: 47,  proteinPer100g: 0.9, carbsPer100g: 12.0, fatPer100g: 0.1, fiberPer100g: 2.4, servingSizeG: 131, servingDescription: "1 medium (131 g)"),
        FoodItem(name: "Strawberries",     caloriesPer100g: 32,  proteinPer100g: 0.7, carbsPer100g: 7.7,  fatPer100g: 0.3, fiberPer100g: 2.0, servingSizeG: 100),
        FoodItem(name: "Blueberries",      caloriesPer100g: 57,  proteinPer100g: 0.7, carbsPer100g: 14.5, fatPer100g: 0.3, fiberPer100g: 2.4, servingSizeG: 100),
        FoodItem(name: "Grapes",           caloriesPer100g: 69,  proteinPer100g: 0.7, carbsPer100g: 18.1, fatPer100g: 0.2, fiberPer100g: 0.9, servingSizeG: 100),
        FoodItem(name: "Watermelon",       caloriesPer100g: 30,  proteinPer100g: 0.6, carbsPer100g: 7.6,  fatPer100g: 0.2, fiberPer100g: 0.4, servingSizeG: 100),
        FoodItem(name: "Mango",            caloriesPer100g: 60,  proteinPer100g: 0.8, carbsPer100g: 15.0, fatPer100g: 0.4, fiberPer100g: 1.6, servingSizeG: 100),
        FoodItem(name: "Pear",             caloriesPer100g: 57,  proteinPer100g: 0.4, carbsPer100g: 15.2, fatPer100g: 0.1, fiberPer100g: 3.1, servingSizeG: 166, servingDescription: "1 medium (166 g)"),
        FoodItem(name: "Avocado",          caloriesPer100g: 160, proteinPer100g: 2.0, carbsPer100g: 9.0,  fatPer100g: 15.0, fiberPer100g: 7.0, servingSizeG: 68, servingDescription: "½ avocado (68 g)"),

        // ── Vegetables ────────────────────────────────────────────────
        FoodItem(name: "Broccoli",         caloriesPer100g: 34,  proteinPer100g: 2.8, carbsPer100g: 6.6,  fatPer100g: 0.4, fiberPer100g: 2.6),
        FoodItem(name: "Spinach",          caloriesPer100g: 23,  proteinPer100g: 2.9, carbsPer100g: 3.6,  fatPer100g: 0.4, fiberPer100g: 2.2),
        FoodItem(name: "Carrot",           caloriesPer100g: 41,  proteinPer100g: 0.9, carbsPer100g: 9.6,  fatPer100g: 0.2, fiberPer100g: 2.8, servingSizeG: 61, servingDescription: "1 medium (61 g)"),
        FoodItem(name: "Sweet Potato",     caloriesPer100g: 86,  proteinPer100g: 1.6, carbsPer100g: 20.1, fatPer100g: 0.1, fiberPer100g: 3.0, servingSizeG: 130, servingDescription: "1 medium (130 g)"),
        FoodItem(name: "Tomato",           caloriesPer100g: 18,  proteinPer100g: 0.9, carbsPer100g: 3.9,  fatPer100g: 0.2, fiberPer100g: 1.2, servingSizeG: 123, servingDescription: "1 medium (123 g)"),
        FoodItem(name: "Cucumber",         caloriesPer100g: 16,  proteinPer100g: 0.7, carbsPer100g: 3.6,  fatPer100g: 0.1, fiberPer100g: 0.5),
        FoodItem(name: "Bell Pepper",      caloriesPer100g: 31,  proteinPer100g: 1.0, carbsPer100g: 6.0,  fatPer100g: 0.3, fiberPer100g: 2.1),
        FoodItem(name: "Zucchini",         caloriesPer100g: 17,  proteinPer100g: 1.2, carbsPer100g: 3.1,  fatPer100g: 0.3, fiberPer100g: 1.0),
        FoodItem(name: "Lettuce",          caloriesPer100g: 15,  proteinPer100g: 1.4, carbsPer100g: 2.9,  fatPer100g: 0.2, fiberPer100g: 1.3),
        FoodItem(name: "Onion",            caloriesPer100g: 40,  proteinPer100g: 1.1, carbsPer100g: 9.3,  fatPer100g: 0.1, fiberPer100g: 1.7),

        // ── Proteins ──────────────────────────────────────────────────
        FoodItem(name: "Chicken Breast",   caloriesPer100g: 165, proteinPer100g: 31.0, carbsPer100g: 0.0,  fatPer100g: 3.6),
        FoodItem(name: "Salmon",           caloriesPer100g: 208, proteinPer100g: 20.0, carbsPer100g: 0.0,  fatPer100g: 13.0),
        FoodItem(name: "Tuna",             caloriesPer100g: 144, proteinPer100g: 30.0, carbsPer100g: 0.0,  fatPer100g: 1.0),
        FoodItem(name: "Beef (lean)",      caloriesPer100g: 215, proteinPer100g: 26.0, carbsPer100g: 0.0,  fatPer100g: 12.0),
        FoodItem(name: "Pork Tenderloin",  caloriesPer100g: 143, proteinPer100g: 26.0, carbsPer100g: 0.0,  fatPer100g: 3.5),
        FoodItem(name: "Shrimp",           caloriesPer100g: 99,  proteinPer100g: 24.0, carbsPer100g: 0.2,  fatPer100g: 0.3),
        FoodItem(name: "Egg",              caloriesPer100g: 155, proteinPer100g: 13.0, carbsPer100g: 1.1,  fatPer100g: 11.0, servingSizeG: 50, servingDescription: "1 large egg (50 g)"),
        FoodItem(name: "Tofu (firm)",      caloriesPer100g: 76,  proteinPer100g: 8.0,  carbsPer100g: 1.9,  fatPer100g: 4.8, fiberPer100g: 0.3),
        FoodItem(name: "Lentils (cooked)", caloriesPer100g: 116, proteinPer100g: 9.0,  carbsPer100g: 20.0, fatPer100g: 0.4, fiberPer100g: 7.9),
        FoodItem(name: "Chickpeas",        caloriesPer100g: 164, proteinPer100g: 9.0,  carbsPer100g: 27.0, fatPer100g: 2.6, fiberPer100g: 7.6),
        FoodItem(name: "Black Beans",      caloriesPer100g: 132, proteinPer100g: 8.9,  carbsPer100g: 24.0, fatPer100g: 0.5, fiberPer100g: 8.7),

        // ── Dairy ─────────────────────────────────────────────────────
        FoodItem(name: "Whole Milk",       caloriesPer100g: 61,  proteinPer100g: 3.2,  carbsPer100g: 4.8,  fatPer100g: 3.3, servingSizeG: 244, servingDescription: "1 cup (244 ml)"),
        FoodItem(name: "Skim Milk",        caloriesPer100g: 35,  proteinPer100g: 3.4,  carbsPer100g: 5.0,  fatPer100g: 0.1, servingSizeG: 244, servingDescription: "1 cup (244 ml)"),
        FoodItem(name: "Greek Yogurt",     caloriesPer100g: 59,  proteinPer100g: 10.0, carbsPer100g: 3.6,  fatPer100g: 0.4, servingSizeG: 150, servingDescription: "½ cup (150 g)"),
        FoodItem(name: "Cheddar Cheese",   caloriesPer100g: 403, proteinPer100g: 25.0, carbsPer100g: 1.3,  fatPer100g: 33.0, servingSizeG: 28, servingDescription: "1 oz (28 g)"),
        FoodItem(name: "Cottage Cheese",   caloriesPer100g: 98,  proteinPer100g: 11.0, carbsPer100g: 3.4,  fatPer100g: 4.3),
        FoodItem(name: "Butter",           caloriesPer100g: 717, proteinPer100g: 0.9,  carbsPer100g: 0.1,  fatPer100g: 81.0, servingSizeG: 14, servingDescription: "1 tbsp (14 g)"),

        // ── Grains & Carbs ────────────────────────────────────────────
        FoodItem(name: "White Rice (cooked)",  caloriesPer100g: 130, proteinPer100g: 2.7, carbsPer100g: 28.0, fatPer100g: 0.3, servingSizeG: 186, servingDescription: "1 cup cooked (186 g)"),
        FoodItem(name: "Brown Rice (cooked)",  caloriesPer100g: 112, proteinPer100g: 2.6, carbsPer100g: 24.0, fatPer100g: 0.9, fiberPer100g: 1.8, servingSizeG: 195, servingDescription: "1 cup cooked (195 g)"),
        FoodItem(name: "Oats (dry)",           caloriesPer100g: 389, proteinPer100g: 17.0, carbsPer100g: 66.0, fatPer100g: 7.0, fiberPer100g: 11.0, servingSizeG: 40, servingDescription: "½ cup dry (40 g)"),
        FoodItem(name: "Pasta (cooked)",       caloriesPer100g: 158, proteinPer100g: 5.8, carbsPer100g: 31.0, fatPer100g: 0.9, fiberPer100g: 1.8, servingSizeG: 140, servingDescription: "1 cup cooked (140 g)"),
        FoodItem(name: "White Bread",          caloriesPer100g: 265, proteinPer100g: 9.0, carbsPer100g: 49.0, fatPer100g: 3.2, fiberPer100g: 2.7, servingSizeG: 30, servingDescription: "1 slice (30 g)"),
        FoodItem(name: "Whole Wheat Bread",    caloriesPer100g: 247, proteinPer100g: 13.0, carbsPer100g: 41.0, fatPer100g: 3.4, fiberPer100g: 7.0, servingSizeG: 30, servingDescription: "1 slice (30 g)"),
        FoodItem(name: "Quinoa (cooked)",      caloriesPer100g: 120, proteinPer100g: 4.4, carbsPer100g: 21.3, fatPer100g: 1.9, fiberPer100g: 2.8, servingSizeG: 185, servingDescription: "1 cup cooked (185 g)"),
        FoodItem(name: "Tortilla (flour)",     caloriesPer100g: 305, proteinPer100g: 8.0, carbsPer100g: 49.0, fatPer100g: 8.0, fiberPer100g: 3.0, servingSizeG: 45, servingDescription: "1 medium (45 g)"),

        // ── Nuts & Seeds ──────────────────────────────────────────────
        FoodItem(name: "Almonds",          caloriesPer100g: 579, proteinPer100g: 21.0, carbsPer100g: 22.0, fatPer100g: 50.0, fiberPer100g: 12.5, servingSizeG: 28, servingDescription: "1 oz (28 g)"),
        FoodItem(name: "Walnuts",          caloriesPer100g: 654, proteinPer100g: 15.0, carbsPer100g: 14.0, fatPer100g: 65.0, fiberPer100g: 6.7, servingSizeG: 28, servingDescription: "1 oz (28 g)"),
        FoodItem(name: "Peanut Butter",    caloriesPer100g: 588, proteinPer100g: 25.0, carbsPer100g: 20.0, fatPer100g: 50.0, fiberPer100g: 5.0, servingSizeG: 32, servingDescription: "2 tbsp (32 g)"),
        FoodItem(name: "Chia Seeds",       caloriesPer100g: 486, proteinPer100g: 17.0, carbsPer100g: 42.0, fatPer100g: 31.0, fiberPer100g: 34.4, servingSizeG: 28, servingDescription: "1 oz (28 g)"),
        FoodItem(name: "Flaxseeds",        caloriesPer100g: 534, proteinPer100g: 18.0, carbsPer100g: 29.0, fatPer100g: 42.0, fiberPer100g: 27.3),

        // ── Oils & Fats ───────────────────────────────────────────────
        FoodItem(name: "Olive Oil",        caloriesPer100g: 884, proteinPer100g: 0.0, carbsPer100g: 0.0,  fatPer100g: 100.0, servingSizeG: 14, servingDescription: "1 tbsp (14 g)"),
        FoodItem(name: "Coconut Oil",      caloriesPer100g: 862, proteinPer100g: 0.0, carbsPer100g: 0.0,  fatPer100g: 100.0, servingSizeG: 14, servingDescription: "1 tbsp (14 g)"),

        // ── Beverages ─────────────────────────────────────────────────
        FoodItem(name: "Orange Juice",     caloriesPer100g: 45,  proteinPer100g: 0.7, carbsPer100g: 10.4, fatPer100g: 0.2, servingSizeG: 240, servingDescription: "1 cup (240 ml)"),
        FoodItem(name: "Coffee (black)",   caloriesPer100g: 1,   proteinPer100g: 0.1, carbsPer100g: 0.0,  fatPer100g: 0.0, servingSizeG: 240, servingDescription: "1 cup (240 ml)"),
        FoodItem(name: "Green Tea",        caloriesPer100g: 1,   proteinPer100g: 0.0, carbsPer100g: 0.2,  fatPer100g: 0.0, servingSizeG: 240, servingDescription: "1 cup (240 ml)"),
        FoodItem(name: "Protein Shake",    caloriesPer100g: 120, proteinPer100g: 20.0, carbsPer100g: 5.0, fatPer100g: 2.0, servingSizeG: 300, servingDescription: "1 shake (300 ml)"),

        // ── Snacks & Treats ───────────────────────────────────────────
        FoodItem(name: "Dark Chocolate",   caloriesPer100g: 546, proteinPer100g: 5.0,  carbsPer100g: 60.0, fatPer100g: 31.0, fiberPer100g: 7.0, servingSizeG: 30, servingDescription: "1 oz (30 g)"),
        FoodItem(name: "Potato Chips",     caloriesPer100g: 536, proteinPer100g: 7.0,  carbsPer100g: 53.0, fatPer100g: 35.0, fiberPer100g: 4.4, servingSizeG: 28, servingDescription: "1 oz (28 g)"),
        FoodItem(name: "Granola Bar",      caloriesPer100g: 471, proteinPer100g: 8.0,  carbsPer100g: 64.0, fatPer100g: 20.0, fiberPer100g: 4.0, servingSizeG: 40, servingDescription: "1 bar (40 g)"),
        FoodItem(name: "Hummus",           caloriesPer100g: 166, proteinPer100g: 8.0,  carbsPer100g: 14.0, fatPer100g: 10.0, fiberPer100g: 6.0, servingSizeG: 60, servingDescription: "¼ cup (60 g)"),

        // ── Fast Food / Common Meals ───────────────────────────────────
        FoodItem(name: "Pizza (cheese)",   caloriesPer100g: 266, proteinPer100g: 11.0, carbsPer100g: 33.0, fatPer100g: 10.0, fiberPer100g: 2.3, servingSizeG: 107, servingDescription: "1 slice (107 g)"),
        FoodItem(name: "Hamburger",        caloriesPer100g: 295, proteinPer100g: 17.0, carbsPer100g: 24.0, fatPer100g: 14.0, fiberPer100g: 1.0, servingSizeG: 170, servingDescription: "1 burger (170 g)"),
        FoodItem(name: "French Fries",     caloriesPer100g: 312, proteinPer100g: 3.4,  carbsPer100g: 41.0, fatPer100g: 15.0, fiberPer100g: 3.8, servingSizeG: 117, servingDescription: "medium portion (117 g)"),
    ]

    static func search(_ query: String) -> [FoodItem] {
        guard !query.isEmpty else { return foods }
        let q = query.lowercased()
        return foods.filter { $0.name.lowercased().contains(q) }
    }
}
