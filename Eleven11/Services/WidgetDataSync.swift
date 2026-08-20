import SwiftData
import WidgetKit

enum WidgetDataSync {
    @MainActor
    static func sync(context: ModelContext, settings: UserSettings) {
        let descriptor = FetchDescriptor<Affirmation>(
            sortBy: [SortDescriptor(\.createdAt)]
        )
        let items = (try? context.fetch(descriptor)) ?? []
        let snapshot = WidgetSnapshot(
            settings: settings,
            affirmations: items.map(\.dto)
        )
        WidgetSnapshotStore.save(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
