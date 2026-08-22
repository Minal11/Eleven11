import Foundation
import SwiftData

@Model
final class Eleven11Session {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var scheduledFor: Date
    var affirmationTexts: [String]

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        scheduledFor: Date,
        affirmationTexts: [String]
    ) {
        self.id = id
        self.createdAt = createdAt
        self.scheduledFor = scheduledFor
        self.affirmationTexts = affirmationTexts
    }
}
