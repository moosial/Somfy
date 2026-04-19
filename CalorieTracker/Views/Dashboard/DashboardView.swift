import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context

    @Query private var allMeals: [MealEntry]
    @Query private var allWater: [WaterEntry]
    @Query private var allWeight: [WeightEntry]

    @State private var showAddWeight = false
    @State private var weightInput = ""

    private var today: Date { Date() }

    // Meals for today + active profile
    private var todayMeals: [MealEntry] {
        guard let pid = appState.activeProfileId else { return [] }
        let start = today.startOfDay
        let end   = today.endOfDay
        return allMeals.filter {
            $0.profileId == pid && $0.loggedAt >= start && $0.loggedAt < end
        }
    }

    private var totals: NutritionCalculator.DailyTotals {
        NutritionCalculator.totals(for: todayMeals)
    }

    private var todayWaterML: Double {
        guard let pid = appState.activeProfileId else { return 0 }
        let start = today.startOfDay
        let end   = today.endOfDay
        return allWater
            .filter { $0.profileId == pid && $0.loggedAt >= start && $0.loggedAt < end }
            .reduce(0) { $0 + $1.amountML }
    }

    private var profile: UserProfile? { appState.activeProfile }
    private var calorieGoal: Double { Double(profile?.dailyCalorieGoal ?? 2000) }
    private var waterGoal: Double   { profile?.waterGoalML ?? 2000 }
    private var remaining: Double   { max(0, calorieGoal - totals.calories) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Greeting header
                    greetingHeader

                    // Main calorie ring
                    CalorieRingView(
                        consumed: totals.calories,
                        goal: calorieGoal,
                        remaining: remaining
                    )
                    .frame(height: 220)
                    .card()

                    // Macro bars
                    macroSection

                    // Water + weight row
                    HStack(spacing: 12) {
                        waterCard
                        weightCard
                    }

                    // Meal summary
                    mealSummarySection

                    Spacer(minLength: 80)
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showAddWeight) {
                addWeightSheet
            }
        }
    }

    // MARK: - Subviews

    private var greetingHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(greetingText)
                    .font(.title2).bold()
                Text(today.formatted(style: .long))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: profile?.avatarSymbol ?? "person.circle.fill")
                .font(.system(size: 40))
                .foregroundStyle(.tint)
        }
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: today)
        let name = profile?.name.components(separatedBy: " ").first ?? "there"
        switch hour {
        case 5..<12:  return "Good morning, \(name)! ☀️"
        case 12..<17: return "Good afternoon, \(name)!"
        case 17..<21: return "Good evening, \(name)!"
        default:      return "Good night, \(name)! 🌙"
        }
    }

    private var macroSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Macros").font(.headline)
            MacroRowView(label: "Protein",  value: totals.protein,  goal: profile?.proteinGoalG ?? 150, color: .macroProtein, unit: "g")
            MacroRowView(label: "Carbs",    value: totals.carbs,    goal: profile?.carbGoalG ?? 200,    color: .macroCarbs,   unit: "g")
            MacroRowView(label: "Fat",      value: totals.fat,      goal: profile?.fatGoalG ?? 65,      color: .macroFat,     unit: "g")
            MacroRowView(label: "Fiber",    value: totals.fiber,    goal: 25,                            color: .macroFiber,   unit: "g")
        }
        .card()
    }

    private var waterCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Water", systemImage: "drop.fill")
                .font(.subheadline.bold())
                .foregroundStyle(.water)
            Text(todayWaterML.mlString)
                .font(.title3.bold())
            Text("/ \(Int(waterGoal)) ml")
                .font(.caption)
                .foregroundStyle(.secondary)
            ProgressView(value: todayWaterML.percent(of: waterGoal))
                .tint(.water)
        }
        .card()
        .frame(maxWidth: .infinity)
    }

    private var weightCard: some View {
        Button { showAddWeight = true } label: {
            VStack(alignment: .leading, spacing: 8) {
                Label("Weight", systemImage: "scalemass.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(.secondary)
                if let latest = latestWeight {
                    Text(latest.kgString)
                        .font(.title3.bold())
                } else {
                    Text("Tap to log")
                        .font(.title3.bold())
                        .foregroundStyle(.tertiary)
                }
                Text(profile != nil ? "Goal: \(profile!.goalWeightKg.kgString)" : "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            }
            .card()
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    private var latestWeight: Double? {
        guard let pid = appState.activeProfileId else { return nil }
        return allWeight.filter { $0.profileId == pid }
            .sorted { $0.loggedAt > $1.loggedAt }
            .first?.weightKg
    }

    private var mealSummarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Meals").font(.headline)
            ForEach(MealEntry.MealType.allCases.sorted { $0.sortOrder < $1.sortOrder }, id: \.self) { meal in
                let entries = todayMeals.filter { $0.mealType == meal }
                let kcal = entries.reduce(0) { $0 + $1.calories }
                HStack {
                    Image(systemName: meal.icon)
                        .foregroundStyle(.secondary)
                        .frame(width: 24)
                    Text(meal.displayName)
                    Spacer()
                    Text(kcal > 0 ? "\(Int(kcal)) kcal" : "—")
                        .foregroundStyle(kcal > 0 ? .primary : .tertiary)
                        .font(.subheadline)
                }
            }
        }
        .card()
    }

    // MARK: - Add weight sheet

    private var addWeightSheet: some View {
        NavigationStack {
            Form {
                Section("Log Weight") {
                    HStack {
                        TextField("e.g. 72.5", text: $weightInput)
                            .keyboardType(.decimalPad)
                        Text("kg")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showAddWeight = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveWeight() }
                        .disabled(Double(weightInput) == nil)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func saveWeight() {
        guard let kg = Double(weightInput), let pid = appState.activeProfileId else { return }
        let entry = WeightEntry(weightKg: kg, profileId: pid)
        context.insert(entry)
        if let profile { profile.currentWeightKg = kg }
        try? context.save()
        weightInput = ""
        showAddWeight = false
    }
}

// MARK: - MacroRowView

struct MacroRowView: View {
    let label: String
    let value: Double
    let goal: Double
    let color: Color
    let unit: String

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text(label).font(.subheadline)
                Spacer()
                Text(String(format: "%.0f / %.0f %@", value, goal, unit))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: value.percent(of: goal))
                .tint(color)
        }
    }
}
