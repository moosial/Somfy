import SwiftUI
import SwiftData
import Charts

struct ProgressView: View {
    @Environment(AppState.self) private var appState

    @Query private var allMeals:   [MealEntry]
    @Query private var allWeight:  [WeightEntry]
    @Query private var allWater:   [WaterEntry]

    @State private var range: ChartRange = .week

    enum ChartRange: String, CaseIterable {
        case week = "7 Days"
        case month = "30 Days"

        var days: Int { self == .week ? 7 : 30 }
    }

    private var profileId: UUID? { appState.activeProfileId }
    private var calorieGoal: Double { Double(appState.activeProfile?.dailyCalorieGoal ?? 2000) }

    // MARK: - Calorie data

    private var calorieData: [(date: Date, calories: Double)] {
        guard let pid = profileId else { return [] }
        return (0..<range.days).reversed().map { offset -> (Date, Double) in
            let day   = Calendar.current.date(byAdding: .day, value: -offset, to: Date())!
            let start = day.startOfDay
            let end   = day.endOfDay
            let total = allMeals
                .filter { $0.profileId == pid && $0.loggedAt >= start && $0.loggedAt < end }
                .reduce(0) { $0 + $1.calories }
            return (start, total)
        }
    }

    private var weightData: [(date: Date, kg: Double)] {
        guard let pid = profileId else { return [] }
        let cutoff = Calendar.current.date(byAdding: .day, value: -range.days, to: Date())!
        return allWeight
            .filter { $0.profileId == pid && $0.loggedAt >= cutoff }
            .sorted { $0.loggedAt < $1.loggedAt }
            .map { ($0.loggedAt, $0.weightKg) }
    }

    private var avgCalories: Double {
        let nonZero = calorieData.filter { $0.calories > 0 }
        guard !nonZero.isEmpty else { return 0 }
        return nonZero.reduce(0) { $0 + $1.calories } / Double(nonZero.count)
    }

    // MARK: - Macro breakdown (last 7 days)

    private struct MacroTotal { var protein = 0.0; var carbs = 0.0; var fat = 0.0 }

    private var macroBreakdown: MacroTotal {
        guard let pid = profileId else { return MacroTotal() }
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        let recent = allMeals.filter { $0.profileId == pid && $0.loggedAt >= cutoff }
        return recent.reduce(into: MacroTotal()) {
            $0.protein += $1.protein; $0.carbs += $1.carbs; $0.fat += $1.fat
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Range picker
                    Picker("Range", selection: $range) {
                        ForEach(ChartRange.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    // Stats cards
                    statsRow

                    // Calorie chart
                    calorieChart

                    // Weight chart
                    if weightData.count >= 2 { weightChart }

                    // Macro pie
                    macroBreakdownSection

                    Spacer(minLength: 80)
                }
                .padding()
            }
            .navigationTitle("Progress")
        }
    }

    // MARK: - Stats row

    private var statsRow: some View {
        HStack(spacing: 12) {
            statCard(title: "Avg Calories", value: "\(Int(avgCalories))", unit: "kcal/day", color: .calorie)
            statCard(title: "Goal",         value: "\(Int(calorieGoal))", unit: "kcal/day", color: .accentColor)
        }
    }

    private func statCard(title: String, value: String, unit: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.title2.bold()).foregroundStyle(color)
            Text(unit).font(.caption2).foregroundStyle(.secondary)
        }
        .card()
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Calorie chart

    private var calorieChart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Calories").font(.headline)
            Chart {
                ForEach(calorieData, id: \.date) { point in
                    BarMark(
                        x: .value("Date", point.date, unit: .day),
                        y: .value("Calories", point.calories)
                    )
                    .foregroundStyle(point.calories > calorieGoal ? Color.red.gradient : Color.accentColor.gradient)
                    .cornerRadius(4)
                }
                // Goal line
                RuleMark(y: .value("Goal", calorieGoal))
                    .foregroundStyle(Color.secondary.opacity(0.6))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4]))
                    .annotation(position: .top, alignment: .trailing) {
                        Text("Goal").font(.caption2).foregroundStyle(.secondary)
                    }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: range == .week ? .day : .weekOfYear)) { value in
                    AxisValueLabel(format: range == .week ? .dateTime.weekday(.abbreviated) : .dateTime.day())
                }
            }
            .frame(height: 180)
        }
        .card()
    }

    // MARK: - Weight chart

    private var weightChart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Weight").font(.headline)
            Chart {
                ForEach(weightData, id: \.date) { point in
                    LineMark(
                        x: .value("Date", point.date),
                        y: .value("Weight", point.kg)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(Color.accentColor)

                    PointMark(
                        x: .value("Date", point.date),
                        y: .value("Weight", point.kg)
                    )
                    .foregroundStyle(Color.accentColor)
                }

                if let goal = appState.activeProfile?.goalWeightKg {
                    RuleMark(y: .value("Goal", goal))
                        .foregroundStyle(Color.green.opacity(0.6))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4]))
                        .annotation(position: .top, alignment: .trailing) {
                            Text("Goal").font(.caption2).foregroundStyle(.secondary)
                        }
                }
            }
            .frame(height: 160)
        }
        .card()
    }

    // MARK: - Macro breakdown

    private var macroBreakdownSection: some View {
        let m = macroBreakdown
        let total = m.protein + m.carbs + m.fat
        guard total > 0 else { return AnyView(EmptyView()) }

        return AnyView(
            VStack(alignment: .leading, spacing: 12) {
                Text("Macro Split (last 7 days)").font(.headline)
                Chart {
                    SectorMark(angle: .value("Protein", m.protein), innerRadius: .ratio(0.5))
                        .foregroundStyle(Color.macroProtein)
                        .annotation(position: .overlay) {
                            Text("P").font(.caption2).foregroundStyle(.white).bold()
                        }
                    SectorMark(angle: .value("Carbs", m.carbs), innerRadius: .ratio(0.5))
                        .foregroundStyle(Color.macroCarbs)
                        .annotation(position: .overlay) {
                            Text("C").font(.caption2).foregroundStyle(.white).bold()
                        }
                    SectorMark(angle: .value("Fat", m.fat), innerRadius: .ratio(0.5))
                        .foregroundStyle(Color.macroFat)
                        .annotation(position: .overlay) {
                            Text("F").font(.caption2).foregroundStyle(.white).bold()
                        }
                }
                .frame(height: 160)

                HStack {
                    legendDot(.macroProtein, label: "Protein",  pct: m.protein / total)
                    legendDot(.macroCarbs,   label: "Carbs",    pct: m.carbs   / total)
                    legendDot(.macroFat,     label: "Fat",      pct: m.fat     / total)
                }
            }
            .card()
        )
    }

    private func legendDot(_ color: Color, label: String, pct: Double) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text("\(label) \(Int(pct * 100))%").font(.caption)
        }
        .frame(maxWidth: .infinity)
    }
}
