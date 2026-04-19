import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppState.self) private var appState

    @State private var step = 0
    @State private var name = ""
    @State private var gender: UserProfile.Gender = .other
    @State private var birthDate = Calendar.current.date(byAdding: .year, value: -28, to: Date())!
    @State private var heightCm: Double = 170
    @State private var weightKg: Double = 70
    @State private var goalWeightKg: Double = 65
    @State private var activityLevel: UserProfile.ActivityLevel = .moderatelyActive

    var body: some View {
        VStack {
            // Progress dots
            HStack(spacing: 8) {
                ForEach(0..<3) { i in
                    Circle()
                        .fill(i <= step ? Color.accentColor : Color(.systemGray4))
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.top, 24)

            TabView(selection: $step) {
                welcomePage.tag(0)
                bodyPage.tag(1)
                goalPage.tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: step)
        }
    }

    // MARK: - Pages

    private var welcomePage: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "fork.knife.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.tint)
            Text("Welcome to CalorieTracker")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
            Text("Track nutrition for you and your whole family. Log food by voice, scan barcodes, or search 250,000+ foods.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Spacer()
            VStack(spacing: 12) {
                TextField("Your name", text: $name)
                    .textFieldStyle(.roundedBorder)
                    .font(.title3)
                Picker("Gender", selection: $gender) {
                    ForEach(UserProfile.Gender.allCases, id: \.self) { Text($0.displayName).tag($0) }
                }
                .pickerStyle(.segmented)
                DatePicker("Birthday", selection: $birthDate, displayedComponents: .date)
            }
            nextButton(label: "Continue") { step = 1 }
                .disabled(name.isEmpty)
            Spacer(minLength: 32)
        }
        .padding(.horizontal, 32)
    }

    private var bodyPage: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "scalemass.fill")
                .font(.system(size: 64))
                .foregroundStyle(.tint)
            Text("Your Body")
                .font(.largeTitle.bold())
            Spacer()
            VStack(spacing: 16) {
                sliderRow("Height", value: $heightCm, range: 140...220, unit: "cm", format: "%.0f")
                sliderRow("Weight", value: $weightKg, range: 30...200, unit: "kg", format: "%.1f")
                Picker("Activity Level", selection: $activityLevel) {
                    ForEach(UserProfile.ActivityLevel.allCases, id: \.self) {
                        Text($0.shortName).tag($0)
                    }
                }
                .pickerStyle(.wheel)
                .frame(height: 100)
            }
            nextButton(label: "Continue") { step = 2 }
            Spacer(minLength: 32)
        }
        .padding(.horizontal, 32)
    }

    private var goalPage: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "target")
                .font(.system(size: 64))
                .foregroundStyle(.tint)
            Text("Your Goal")
                .font(.largeTitle.bold())
            Spacer()
            VStack(spacing: 16) {
                sliderRow("Goal Weight", value: $goalWeightKg, range: 40...200, unit: "kg", format: "%.1f")

                let tdee = previewTDEE
                VStack(spacing: 4) {
                    Text("Estimated daily calories")
                        .font(.subheadline).foregroundStyle(.secondary)
                    Text("\(Int(tdee)) kcal/day")
                        .font(.title.bold()).foregroundStyle(.tint)
                    Text("Based on your TDEE")
                        .font(.caption).foregroundStyle(.secondary)
                }
                .padding()
                .background(Color.accentColor.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            nextButton(label: "Get Started 🎉") { createProfile() }
            Spacer(minLength: 32)
        }
        .padding(.horizontal, 32)
    }

    private var previewTDEE: Double {
        let w = 10 * weightKg; let h = 6.25 * heightCm
        let age = Calendar.current.dateComponents([.year], from: birthDate, to: Date()).year ?? 25
        let a = 5.0 * Double(age)
        let base = gender == .male ? (w + h - a + 5) : (w + h - a - 161)
        return max(1200, base * activityLevel.multiplier)
    }

    // MARK: - Helpers

    private func sliderRow(_ label: String, value: Binding<Double>, range: ClosedRange<Double>, unit: String, format: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                Spacer()
                Text("\(String(format: format, value.wrappedValue)) \(unit)")
                    .foregroundStyle(.secondary)
            }
            .font(.subheadline)
            Slider(value: value, in: range)
        }
    }

    private func nextButton(label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.accentColor)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    private func createProfile() {
        let p = UserProfile(name: name, gender: gender, heightCm: heightCm, weightKg: weightKg)
        p.birthDate = birthDate
        p.goalWeightKg = goalWeightKg
        p.activityLevelRaw = activityLevel.rawValue
        p.isActive = true
        let tdee = Int(previewTDEE)
        p.dailyCalorieGoal = tdee
        let macros = NutritionCalculator.recommendedMacros(calorieGoal: tdee)
        p.proteinGoalG = macros.protein
        p.carbGoalG    = macros.carbs
        p.fatGoalG     = macros.fat
        context.insert(p)
        try? context.save()
        appState.activate(p)
    }
}
