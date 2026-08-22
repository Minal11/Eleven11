import Foundation
import SwiftData

@Model
final class Affirmation {
    @Attribute(.unique) var id: UUID
    var text: String
    var isDefault: Bool
    var isFavorite: Bool
    var createdAt: Date
    /// Reserved for a future Phase 2 category field. Unused in Phase 1.
    var category: String?

    init(
        id: UUID = UUID(),
        text: String,
        isDefault: Bool,
        isFavorite: Bool = false,
        createdAt: Date = .now,
        category: String? = nil
    ) {
        self.id = id
        self.text = text
        self.isDefault = isDefault
        self.isFavorite = isFavorite
        self.createdAt = createdAt
        self.category = category
    }

    var dto: AffirmationDTO {
        AffirmationDTO(id: id, text: text, isDefault: isDefault, isFavorite: isFavorite)
    }
}
