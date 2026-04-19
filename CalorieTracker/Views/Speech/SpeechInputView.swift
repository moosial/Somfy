import SwiftUI
import SwiftData

struct SpeechInputView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(AppState.self) private var appState

    @Query private var localFoods: [FoodItem]

    @StateObject private var speechService = SpeechRecognitionService()

    @State private var parsedEntries: [ParsedFoodEntry] = []
    @State private var editingIndex: Int?
    @State private var showPermissionAlert = false
    @State private var isSaving = false
    @State private var phase: Phase = .idle

    enum Phase { case idle, listening, parsed, saving }

    private var allFoods: [FoodItem] { localFoods + BuiltInFoodDatabase.foods }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Instructions / transcript area
                transcriptArea

                Divider()

                // Parsed results
                if !parsedEntries.isEmpty {
                    parsedList
                }

                Spacer()

                // Mic button + status
                bottomControls
            }
            .navigationTitle("Voice Log")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                if !parsedEntries.isEmpty {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Add All") { addAll() }
                            .bold()
                    }
                }
            }
            .alert("Microphone Access Required", isPresented: $showPermissionAlert) {
                Button("Open Settings") { openSettings() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Please enable Microphone and Speech Recognition in Settings to use voice logging.")
            }
            .task { await speechService.requestAuthorization() }
            .onChange(of: speechService.isListening) { _, isNow in
                if !isNow && !speechService.transcript.isEmpty {
                    parseTranscript(speechService.transcript)
                }
            }
        }
    }

    // MARK: - Transcript area

    private var transcriptArea: some View {
        VStack(spacing: 16) {
            if speechService.isListening {
                Text(speechService.transcript.isEmpty ? "Listening…" : speechService.transcript)
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(speechService.transcript.isEmpty ? .secondary : .primary)
                    .animation(.easeIn, value: speechService.transcript)
                    .padding()
            } else if parsedEntries.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "mic.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.tint)
                    Text("Tap the mic and say what you ate")
                        .font(.title3.bold())
                    VStack(alignment: .leading, spacing: 6) {
                        exampleRow("\"I had 200g of chicken and rice for lunch\"")
                        exampleRow("\"Two eggs and a banana for breakfast\"")
                        exampleRow("\"A cup of coffee and a granola bar\"")
                        exampleRow("\"Add 500ml of water\"")
                    }
                    .padding(.top, 4)
                }
                .padding()
                .multilineTextAlignment(.center)
            } else {
                Text(speechService.transcript)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .padding(.top, 12)
            }
        }
        .frame(minHeight: 160)
    }

    private func exampleRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: "quote.opening")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Parsed entries list

    private var parsedList: some View {
        List {
            Section("Recognized foods — tap to edit") {
                ForEach(Array(parsedEntries.enumerated()), id: \.offset) { idx, entry in
                    ParsedEntryRow(
                        entry: entry,
                        foods: allFoods,
                        onUpdate: { updated in
                            parsedEntries[idx] = updated
                        },
                        onRemove: {
                            parsedEntries.remove(at: idx)
                        }
                    )
                }
            }
        }
        .listStyle(.insetGrouped)
        .frame(maxHeight: 320)
    }

    // MARK: - Bottom controls

    private var bottomControls: some View {
        VStack(spacing: 16) {
            if let error = speechService.error {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            // Animated mic button
            Button {
                toggleListening()
            } label: {
                ZStack {
                    Circle()
                        .fill(speechService.isListening ? Color.red : Color.accentColor)
                        .frame(width: 72, height: 72)

                    if speechService.isListening {
                        Circle()
                            .stroke(Color.red.opacity(0.3), lineWidth: 8)
                            .frame(width: 88, height: 88)
                            .scaleEffect(pulseScale)
                            .animation(.easeInOut(duration: 0.8).repeatForever(), value: pulseScale)
                    }

                    Image(systemName: speechService.isListening ? "stop.fill" : "mic.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(.white)
                }
            }
            .buttonStyle(.plain)
            .onAppear { pulseScale = 1.2 }

            Text(speechService.isListening ? "Tap to stop" : "Tap to speak")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 24)
    }

    @State private var pulseScale: CGFloat = 1.0

    // MARK: - Actions

    private func toggleListening() {
        guard speechService.canRecord else {
            if speechService.authorizationStatus != .authorized {
                Task { await speechService.requestAuthorization() }
            } else {
                showPermissionAlert = true
            }
            return
        }

        if speechService.isListening {
            speechService.stopListening()
        } else {
            parsedEntries = []
            speechService.startListening()
        }
    }

    private func parseTranscript(_ text: String) {
        let results = NLPFoodParser.shared.parse(transcript: text, availableFoods: allFoods)
        parsedEntries = results.filter { !$0.foodName.isEmpty }
    }

    private func addAll() {
        guard let pid = appState.activeProfileId else { return }
        isSaving = true

        for entry in parsedEntries {
            let foodItem: FoodItem
            if let matched = entry.matchedItem {
                foodItem = matched
            } else {
                // Unknown food — create with 0 nutrition as placeholder
                let custom = FoodItem(
                    name: entry.foodName,
                    caloriesPer100g: 0, proteinPer100g: 0,
                    carbsPer100g: 0, fatPer100g: 0
                )
                custom.isCustom = true
                context.insert(custom)
                foodItem = custom
            }

            let mealEntry = MealEntry(
                foodItem: foodItem,
                amountG: entry.amountG,
                mealType: entry.mealType ?? .snacks,
                profileId: pid,
                viaSpeech: true
            )
            context.insert(mealEntry)
        }

        try? context.save()
        isSaving = false
        dismiss()
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - ParsedEntryRow (inline editing)

struct ParsedEntryRow: View {
    var entry: ParsedFoodEntry
    let foods: [FoodItem]
    let onUpdate: (ParsedFoodEntry) -> Void
    let onRemove: () -> Void

    @State private var amountText: String
    @State private var selectedMeal: MealEntry.MealType

    init(entry: ParsedFoodEntry, foods: [FoodItem], onUpdate: @escaping (ParsedFoodEntry) -> Void, onRemove: @escaping () -> Void) {
        self.entry = entry
        self.foods = foods
        self.onUpdate = onUpdate
        self.onRemove = onRemove
        _amountText   = State(initialValue: String(format: "%.0f", entry.amountG))
        _selectedMeal = State(initialValue: entry.mealType ?? .snacks)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.foodName)
                        .font(.body.bold())
                    if let matched = entry.matchedItem {
                        Text("\(Int(matched.calories(for: entry.amountG))) kcal · matched ✓")
                            .font(.caption)
                            .foregroundStyle(.green)
                    } else {
                        Text("Not found in database — will be added with 0 kcal")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }
                Spacer()
                Button(role: .destructive, action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.red)
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 12) {
                // Amount
                HStack {
                    TextField("g", text: $amountText)
                        .keyboardType(.decimalPad)
                        .frame(width: 60)
                        .onChange(of: amountText) { _, v in
                            var updated = entry
                            updated.amountG = Double(v) ?? entry.amountG
                            onUpdate(updated)
                        }
                    Text("g").foregroundStyle(.secondary).font(.subheadline)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 8))

                // Meal picker
                Picker("", selection: $selectedMeal) {
                    ForEach(MealEntry.MealType.allCases, id: \.self) { m in
                        Text(m.displayName).tag(m)
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: selectedMeal) { _, m in
                    var updated = entry
                    updated.mealType = m
                    onUpdate(updated)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
