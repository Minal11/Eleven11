import Foundation
import Observation

enum AppTab: Hashable {
    case today
    case affirmations
    case eleven11
    case settings
}

struct SessionPresentation: Identifiable, Equatable {
    let id: UUID
    var focusIndex: Int?
}

@Observable
@MainActor
final class DeepLinkRouter {
    static let shared = DeepLinkRouter()

    var selectedTab: AppTab = .today
    var sessionPresentation: SessionPresentation?

    func handle(_ url: URL) {
        guard url.scheme == "eleven11" else { return }

        let host = url.host?.lowercased()
        switch host {
        case "today":
            selectedTab = .today
        case "affirmations":
            selectedTab = .affirmations
        case "eleven11":
            selectedTab = .eleven11
        case "session":
            presentSession(from: url)
        default:
            if let host, let id = UUID(uuidString: host) {
                sessionPresentation = SessionPresentation(id: id)
            }
        }
    }

    func handle(userInfo: [AnyHashable: Any]) {
        guard let destination = userInfo[NotificationScheduler.destinationKey] as? String,
              destination == NotificationScheduler.destinationSession,
              let idString = userInfo[NotificationScheduler.sessionIDKey] as? String,
              let id = UUID(uuidString: idString)
        else { return }

        sessionPresentation = SessionPresentation(
            id: id,
            focusIndex: userInfo[NotificationScheduler.indexKey] as? Int
        )
    }

    private func presentSession(from url: URL) {
        let pathID = url.pathComponents.first { $0 != "/" }
        guard let pathID, let id = UUID(uuidString: pathID) else { return }
        let index = URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?
            .first(where: { $0.name == "index" })?
            .value
            .flatMap(Int.init)
        sessionPresentation = SessionPresentation(id: id, focusIndex: index)
    }
}
