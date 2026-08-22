import Foundation

enum AppGroup {
    /// App Group identifier shared by the Eleven11 app and widget.
    /// Must be enabled for both targets in Xcode Signing & Capabilities.
    static let identifier = "group.com.minalkondawar.eleven11"

    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: identifier)
    }

    static var storeURL: URL {
        let base = containerURL
            ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base.appendingPathComponent("Eleven11.store")
    }

    static var snapshotURL: URL? {
        let base = containerURL
            ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
        guard let base else { return nil }
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base.appendingPathComponent("WidgetSnapshot.json")
    }

    static var isConfigured: Bool {
        containerURL != nil
    }
}
