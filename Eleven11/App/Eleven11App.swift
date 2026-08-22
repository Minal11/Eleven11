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
        let tab = UITabBarAppearance()
        tab.configureWithTransparentBackground()
        tab.backgroundColor = UIColor(ElevenColor.roseWhite).withAlphaComponent(0.92)
        UITabBar.appearance().standardAppearance = tab
        UITabBar.appearance().scrollEdgeAppearance = tab
        UITabBar.appearance().tintColor = UIColor(ElevenColor.deepRose)

        let nav = UINavigationBarAppearance()
        nav.configureWithTransparentBackground()
        let serifLarge = UIFont.preferredFont(forTextStyle: .largeTitle).withDesign(.serif) ?? UIFont.preferredFont(forTextStyle: .largeTitle)
        let serifInline = UIFont.preferredFont(forTextStyle: .headline).withDesign(.serif) ?? UIFont.preferredFont(forTextStyle: .headline)
        nav.largeTitleTextAttributes = [
            .foregroundColor: UIColor(ElevenColor.primaryText),
            .font: serifLarge
        ]
        nav.titleTextAttributes = [
            .foregroundColor: UIColor(ElevenColor.primaryText),
            .font: serifInline
        ]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav
        UINavigationBar.appearance().tintColor = UIColor(ElevenColor.deepRose)

        NotificationDelegate.shared.router = DeepLinkRouter.shared
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(settingsStore)
                .environment(router)
                .tint(ElevenColor.primaryRose)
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

private extension UIFont {
    func withDesign(_ design: UIFontDescriptor.SystemDesign) -> UIFont? {
        guard let descriptor = fontDescriptor.withDesign(design) else { return nil }
        return UIFont(descriptor: descriptor, size: pointSize)
    }
}
