import Foundation
import Observation

@Observable
@MainActor
final class SettingsStore {
    static let shared = SettingsStore()

    private static let defaultsKey = "eleven11.userSettings"
    private static let currentAffirmationKey = "eleven11.currentAffirmationID"

    var settings: UserSettings
    var currentAffirmationID: UUID?

    private let defaults: UserDefaults

    init(defaults: UserDefaults? = UserDefaults(suiteName: AppGroup.identifier)) {
        self.defaults = defaults ?? .standard
        if let data = self.defaults.data(forKey: Self.defaultsKey),
           let decoded = try? JSONDecoder().decode(UserSettings.self, from: data) {
            settings = decoded
        } else {
            settings = .default
        }
        if let idString = self.defaults.string(forKey: Self.currentAffirmationKey) {
            currentAffirmationID = UUID(uuidString: idString)
        } else {
            currentAffirmationID = nil
        }
    }

    func persist() {
        settings.affirmationCount = settings.clampedCount
        if let data = try? JSONEncoder().encode(settings) {
            defaults.set(data, forKey: Self.defaultsKey)
        }
        if let currentAffirmationID {
            defaults.set(currentAffirmationID.uuidString, forKey: Self.currentAffirmationKey)
        } else {
            defaults.removeObject(forKey: Self.currentAffirmationKey)
        }
    }
}
