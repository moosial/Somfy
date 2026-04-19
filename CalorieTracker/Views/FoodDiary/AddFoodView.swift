import SwiftUI
import SwiftData

/// Shown when the user taps a food item — lets them pick amount and meal.
struct AddFoodView: View {
    let food: FoodItem
    let defaultMealType: MealEntry.MealType
    let selectedDate: Date
    let onSave: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(AppState.self) private var appState

    @State private var amountText: String
    @State private var selectedMeal: MealEntry.MealType
    @State private var useServingSize: Bool

    init(food: FoodItem, defaultMealType: MealEntry.MealType, selectedDate: Date, onSave: @escaping () -> Void) {
        self.food = food
        self.defaultMealType = defaultMealType
        self.selectedDate = selectedDate
        self.onSave = onSave
        _amountText    = State(initialValue: "\(Int(food.servingSizeG))")
        _selectedMeal  = State(initialValue: defaultMealType)
        _useServingSize = State(initialValue: true)
    }

    private var amount: Double { Double(amountText) ?? food.servingSizeG }

    private var preview: (kcal: Double, protein: Double, carbs: Double, fat: Double) {
        (food.calories(for: amount), food.protein(for: amount), food.carbs(for: amount), food.fat(for: amount))
    }

    var body: some View {
        NavigationStack {
            Form {
                // Food info header
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(food.name).font(.title3.bold())
                        if let brand = food.brand {
                            Text(brand).foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                // Serving size
                Section("Amount") {
                    HStack {
                        TextField("Amount", text: $amountText)
                            .keyboardType(.decimalPad)
                        Text("g").foregroundStyle(.secondary)
                    }

                    // Quick-select serving size
                    Button("Use serving size: \(food.servingDescription) (\(Int(food.servingSizeG)) g)") {
                        amountText = "\(Int(food.servingSizeG))"
                    }
                    .font(.footnote)

                    // Quick amounts
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach([50, 100, 150, 200, 250, 300], id: \.self) { g in
                                Button("\(g) g") { amountText = "\(g)" }
                                    .buttonStyle(.bordered)
                                    .tint(Int(amount) == g ? .accentColor : .secondary)
                                    .font(.caption)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                // Meal selector
                Section("Meal") {
                    Picker("Meal", selection: $selectedMeal) {
                        ForEach(MealEntry.MealType.allCases, id: \.self) { meal in
                            Label(meal.displayName, systemImage: meal.icon).tag(meal)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // Live nutrition preview
                Section("Nutrition for \(Int(amount)) g") {
                    NutritionPreviewRow(label: "Calories", value: "\(Int(preview.kcal))", unit: "kcal", color: .calorie)
                    NutritionPreviewRow(label: "Protein",  value: String(format: "%.1f", preview.protein), unit: "g", color: .macroProtein)
                    NutritionPreviewRow(label: "Carbs",    value: String(format: "%.1f", preview.carbs),   unit: "g", color: .macroCarbs)
                    NutritionPreviewRow(label: "Fat",      value: String(format: "%.1f", preview.fat),     unit: "g", color: .macroFat)
                }
            }
            .navigationTitle("Add to Diary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { saveEntry() }
                        .disabled(amount <= 0)
                }
            }
        }
    }

    private func saveEntry() {
        guard let pid = appState.activeProfileId else { return }

        // Persist food item if it came from API (not already in DB)
        if food.modelContext == nil { context.insert(food) }
        food.useCount += 1

        var logDate = selectedDate.startOfDay
        let now = Date()
        // If logging for today, use actual current time; otherwise use noon
        if Calendar.current.isDateInToday(selectedDate) {
            logDate = now
        } else {
            logDate = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: selectedDate) ?? selectedDate
        }

        let entry = MealEntry(foodItem: food, amountG: amount, mealType: selectedMeal, profileId: pid)
        entry.loggedAt = logDate
        context.insert(entry)
        try? context.save()
        onSave()
    }
}

// MARK: - CreateCustomFoodView

struct CreateCustomFoodView: View {
    let defaultMealType: MealEntry.MealType
    let selectedDate: Date
    let onSave: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(AppState.self) private var appState

    @State private var name = ""
    @State private var calories = ""
    @State private var protein = ""
    @State private var carbs = ""
    @State private var fat = ""
    @State private var fiber = ""
    @State private var serving = "100"
    @State private var selectedMeal: MealEntry.MealType

    init(defaultMealType: MealEntry.MealType, selectedDate: Date, onSave: @escaping () -> Void) {
        self.defaultMealType = defaultMealType
        self.selectedDate = selectedDate
        self.onSave = onSave
        _selectedMeal = State(initialValue: defaultMealType)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Food Name") {
                    TextField("e.g. Mom's pasta", text: $name)
                }
                Section("Nutrition per 100 g") {
                    numField("Calories (kcal)", text: $calories)
                    numField("Protein (g)",     text: $protein)
                    numField("Carbs (g)",       text: $carbs)
                    numField("Fat (g)",         text: $fat)
                    numField("Fiber (g)",       text: $fiber)
                }
                Section("Serving") {
                    HStack {
                        TextField("Amount", text: $serving)
                            .keyboardType(.decimalPad)
                        Text("g").foregroundStyle(.secondary)
                    }
                }
                Section("Log to") {
                    Picker("Meal", selection: $selectedMeal) {
                        ForEach(MealEntry.MealType.allCases, id: \.self) { m in
                            Text(m.displayName).tag(m)
                        }
                    }
                }
            }
            .navigationTitle("Custom Food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { saveCustom() }
                        .disabled(name.isEmpty || Double(calories) == nil)
                }
            }
        }
    }

    @ViewBuilder
    private func numField(_ placeholder: String, text: Binding<String>) -> some View {
        HStack {
            Text(placeholder).foregroundStyle(.secondary)
            Spacer()
            TextField("0", text: text).keyboardType(.decimalPad).multilineTextAlignment(.trailing)
        }
    }

    private func saveCustom() {
        guard !name.isEmpty, let pid = appState.activeProfileId else { return }
        let food = FoodItem(
            name: name,
            caloriesPer100g: Double(calories) ?? 0,
            proteinPer100g:  Double(protein) ?? 0,
            carbsPer100g:    Double(carbs) ?? 0,
            fatPer100g:      Double(fat) ?? 0,
            fiberPer100g:    Double(fiber) ?? 0,
            servingSizeG:    Double(serving) ?? 100
        )
        food.isCustom = true
        context.insert(food)

        let entry = MealEntry(foodItem: food, amountG: food.servingSizeG, mealType: selectedMeal, profileId: pid)
        context.insert(entry)
        try? context.save()
        onSave()
    }
}

// MARK: - NutritionPreviewRow

struct NutritionPreviewRow: View {
    let label: String
    let value: String
    let unit: String
    let color: Color

    var body: some View {
        HStack {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label)
            Spacer()
            Text("\(value) \(unit)").bold()
        }
    }
}
