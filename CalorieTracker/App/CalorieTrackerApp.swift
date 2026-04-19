import SwiftUI
import SwiftData

@main
struct CalorieTrackerApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
        }
        .modelContainer(for: [
            UserProfile.self,
            FoodItem.self,
            MealEntry.self,
            WaterEntry.self,
            WeightEntry.self
        ])
    }
}

// MARK: - RootView: seeds DB + profile on first launch

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppState.self) private var appState
    @Query private var profiles: [UserProfile]

    var body: some View {
        Group {
            if profiles.isEmpty {
                OnboardingView()
            } else {
                MainTabView()
            }
        }
        .onAppear {
            // Activate most-recently created profile
            if let active = profiles.first(where: { $0.isActive }) ?? profiles.first {
                appState.activate(active)
            }
            seedBuiltInFoods()
        }
    }

    // MARK: - Seed built-in food DB once

    private func seedBuiltInFoods() {
        let descriptor = FetchDescriptor<FoodItem>(
            predicate: #Predicate { !$0.isCustom && $0.fdcId == nil && $0.barcode == nil }
        )
        let existing = (try? context.fetch(descriptor)) ?? []
        guard existing.isEmpty else { return }

        for food in BuiltInFoodDatabase.foods {
            context.insert(food)
        }
        try? context.save()
    }
}
