import Foundation
import SwiftUI
import SwiftData

/// Shared observable that holds the currently active user profile.
/// Injected as @Environment throughout the app.
@Observable
final class AppState {
    var activeProfileId: UUID?
    var activeProfile: UserProfile?

    func activate(_ profile: UserProfile) {
        activeProfileId = profile.id
        activeProfile = profile
    }
}
