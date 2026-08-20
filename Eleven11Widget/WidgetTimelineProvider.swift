import WidgetKit

struct AffirmationEntry: TimelineEntry {
    let date: Date
    let text: String
    let isDefault: Bool
}

struct WidgetTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> AffirmationEntry {
        AffirmationEntry(
            date: Date(),
            text: AffirmationDTO.placeholder.text,
            isDefault: true
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (AffirmationEntry) -> Void) {
        completion(entry(for: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AffirmationEntry>) -> Void) {
        let calendar = Calendar.current
        let now = Date()
        let hourStart = calendar.dateInterval(of: .hour, for: now)?.start ?? now

        var entries: [AffirmationEntry] = []
        entries.reserveCapacity(24)

        for offset in 0..<24 {
            guard let date = calendar.date(byAdding: .hour, value: offset, to: hourStart) else { continue }
            entries.append(entry(for: date))
        }

        let refreshDate = calendar.date(byAdding: .hour, value: 24, to: hourStart)
            ?? now.addingTimeInterval(24 * 60 * 60)
        completion(Timeline(entries: entries, policy: .after(refreshDate)))
    }

    private func entry(for date: Date) -> AffirmationEntry {
        let snapshot = WidgetSnapshotStore.load()
        let pool = AffirmationSelectionService.resolvedPool(
            from: snapshot?.affirmations ?? [],
            source: snapshot?.settings.affirmationSource ?? .both
        )
        let chosen = AffirmationSelectionService.affirmation(for: date, pool: pool)
        return AffirmationEntry(date: date, text: chosen.text, isDefault: chosen.isDefault)
    }
}
