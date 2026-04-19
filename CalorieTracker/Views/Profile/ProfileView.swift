import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    @Query(sort: \UserProfile.createdAt) private var profiles: [UserProfile]

    @State private var showEditProfile = false
    @State private var showAddProfile  = false

    var body: some View {
        NavigationStack {
            List {
                // Active profile section
                if let active = appState.activeProfile {
                    Section("Active Profile") {
                        ProfileCardView(profile: active)
                            .onTapGesture { showEditProfile = true }
                    }

                    Section("Stats") {
                        statRow("Age",            value: "\(active.age) years")
                        statRow("Height",         value: String(format: "%.0f cm", active.heightCm))
                        statRow("Current Weight", value: active.currentWeightKg.kgString)
                        statRow("Goal Weight",    value: active.goalWeightKg.kgString)
                        statRow("Activity",       value: active.activityLevel.shortName)
                        statRow("TDEE",           value: "\(Int(active.tdee)) kcal/day")
                    }

                    Section("Goals") {
                        goalRow("Calories", value: "\(active.dailyCalorieGoal) kcal",  icon: "flame.fill",       color: .calorie)
                        goalRow("Protein",  value: "\(Int(active.proteinGoalG)) g",     icon: "bolt.fill",        color: .macroProtein)
                        goalRow("Carbs",    value: "\(Int(active.carbGoalG)) g",         icon: "leaf.fill",        color: .macroCarbs)
                        goalRow("Fat",      value: "\(Int(active.fatGoalG)) g",          icon: "drop.fill",        color: .macroFat)
                        goalRow("Water",    value: "\(Int(active.waterGoalML)) ml",      icon: "waterbottle.fill", color: .water)
                    }
                }

                // Family members
                let others = profiles.filter { !$0.isActive }
                if !others.isEmpty {
                    Section("Family") {
                        ForEach(others) { profile in
                            Button {
                                switchProfile(to: profile)
                            } label: {
                                HStack {
                                    Image(systemName: profile.avatarSymbol)
                                        .font(.title2)
                                        .foregroundStyle(.tint)
                                        .frame(width: 40)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(profile.name).foregroundStyle(.primary)
                                        Text("\(profile.age) y · \(profile.activityLevel.shortName)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("Switch")
                                        .font(.caption)
                                        .foregroundStyle(.tint)
                                }
                            }
                        }
                        .onDelete { offsets in deleteProfiles(others, at: offsets) }
                    }
                }

                Section {
                    Button {
                        showAddProfile = true
                    } label: {
                        Label("Add Family Member", systemImage: "person.badge.plus")
                    }
                }
            }
            .navigationTitle("Profile")
            .sheet(isPresented: $showEditProfile) {
                if let profile = appState.activeProfile {
                    EditProfileView(profile: profile)
                }
            }
            .sheet(isPresented: $showAddProfile) {
                NewProfileView { newProfile in
                    context.insert(newProfile)
                    try? context.save()
                    showAddProfile = false
                }
            }
        }
    }

    private func statRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value)
        }
    }

    private func goalRow(_ label: String, value: String, icon: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon).foregroundStyle(color).frame(width: 24)
            Text(label)
            Spacer()
            Text(value).bold()
        }
    }

    private func switchProfile(to profile: UserProfile) {
        for p in profiles { p.isActive = false }
        profile.isActive = true
        try? context.save()
        appState.activate(profile)
    }

    private func deleteProfiles(_ list: [UserProfile], at offsets: IndexSet) {
        for idx in offsets {
            context.delete(list[idx])
        }
        try? context.save()
    }
}

// MARK: - ProfileCardView

struct ProfileCardView: View {
    let profile: UserProfile

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: profile.avatarSymbol)
                .font(.system(size: 50))
                .foregroundStyle(.tint)
            VStack(alignment: .leading, spacing: 4) {
                Text(profile.name).font(.title3.bold())
                Text("\(profile.age) y · \(profile.gender.displayName) · \(profile.currentWeightKg.kgString)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("Goal: \(profile.dailyCalorieGoal) kcal/day")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
