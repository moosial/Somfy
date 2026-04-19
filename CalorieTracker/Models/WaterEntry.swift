import Foundation
import SwiftData

@Model
final class WaterEntry {
    var id: UUID = UUID()
    var profileId: UUID = UUID()
    var amountML: Double = 0
    var loggedAt: Date = Date()

    init(amountML: Double, profileId: UUID) {
        self.amountML = amountML
        self.profileId = profileId
    }
}
