import Foundation
import Observation
import SwiftData

@Observable
@MainActor
final class TodayViewModel {
    private(set) var current: Affirmation?
    private var playlist: [UUID] = []
    private var index: Int = 0

    func update(affirmations: [Affirmation], settingsStore: SettingsStore) {
        let pool = visiblePool(from: affirmations, source: settingsStore.settings.affirmationSource)
        let ids = pool.map(\.id)

        if playlist != ids {
            playlist = ids
            if let saved = settingsStore.currentAffirmationID,
               let savedIndex = playlist.firstIndex(of: saved) {
                index = savedIndex
            } else if let first = playlist.first {
                index = 0
                settingsStore.currentAffirmationID = first
            } else {
                index = 0
                current = nil
                return
            }
        }

        refreshCurrent(from: pool)
    }

    func next(affirmations: [Affirmation], settingsStore: SettingsStore) {
        guard playlist.count > 1 else { return }
        index = (index + 1) % playlist.count
        settingsStore.currentAffirmationID = playlist[index]
        refreshCurrent(from: visiblePool(from: affirmations, source: settingsStore.settings.affirmationSource))
    }

    func previous(affirmations: [Affirmation], settingsStore: SettingsStore) {
        guard playlist.count > 1 else { return }
        index = (index - 1 + playlist.count) % playlist.count
        settingsStore.currentAffirmationID = playlist[index]
        refreshCurrent(from: visiblePool(from: affirmations, source: settingsStore.settings.affirmationSource))
    }

    func toggleFavorite(context: ModelContext, settings: UserSettings) {
        guard let current else { return }
        current.isFavorite.toggle()
        try? context.save()
        WidgetDataSync.sync(context: context, settings: settings)
    }

    private func visiblePool(from affirmations: [Affirmation], source: AffirmationSource) -> [Affirmation] {
        let selected: [Affirmation]
        switch source {
        case .defaults:
            selected = affirmations.filter(\.isDefault)
        case .mine:
            selected = affirmations.filter { !$0.isDefault }
        case .both:
            selected = affirmations
        }
        if !selected.isEmpty { return selected }
        return affirmations.filter(\.isDefault)
    }

    private func refreshCurrent(from pool: [Affirmation]) {
        guard !playlist.isEmpty else {
            current = nil
            return
        }
        let id = playlist[min(index, playlist.count - 1)]
        current = pool.first(where: { $0.id == id }) ?? pool.first
    }
}
