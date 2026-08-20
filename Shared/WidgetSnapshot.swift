import Foundation

struct WidgetSnapshot: Codable, Equatable {
    var settings: UserSettings
    var affirmations: [AffirmationDTO]
}

enum WidgetSnapshotStore {
    static func save(_ snapshot: WidgetSnapshot) {
        guard let url = AppGroup.snapshotURL else { return }
        do {
            let data = try JSONEncoder().encode(snapshot)
            try data.write(to: url, options: [.atomic])
        } catch {
            // Widget snapshot writes are best-effort; the app remains usable without them.
        }
    }

    static func load() -> WidgetSnapshot? {
        guard let url = AppGroup.snapshotURL else { return nil }
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }
}
