import SwiftUI
import SwiftData

struct EditProfileView: View {
    @Bindable var profile: UserProfile
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(AppState.self) private var appState

    var body: some View {
        NavigationStack {
            Form {
                personalSection
                bodySection
                goalsSection
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        recalculateGoals()
                        try? context.save()
                        appState.activate(profile)
                        dismiss()
                    }
                }
            }
        }
    }

    private var personalSection: some View {
        Section("Personal") {
            TextField("Name", text: $profile.name)
            DatePicker("Birthday", selection: $profile.birthDate, displayedComponents: .date)
            Picker("Gender", selection: $profile.genderRaw) {
                ForEach(UserProfile.Gender.allCases, id: \.rawValue) { g in
                    Text(g.displayName).tag(g.rawValue)
                }
            }
        }
    }

    private var bodySection: some View {
        Section("Body") {
            HStack {
                Text("Height")
                Spacer()
                TextField("cm", value: $profile.heightCm, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                Text("cm").foregroundStyle(.secondary)
            }
            HStack {
                Text("Current Weight")
                Spacer()
                TextField("kg", value: $profile.currentWeightKg, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                Text("kg").foregroundStyle(.secondary)
            }
            HStack {
                Text("Goal Weight")
                Spacer()
                TextField("kg", value: $profile.goalWeightKg, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                Text("kg").foregroundStyle(.secondary)
            }
            Picker("Activity Level", selection: $profile.activityLevelRaw) {
                ForEach(UserProfile.ActivityLevel.allCases, id: \.rawValue) { level in
                    Text(level.shortName).tag(level.rawValue)
                }
            }
        }
    }

    private var goalsSection: some View {
        Section("Daily Goals") {
            HStack {
                Text("Calories")
                Spacer()
                TextField("kcal", value: $profile.dailyCalorieGoal, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                Text("kcal").foregroundStyle(.secondary)
            }
            HStack {
                Text("Protein")
                Spacer()
                TextField("g", value: $profile.proteinGoalG, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                Text("g").foregroundStyle(.secondary)
            }
            HStack {
                Text("Carbs")
                Spacer()
                TextField("g", value: $profile.carbGoalG, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                Text("g").foregroundStyle(.secondary)
            }
            HStack {
                Text("Fat")
                Spacer()
                TextField("g", value: $profile.fatGoalG, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                Text("g").foregroundStyle(.secondary)
            }
            HStack {
                Text("Water")
                Spacer()
                TextField("ml", value: $profile.waterGoalML, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                Text("ml").foregroundStyle(.secondary)
            }

            Button("Auto-calculate from TDEE") {
                recalculateGoals()
            }
            .foregroundStyle(.tint)
        }
    }

    private func recalculateGoals() {
        let tdee = Int(profile.tdee)
        profile.dailyCalorieGoal = tdee
        let macros = NutritionCalculator.recommendedMacros(calorieGoal: tdee)
        profile.proteinGoalG = macros.protein
        profile.carbGoalG    = macros.carbs
        profile.fatGoalG     = macros.fat
    }
}

// MARK: - NewProfileView

struct NewProfileView: View {
    let onCreate: (UserProfile) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var gender: UserProfile.Gender = .other
    @State private var birthDate = Calendar.current.date(byAdding: .year, value: -25, to: Date())!
    @State private var heightCm: Double = 170
    @State private var weightKg: Double = 70
    @State private var goalWeightKg: Double = 65
    @State private var activityLevel: UserProfile.ActivityLevel = .moderatelyActive
    @State private var avatarIndex = 0

    private let avatars = ["person.circle.fill", "person.circle", "figure.walk", "figure.run",
                           "figure.child", "figure.child.circle", "🧑‍🍳", "figure.arms.open"]
    private let sfAvatars = ["person.circle.fill", "person.circle", "figure.walk", "figure.run",
                              "figure.child", "figure.wave", "figure.dance", "sportscourt.fill"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Avatar") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(Array(sfAvatars.enumerated()), id: \.offset) { idx, symbol in
                                Image(systemName: symbol)
                                    .font(.system(size: 36))
                                    .padding(8)
                                    .background(avatarIndex == idx ? Color.accentColor.opacity(0.2) : Color.clear)
                                    .clipShape(Circle())
                                    .onTapGesture { avatarIndex = idx }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                Section("Personal") {
                    TextField("Name", text: $name)
                    DatePicker("Birthday", selection: $birthDate, displayedComponents: .date)
                    Picker("Gender", selection: $gender) {
                        ForEach(UserProfile.Gender.allCases, id: \.self) { Text($0.displayName).tag($0) }
                    }
                }
                Section("Body") {
                    HStack {
                        Text("Height")
                        Spacer()
                        TextField("cm", value: $heightCm, format: .number).keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(width: 80)
                        Text("cm").foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Weight")
                        Spacer()
                        TextField("kg", value: $weightKg, format: .number).keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(width: 80)
                        Text("kg").foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Goal Weight")
                        Spacer()
                        TextField("kg", value: $goalWeightKg, format: .number).keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(width: 80)
                        Text("kg").foregroundStyle(.secondary)
                    }
                    Picker("Activity", selection: $activityLevel) {
                        ForEach(UserProfile.ActivityLevel.allCases, id: \.self) { Text($0.shortName).tag($0) }
                    }
                }
            }
            .navigationTitle("New Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") { createProfile() }
                        .disabled(name.isEmpty)
                }
            }
        }
    }

    private func createProfile() {
        let p = UserProfile(name: name, gender: gender, heightCm: heightCm, weightKg: weightKg)
        p.birthDate = birthDate
        p.goalWeightKg = goalWeightKg
        p.activityLevelRaw = activityLevel.rawValue
        p.avatarSymbol = sfAvatars[avatarIndex]
        let tdee = Int(p.tdee)
        p.dailyCalorieGoal = tdee
        let macros = NutritionCalculator.recommendedMacros(calorieGoal: tdee)
        p.proteinGoalG = macros.protein
        p.carbGoalG    = macros.carbs
        p.fatGoalG     = macros.fat
        onCreate(p)
    }
}
