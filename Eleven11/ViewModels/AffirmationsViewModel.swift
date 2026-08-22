import Foundation
import Observation
import SwiftData

enum AffirmationFilter: String, CaseIterable, Identifiable {
    case all
    case defaults
    case mine
    case favorites

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All"
        case .defaults: return "Defaults"
        case .mine: return "Mine"
        case .favorites: return "Favorites"
        }
    }
}

@Observable
@MainActor
final class AffirmationsViewModel {
    var filter: AffirmationFilter = .all
    var editor: EditorDestination?

    enum EditorDestination: Identifiable {
        case add
        case edit(Affirmation)

        var id: String {
            switch self {
            case .add: return "add"
            case .edit(let affirmation): return affirmation.id.uuidString
            }
        }
    }

    func visible(from affirmations: [Affirmation]) -> [Affirmation] {
        switch filter {
        case .all:
            return affirmations
        case .defaults:
            return affirmations.filter(\.isDefault)
        case .mine:
            return affirmations.filter { !$0.isDefault }
        case .favorites:
            return affirmations.filter(\.isFavorite)
        }
    }

    func add(text: String, context: ModelContext, settings: UserSettings) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        context.insert(Affirmation(text: trimmed, isDefault: false))
        try? context.save()
        WidgetDataSync.sync(context: context, settings: settings)
    }

    func update(_ affirmation: Affirmation, text: String, context: ModelContext, settings: UserSettings) {
        guard !affirmation.isDefault else { return }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        affirmation.text = trimmed
        try? context.save()
        WidgetDataSync.sync(context: context, settings: settings)
    }

    func delete(_ affirmation: Affirmation, context: ModelContext, settings: UserSettings) {
        guard !affirmation.isDefault else { return }
        context.delete(affirmation)
        try? context.save()
        WidgetDataSync.sync(context: context, settings: settings)
    }

    func toggleFavorite(_ affirmation: Affirmation, context: ModelContext, settings: UserSettings) {
        affirmation.isFavorite.toggle()
        try? context.save()
        WidgetDataSync.sync(context: context, settings: settings)
    }
}
