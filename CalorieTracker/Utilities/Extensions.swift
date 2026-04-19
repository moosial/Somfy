import SwiftUI

// MARK: - Double formatting

extension Double {
    var kcalString: String { "\(Int(self.rounded())) kcal" }
    var gramString: String { String(format: "%.1f g", self) }
    var mlString: String   { "\(Int(self.rounded())) ml" }
    var kgString: String   { String(format: "%.1f kg", self) }

    func percent(of total: Double) -> Double {
        guard total > 0 else { return 0 }
        return min(1.0, self / total)
    }
}

// MARK: - Date helpers

extension Date {
    var startOfDay: Date { Calendar.current.startOfDay(for: self) }
    var endOfDay: Date   { Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)! }

    var isToday: Bool { Calendar.current.isDateInToday(self) }

    func formatted(style: DateFormatter.Style) -> String {
        let f = DateFormatter()
        f.dateStyle = style
        f.timeStyle = .none
        return f.string(from: self)
    }

    var shortDayLabel: String {
        if Calendar.current.isDateInToday(self) { return "Today" }
        if Calendar.current.isDateInYesterday(self) { return "Yesterday" }
        let f = DateFormatter()
        f.dateFormat = "EEE d"
        return f.string(from: self)
    }
}

// MARK: - Color from macro

extension Color {
    static let macroProtein = Color.blue
    static let macroCarbs   = Color.orange
    static let macroFat     = Color.yellow
    static let macroFiber   = Color.green
    static let water        = Color.cyan
    static let calorie      = Color(red: 0.9, green: 0.2, blue: 0.2)
    static let cardBg       = Color(.secondarySystemBackground)
}

// MARK: - View modifiers

struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color.cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

extension View {
    func card() -> some View { modifier(CardModifier()) }
}

// MARK: - Progress ring helper

struct RingShape: Shape {
    var progress: Double   // 0–1
    var startAngle: Double = -90

    func path(in rect: CGRect) -> Path {
        Path { p in
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let radius = min(rect.width, rect.height) / 2
            let end    = startAngle + progress * 360
            p.addArc(center: center, radius: radius,
                     startAngle: .degrees(startAngle),
                     endAngle: .degrees(end),
                     clockwise: false)
        }
    }
}
