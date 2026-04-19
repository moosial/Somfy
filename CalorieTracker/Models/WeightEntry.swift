import Foundation
import SwiftData

@Model
final class WeightEntry {
    var id: UUID = UUID()
    var profileId: UUID = UUID()
    var weightKg: Double = 0
    var note: String = ""
    var loggedAt: Date = Date()

    init(weightKg: Double, profileId: UUID, note: String = "") {
        self.weightKg = weightKg
        self.profileId = profileId
        self.note = note
    }
}
