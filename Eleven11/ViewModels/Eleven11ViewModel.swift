import Foundation
import Observation
import UserNotifications

@Observable
@MainActor
final class Eleven11ViewModel {
    var authorizationStatus: UNAuthorizationStatus = .notDetermined

    var isDenied: Bool {
        authorizationStatus == .denied
    }

    func refreshStatus() async {
        authorizationStatus = await NotificationPermissionService.status()
    }

    func setEnabled(_ enabled: Bool, settingsStore: SettingsStore) async {
        if enabled {
            let granted = await NotificationPermissionService.request()
            authorizationStatus = await NotificationPermissionService.status()
            settingsStore.settings.eleven11Enabled = granted
        } else {
            settingsStore.settings.eleven11Enabled = false
        }
    }
}
