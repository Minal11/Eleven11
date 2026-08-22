import Foundation

enum AffirmationSource: String, Codable, CaseIterable, Identifiable {
    case defaults
    case mine
    case both

    var id: String { rawValue }

    var title: String {
        switch self {
        case .defaults: return "Defaults"
        case .mine: return "Mine"
        case .both: return "Both"
        }
    }

    var detail: String {
        switch self {
        case .defaults: return "Use the bundled Eleven11 affirmations."
        case .mine: return "Use only the affirmations you write."
        case .both: return "Use both default and personal affirmations."
        }
    }
}

enum NotificationMode: String, Codable, CaseIterable, Identifiable {
    case allTogether
    case oneByOne

    var id: String { rawValue }

    var title: String {
        switch self {
        case .allTogether: return "All Together"
        case .oneByOne: return "One by One"
        }
    }

    var detail: String {
        switch self {
        case .allTogether:
            return "At 11:11, receive one notification that opens your full affirmation session."
        case .oneByOne:
            return "At 11:11, receive each selected affirmation as its own notification, a few minutes apart."
        }
    }
}

struct UserSettings: Codable, Equatable {
    var affirmationSource: AffirmationSource
    var eleven11Enabled: Bool
    var eleven11AMEnabled: Bool
    var eleven11PMEnabled: Bool
    var affirmationCount: Int
    var notificationMode: NotificationMode
    var soundEnabled: Bool
    var defaultsSeedVersion: Int

    static let minAffirmationCount = 1
    static let maxAffirmationCount = 20
    static let defaultAffirmationCount = 10
    static let currentSeedVersion = 1

    static let `default` = UserSettings(
        affirmationSource: .both,
        eleven11Enabled: false,
        eleven11AMEnabled: true,
        eleven11PMEnabled: true,
        affirmationCount: defaultAffirmationCount,
        notificationMode: .allTogether,
        soundEnabled: true,
        defaultsSeedVersion: 0
    )

    var clampedCount: Int {
        min(Self.maxAffirmationCount, max(Self.minAffirmationCount, affirmationCount))
    }

    init(
        affirmationSource: AffirmationSource,
        eleven11Enabled: Bool,
        eleven11AMEnabled: Bool,
        eleven11PMEnabled: Bool,
        affirmationCount: Int,
        notificationMode: NotificationMode,
        soundEnabled: Bool,
        defaultsSeedVersion: Int
    ) {
        self.affirmationSource = affirmationSource
        self.eleven11Enabled = eleven11Enabled
        self.eleven11AMEnabled = eleven11AMEnabled
        self.eleven11PMEnabled = eleven11PMEnabled
        self.affirmationCount = min(
            Self.maxAffirmationCount,
            max(Self.minAffirmationCount, affirmationCount)
        )
        self.notificationMode = notificationMode
        self.soundEnabled = soundEnabled
        self.defaultsSeedVersion = defaultsSeedVersion
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        affirmationSource = try container.decodeIfPresent(AffirmationSource.self, forKey: .affirmationSource) ?? .both
        eleven11Enabled = try container.decodeIfPresent(Bool.self, forKey: .eleven11Enabled) ?? false
        eleven11AMEnabled = try container.decodeIfPresent(Bool.self, forKey: .eleven11AMEnabled) ?? true
        eleven11PMEnabled = try container.decodeIfPresent(Bool.self, forKey: .eleven11PMEnabled) ?? true
        let count = try container.decodeIfPresent(Int.self, forKey: .affirmationCount) ?? Self.defaultAffirmationCount
        affirmationCount = min(Self.maxAffirmationCount, max(Self.minAffirmationCount, count))
        notificationMode = try container.decodeIfPresent(NotificationMode.self, forKey: .notificationMode) ?? .allTogether
        soundEnabled = try container.decodeIfPresent(Bool.self, forKey: .soundEnabled) ?? true
        defaultsSeedVersion = try container.decodeIfPresent(Int.self, forKey: .defaultsSeedVersion) ?? 0
    }
}
