import Foundation
import SwiftData

@MainActor
final class DataController {
    static let shared = DataController()

    let container: ModelContainer

    init() {
        let schema = Schema([Affirmation.self, Eleven11Session.self])
        let configuration = ModelConfiguration(
            "Eleven11",
            schema: schema,
            url: AppGroup.storeURL
        )

        do {
            container = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            do {
                container = try ModelContainer(for: schema)
            } catch {
                fatalError("Eleven11 could not create a SwiftData container: \(error)")
            }
        }
    }

    func seedIfNeeded(settingsStore: SettingsStore) {
        let context = container.mainContext
        let existingDefaults = ((try? context.fetch(FetchDescriptor<Affirmation>())) ?? []).filter(\.isDefault)

        if existingDefaults.isEmpty || settingsStore.settings.defaultsSeedVersion < UserSettings.currentSeedVersion {
            if existingDefaults.isEmpty {
                for text in DefaultAffirmations.all {
                    context.insert(
                        Affirmation(
                            text: text,
                            isDefault: true,
                            createdAt: Date(timeIntervalSince1970: 0)
                        )
                    )
                }
            }
            settingsStore.settings.defaultsSeedVersion = UserSettings.currentSeedVersion
            settingsStore.persist()
            try? context.save()
        }
    }
}
