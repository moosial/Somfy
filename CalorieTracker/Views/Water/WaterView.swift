import SwiftUI
import SwiftData

struct WaterView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context

    @Query private var allWater: [WaterEntry]

    @State private var customAmountText = ""
    @State private var showCustomInput = false

    private var today: Date { Date() }

    private var todayEntries: [WaterEntry] {
        guard let pid = appState.activeProfileId else { return [] }
        let start = today.startOfDay
        let end   = today.endOfDay
        return allWater
            .filter { $0.profileId == pid && $0.loggedAt >= start && $0.loggedAt < end }
            .sorted { $0.loggedAt > $1.loggedAt }
    }

    private var totalML: Double { todayEntries.reduce(0) { $0 + $1.amountML } }
    private var goalML: Double  { appState.activeProfile?.waterGoalML ?? 2000 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Progress ring
                    waterRing

                    // Quick-add buttons
                    quickAddGrid

                    // Custom amount
                    customAmountButton

                    // History
                    if !todayEntries.isEmpty {
                        historySection
                    }

                    Spacer(minLength: 80)
                }
                .padding()
            }
            .navigationTitle("Water")
        }
    }

    // MARK: - Subviews

    private var waterRing: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 20)
                Circle()
                    .trim(from: 0, to: totalML.percent(of: goalML))
                    .stroke(Color.water, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(duration: 0.6), value: totalML)
                VStack(spacing: 4) {
                    Text("\(Int(totalML))")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                    Text("ml")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 180, height: 180)

            Text("Goal: \(Int(goalML)) ml")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if totalML >= goalML {
                Label("Daily goal reached! 🎉", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.subheadline.bold())
            }
        }
        .card()
    }

    private var quickAddGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Add").font(.headline)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(Constants.WaterQuickAddML.allCases, id: \.self) { option in
                    Button {
                        addWater(ml: option.rawValue)
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: option.icon)
                                .font(.title2)
                                .foregroundStyle(.water)
                            Text(option.label)
                                .font(.subheadline.bold())
                        }
                        .frame(maxWidth: .infinity, minHeight: 70)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .card()
    }

    private var customAmountButton: some View {
        Button {
            showCustomInput = true
        } label: {
            Label("Custom Amount…", systemImage: "plus.circle")
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showCustomInput) {
            customAmountSheet
        }
    }

    private var customAmountSheet: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        TextField("Amount", text: $customAmountText)
                            .keyboardType(.numberPad)
                        Text("ml").foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Custom Amount")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showCustomInput = false; customAmountText = "" }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        if let ml = Double(customAmountText) {
                            addWater(ml: ml)
                            customAmountText = ""
                            showCustomInput = false
                        }
                    }
                    .disabled(Double(customAmountText) == nil)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Today").font(.headline)
            ForEach(todayEntries) { entry in
                HStack {
                    Image(systemName: "drop.fill").foregroundStyle(.water)
                    Text(entry.amountML.mlString)
                    Spacer()
                    Text(entry.loggedAt, style: .time)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        context.delete(entry)
                        try? context.save()
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
        .card()
    }

    private func addWater(ml: Double) {
        guard let pid = appState.activeProfileId else { return }
        let entry = WaterEntry(amountML: ml, profileId: pid)
        context.insert(entry)
        try? context.save()
    }
}
