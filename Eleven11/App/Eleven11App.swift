import SwiftData
import SwiftUI
import UIKit
import UserNotifications

@main
struct Eleven11App: App {
    @State private var dataController = DataController.shared
    @State private var settingsStore = SettingsStore.shared
    @State private var router = DeepLinkRouter.shared

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(ElevenColor.softWhite)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().tintColor = UIColor(ElevenColor.accent)

        NotificationDelegate.shared.router = DeepLinkRouter.shared
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(settingsStore)
                .environment(router)
                .tint(ElevenColor.primary)
                .onOpenURL { router.handle($0) }
                .task {
                    dataController.seedIfNeeded(settingsStore: settingsStore)
                    WidgetDataSync.sync(
                        context: dataController.container.mainContext,
                        settings: settingsStore.settings
                    )
                    await NotificationScheduler.shared.reschedule(
                        settings: settingsStore.settings,
                        context: dataController.container.mainContext
                    )
                }
        }
        .modelContainer(dataController.container)
    }
}
