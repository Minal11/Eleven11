import Foundation

/// Shared selection logic for the app, widget, and 11:11 notifications.
enum AffirmationSelectionService {
    static func pool(from items: [AffirmationDTO], source: AffirmationSource) -> [AffirmationDTO] {
        switch source {
        case .defaults:
            return items.filter(\.isDefault)
        case .mine:
            return items.filter { !$0.isDefault }
        case .both:
            return items
        }
    }

    /// Returns the selected pool, falling back to defaults so widgets and notifications are never empty.
    static func resolvedPool(from items: [AffirmationDTO], source: AffirmationSource) -> [AffirmationDTO] {
        let selected = pool(from: items, source: source)
        if !selected.isEmpty { return selected }
        let defaults = items.filter(\.isDefault)
        if !defaults.isEmpty { return defaults }
        return DefaultAffirmations.all.enumerated().map { index, text in
            AffirmationDTO(
                id: UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", index + 1)) ?? UUID(),
                text: text,
                isDefault: true,
                isFavorite: false
            )
        }
    }

    static func chooseOne(from items: [AffirmationDTO], avoiding lastID: UUID?) -> AffirmationDTO {
        guard !items.isEmpty else { return .placeholder }
        if items.count == 1 { return items[0] }
        if let lastID {
            let options = items.filter { $0.id != lastID }
            return options.randomElement() ?? items[0]
        }
        return items.randomElement() ?? items[0]
    }

    static func select(count: Int, from items: [AffirmationDTO], source: AffirmationSource) -> [AffirmationDTO] {
        let resolved = resolvedPool(from: items, source: source)
        guard !resolved.isEmpty else { return [] }
        let target = max(1, count)
        var remaining = resolved.shuffled()
        var result: [AffirmationDTO] = []
        result.reserveCapacity(target)

        while result.count < target {
            if remaining.isEmpty {
                remaining = resolved.shuffled()
            }
            if let last = result.last, remaining.first?.id == last.id, remaining.count > 1 {
                remaining.swapAt(0, 1)
            }
            result.append(remaining.removeFirst())
        }
        return result
    }

    /// Stable hourly assignment for a calendar day so widget reloads keep the same hour's affirmation.
    static func affirmation(for date: Date, pool: [AffirmationDTO]) -> AffirmationDTO {
        let items = pool.isEmpty ? [AffirmationDTO.placeholder] : pool
        let day = Calendar.current.startOfDay(for: date)
        var generator = SeededGenerator(seed: UInt64(day.timeIntervalSince1970.bitPattern))
        let shuffled = items.shuffled(using: &generator)
        let hour = Calendar.current.component(.hour, from: date)
        return shuffled[hour % shuffled.count]
    }
}

struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}
