import Foundation
import SwiftData
import UserNotifications

/// Dedicated 11:11 scheduling service. Easy to replace or extend later.
@MainActor
final class NotificationScheduler {
    static let shared = NotificationScheduler()

    static let identifierPrefix = "eleven11.notification"
    static let sessionIDKey = "sessionID"
    static let indexKey = "index"
    static let destinationKey = "destination"
    static let destinationSession = "eleven11Session"

    /// Spacing between one-by-one notifications. Intentionally coarse; iOS is not second-precise.
    static let oneByOneSpacing: TimeInterval = 120

    /// Stay under iOS's pending local notification limit (64).
    static let maxPendingNotifications = 60

    private let center = UNUserNotificationCenter.current()
    private let calendar = Calendar.current

    func reschedule(settings: UserSettings, context: ModelContext) async {
        await removePendingEleven11Notifications()
        deleteUpcomingSessions(context: context)
        pruneSessions(context: context)

        guard settings.eleven11Enabled else { return }
        guard settings.eleven11AMEnabled || settings.eleven11PMEnabled else { return }

        let pool = fetchPool(context: context, source: settings.affirmationSource)
        guard !pool.isEmpty else { return }

        let perOccurrence = settings.notificationMode == .allTogether
            ? 1
            : settings.clampedCount
        let timesPerDay = (settings.eleven11AMEnabled ? 1 : 0) + (settings.eleven11PMEnabled ? 1 : 0)
        guard perOccurrence > 0, timesPerDay > 0 else { return }

        let maxDays = min(7, max(1, Self.maxPendingNotifications / (perOccurrence * timesPerDay)))
        let occurrences = upcomingOccurrences(
            includeAM: settings.eleven11AMEnabled,
            includePM: settings.eleven11PMEnabled,
            days: maxDays
        )

        for date in occurrences {
            let selected = AffirmationSelectionService.select(
                count: settings.clampedCount,
                from: pool,
                source: settings.affirmationSource
            )
            guard !selected.isEmpty else { continue }

            let session = Eleven11Session(
                scheduledFor: date,
                affirmationTexts: selected.map(\.text)
            )
            context.insert(session)

            switch settings.notificationMode {
            case .allTogether:
                scheduleAllTogether(session: session, at: date, soundEnabled: settings.soundEnabled)
            case .oneByOne:
                scheduleOneByOne(session: session, startingAt: date, soundEnabled: settings.soundEnabled)
            }
        }

        try? context.save()
    }

    private func fetchPool(context: ModelContext, source: AffirmationSource) -> [AffirmationDTO] {
        let descriptor = FetchDescriptor<Affirmation>(sortBy: [SortDescriptor(\.createdAt)])
        let items = (try? context.fetch(descriptor)) ?? []
        return AffirmationSelectionService.resolvedPool(from: items.map(\.dto), source: source)
    }

    private func upcomingOccurrences(includeAM: Bool, includePM: Bool, days: Int) -> [Date] {
        let now = Date()
        let timesPerDay = (includeAM ? 1 : 0) + (includePM ? 1 : 0)
        guard timesPerDay > 0 else { return [] }

        var dates: [Date] = []
        let needed = max(1, days * timesPerDay)
        let dayStart = calendar.startOfDay(for: now)

        for dayOffset in 0..<(days + 2) {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: dayStart) else { continue }
            if includeAM, let am = dateOn(day, hour: 11, minute: 11), am > now {
                dates.append(am)
            }
            if includePM, let pm = dateOn(day, hour: 23, minute: 11), pm > now {
                dates.append(pm)
            }
            if dates.count >= needed { break }
        }

        return Array(dates.prefix(needed))
    }

    private func dateOn(_ day: Date, hour: Int, minute: Int) -> Date? {
        var components = calendar.dateComponents([.year, .month, .day], from: day)
        components.hour = hour
        components.minute = minute
        components.second = 0
        return calendar.date(from: components)
    }

    private func scheduleAllTogether(session: Eleven11Session, at date: Date, soundEnabled: Bool) {
        let content = UNMutableNotificationContent()
        content.title = "Eleven11 ✨"
        content.body = "Your affirmations are ready."
        content.userInfo = [
            Self.destinationKey: Self.destinationSession,
            Self.sessionIDKey: session.id.uuidString
        ]
        if soundEnabled {
            content.sound = .default
        }

        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: "\(Self.identifierPrefix).allTogether.\(session.id.uuidString)",
            content: content,
            trigger: trigger
        )
        center.add(request)
    }

    private func scheduleOneByOne(session: Eleven11Session, startingAt date: Date, soundEnabled: Bool) {
        for (index, text) in session.affirmationTexts.enumerated() {
            let fireDate = date.addingTimeInterval(Self.oneByOneSpacing * TimeInterval(index))
            guard fireDate > Date() else { continue }

            let content = UNMutableNotificationContent()
            content.title = "Eleven11 ✨"
            content.body = text
            content.userInfo = [
                Self.destinationKey: Self.destinationSession,
                Self.sessionIDKey: session.id.uuidString,
                Self.indexKey: index
            ]
            if soundEnabled {
                content.sound = .default
            }

            let components = calendar.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: fireDate
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(
                identifier: "\(Self.identifierPrefix).oneByOne.\(session.id.uuidString).\(index)",
                content: content,
                trigger: trigger
            )
            center.add(request)
        }
    }

    private func removePendingEleven11Notifications() async {
        let pending = await center.pendingNotificationRequests()
        let identifiers = pending
            .map(\.identifier)
            .filter { $0.hasPrefix(Self.identifierPrefix) }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    private func deleteUpcomingSessions(context: ModelContext) {
        let now = Date()
        let descriptor = FetchDescriptor<Eleven11Session>()
        if let sessions = try? context.fetch(descriptor) {
            sessions.filter { $0.scheduledFor >= now }.forEach(context.delete)
        }
    }

    private func pruneSessions(context: ModelContext) {
        let cutoff = calendar.date(byAdding: .day, value: -14, to: Date()) ?? Date().addingTimeInterval(-14 * 86400)
        let descriptor = FetchDescriptor<Eleven11Session>()
        if let sessions = try? context.fetch(descriptor) {
            sessions.filter { $0.scheduledFor < cutoff }.forEach(context.delete)
        }
    }
}
