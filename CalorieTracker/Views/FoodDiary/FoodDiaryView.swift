import SwiftUI
import SwiftData

struct FoodDiaryView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context

    @Query private var allMeals: [MealEntry]

    @State private var selectedDate = Date()
    @State private var addingForMeal: MealEntry.MealType?

    private var profileId: UUID? { appState.activeProfileId }

    private var meals: [MealEntry] {
        guard let pid = profileId else { return [] }
        let start = selectedDate.startOfDay
        let end   = selectedDate.endOfDay
        return allMeals.filter { $0.profileId == pid && $0.loggedAt >= start && $0.loggedAt < end }
    }

    private var dayTotals: NutritionCalculator.DailyTotals {
        NutritionCalculator.totals(for: meals)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Date picker strip
                    datePicker

                    // Day summary bar
                    if !meals.isEmpty { daySummaryBar }

                    // One section per meal type
                    ForEach(MealEntry.MealType.allCases.sorted { $0.sortOrder < $1.sortOrder }, id: \.self) { meal in
                        MealSectionView(
                            mealType: meal,
                            entries: meals.filter { $0.mealType == meal },
                            onAdd: { addingForMeal = meal },
                            onDelete: { entry in deleteEntry(entry) }
                        )
                    }

                    Spacer(minLength: 80)
                }
                .padding(.horizontal)
                .padding(.top, 4)
            }
            .navigationTitle("Food Diary")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $addingForMeal) { meal in
                FoodSearchView(defaultMealType: meal, selectedDate: selectedDate)
            }
        }
    }

    // MARK: - Date strip

    private var datePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(-6...0, id: \.self) { offset in
                    let date = Calendar.current.date(byAdding: .day, value: offset, to: Date())!
                    DateChipView(date: date, isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate)) {
                        selectedDate = date
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Day summary

    private var daySummaryBar: some View {
        HStack {
            summaryPill(label: "Calories", value: "\(Int(dayTotals.calories))", color: .calorie)
            Divider().frame(height: 30)
            summaryPill(label: "Protein",  value: "\(Int(dayTotals.protein))g",  color: .macroProtein)
            Divider().frame(height: 30)
            summaryPill(label: "Carbs",    value: "\(Int(dayTotals.carbs))g",    color: .macroCarbs)
            Divider().frame(height: 30)
            summaryPill(label: "Fat",      value: "\(Int(dayTotals.fat))g",      color: .macroFat)
        }
        .padding(.vertical, 8)
        .card()
    }

    private func summaryPill(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.subheadline.bold()).foregroundStyle(color)
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func deleteEntry(_ entry: MealEntry) {
        context.delete(entry)
        try? context.save()
    }
}

// MARK: - DateChipView

struct DateChipView: View {
    let date: Date
    let isSelected: Bool
    let onTap: () -> Void

    private var dayLabel: String {
        let f = DateFormatter(); f.dateFormat = "EEE"; return f.string(from: date)
    }
    private var dayNumber: String {
        let f = DateFormatter(); f.dateFormat = "d"; return f.string(from: date)
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(dayLabel).font(.caption2).foregroundStyle(isSelected ? .white : .secondary)
                Text(dayNumber).font(.subheadline.bold()).foregroundStyle(isSelected ? .white : .primary)
            }
            .frame(width: 44, height: 56)
            .background(isSelected ? Color.accentColor : Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - MealSectionView

struct MealSectionView: View {
    let mealType: MealEntry.MealType
    let entries: [MealEntry]
    let onAdd: () -> Void
    let onDelete: (MealEntry) -> Void

    private var totalKcal: Double { entries.reduce(0) { $0 + $1.calories } }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: mealType.icon)
                    .foregroundStyle(.secondary)
                Text(mealType.displayName).font(.headline)
                Spacer()
                if totalKcal > 0 {
                    Text("\(Int(totalKcal)) kcal")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Button(action: onAdd) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(.tint)
                        .font(.title3)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(Color.cardBg)

            if entries.isEmpty {
                Button(action: onAdd) {
                    HStack {
                        Image(systemName: "plus")
                        Text("Add food")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 12)
                }
                .background(Color.cardBg)
            } else {
                ForEach(entries) { entry in
                    MealEntryRow(entry: entry, onDelete: { onDelete(entry) })
                        .background(Color.cardBg)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - MealEntryRow

struct MealEntryRow: View {
    let entry: MealEntry
    let onDelete: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(entry.foodName).font(.subheadline)
                    if entry.addedViaSpeech {
                        Image(systemName: "mic.fill").font(.caption2).foregroundStyle(.secondary)
                    }
                }
                Text("\(Int(entry.amountG)) g — \(entry.protein.gramString) pro · \(entry.carbs.gramString) carb · \(entry.fat.gramString) fat")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(Int(entry.calories)) kcal")
                .font(.subheadline.bold())
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .swipeActions(edge: .trailing) {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}
