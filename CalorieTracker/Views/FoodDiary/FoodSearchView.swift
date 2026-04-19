import SwiftUI
import SwiftData
import AVFoundation

struct FoodSearchView: View {
    let defaultMealType: MealEntry.MealType
    let selectedDate: Date

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(AppState.self) private var appState

    @Query private var localFoods: [FoodItem]

    @StateObject private var dbService = FoodDatabaseService.shared

    @State private var query = ""
    @State private var remoteResults: [FoodItem] = []
    @State private var searchTask: Task<Void, Never>?
    @State private var showBarcode = false
    @State private var showAddCustom = false
    @State private var selectedFood: FoodItem?
    @State private var isLoadingRemote = false

    // Combined results: local matches + remote
    private var localMatches: [FoodItem] {
        if query.isEmpty {
            return localFoods.filter { $0.isFavorite || $0.useCount > 0 }
                .sorted { $0.useCount > $1.useCount }
                .prefix(10).map { $0 }
        }
        return BuiltInFoodDatabase.search(query)
    }

    private var displayResults: [FoodItem] {
        var seen = Set<String>()
        var result: [FoodItem] = []
        for food in (localMatches + remoteResults) {
            let key = food.fdcId ?? food.name.lowercased()
            if seen.insert(key).inserted { result.append(food) }
        }
        return result
    }

    var body: some View {
        NavigationStack {
            List {
                // Search controls
                Section {
                    HStack {
                        Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                        TextField("Search foods…", text: $query)
                            .autocorrectionDisabled()
                        if isLoadingRemote {
                            ProgressView().scaleEffect(0.8)
                        }
                    }
                }

                // Quick action buttons
                Section {
                    Button {
                        showBarcode = true
                    } label: {
                        Label("Scan Barcode", systemImage: "barcode.viewfinder")
                    }
                    Button {
                        showAddCustom = true
                    } label: {
                        Label("Create Custom Food", systemImage: "plus.circle")
                    }
                }

                // Results
                if !displayResults.isEmpty {
                    Section(query.isEmpty ? "Recent & Favorites" : "Results") {
                        ForEach(displayResults, id: \.persistentModelID) { food in
                            FoodResultRow(food: food) {
                                selectedFood = food
                            }
                        }
                    }
                } else if !query.isEmpty && !isLoadingRemote {
                    Section {
                        Text("No results for "\(query)"")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Add Food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onChange(of: query) { _, newValue in
                searchRemote(query: newValue)
            }
            .sheet(isPresented: $showBarcode) {
                BarcodeScannerView { barcode in
                    showBarcode = false
                    lookupBarcode(barcode)
                }
            }
            .sheet(item: $selectedFood) { food in
                AddFoodView(food: food, defaultMealType: defaultMealType, selectedDate: selectedDate) {
                    dismiss()
                }
            }
            .sheet(isPresented: $showAddCustom) {
                CreateCustomFoodView(defaultMealType: defaultMealType, selectedDate: selectedDate) {
                    dismiss()
                }
            }
        }
    }

    // MARK: - Remote search with debounce

    private func searchRemote(query: String) {
        searchTask?.cancel()
        remoteResults = []
        guard query.count >= 2 else { return }

        isLoadingRemote = true
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 400_000_000) // 400ms debounce
            guard !Task.isCancelled else { return }
            do {
                let results = try await dbService.searchUSDA(query: query)
                await MainActor.run {
                    remoteResults = results
                    isLoadingRemote = false
                }
            } catch {
                await MainActor.run { isLoadingRemote = false }
            }
        }
    }

    private func lookupBarcode(_ barcode: String) {
        Task {
            do {
                if let food = try await dbService.lookupBarcode(barcode) {
                    await MainActor.run { selectedFood = food }
                }
            } catch {
                // Silently fall through — user can create custom food
            }
        }
    }
}

// MARK: - FoodResultRow

struct FoodResultRow: View {
    let food: FoodItem
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(food.name).font(.body)
                    if let brand = food.brand {
                        Text(brand).font(.caption).foregroundStyle(.secondary)
                    }
                    Text("\(Int(food.caloriesPer100g)) kcal · \(Int(food.proteinPer100g))g P · \(Int(food.carbsPer100g))g C · \(Int(food.fatPer100g))g F  per 100 g")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if food.isFavorite {
                    Image(systemName: "heart.fill").foregroundStyle(.pink).font(.caption)
                }
                Image(systemName: "chevron.right").foregroundStyle(.tertiary).font(.caption)
            }
        }
        .buttonStyle(.plain)
    }
}
