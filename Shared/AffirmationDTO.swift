import Foundation

struct AffirmationDTO: Codable, Identifiable, Equatable, Hashable {
    var id: UUID
    var text: String
    var isDefault: Bool
    var isFavorite: Bool

    var sourceLabel: String {
        isDefault ? "Default" : "My Affirmation"
    }

    static let placeholder = AffirmationDTO(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000111")!,
        text: "I trust that beautiful things are unfolding for me.",
        isDefault: true,
        isFavorite: false
    )
}
