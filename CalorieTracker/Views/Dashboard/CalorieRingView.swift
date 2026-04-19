import SwiftUI

struct CalorieRingView: View {
    let consumed: Double
    let goal: Double
    let remaining: Double

    private var progress: Double { min(1.0, consumed / max(1, goal)) }
    private var isOver: Bool { consumed > goal }

    @State private var animatedProgress: Double = 0

    var body: some View {
        HStack(spacing: 24) {
            // Ring
            ZStack {
                // Background track
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 18)

                // Progress arc
                Circle()
                    .trim(from: 0, to: animatedProgress)
                    .stroke(
                        isOver ? Color.red : Color.accentColor,
                        style: StrokeStyle(lineWidth: 18, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(duration: 0.8), value: animatedProgress)

                // Center text
                VStack(spacing: 2) {
                    Text("\(Int(consumed))")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                    Text("kcal")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 140, height: 140)
            .onAppear { animatedProgress = progress }
            .onChange(of: progress) { _, v in animatedProgress = v }

            // Stats
            VStack(alignment: .leading, spacing: 14) {
                statRow(label: "Goal",      value: "\(Int(goal)) kcal",      icon: "flag.fill",       color: .secondary)
                statRow(label: "Consumed",  value: "\(Int(consumed)) kcal",  icon: "fork.knife",      color: .accentColor)
                statRow(label: remaining > 0 ? "Remaining" : "Over by",
                        value: "\(Int(abs(remaining))) kcal",
                        icon: remaining > 0 ? "arrow.down.circle.fill" : "exclamationmark.circle.fill",
                        color: remaining > 0 ? .green : .red)
            }
        }
        .padding(.horizontal, 8)
    }

    private func statRow(label: String, value: String, icon: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 1) {
                Text(label).font(.caption).foregroundStyle(.secondary)
                Text(value).font(.subheadline.bold())
            }
        }
    }
}

#Preview {
    CalorieRingView(consumed: 1450, goal: 2000, remaining: 550)
        .padding()
}
