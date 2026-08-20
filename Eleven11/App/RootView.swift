import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Environment(SettingsStore.self) private var settingsStore
    @Environment(DeepLinkRouter.self) private var router
    @Query(sort: \Eleven11Session.scheduledFor, order: .reverse) private var sessions: [Eleven11Session]

    var body: some View {
        @Bindable var router = router

        TabView(selection: $router.selectedTab) {
            TodayView()
                .tabItem {
                    Label("Today", systemImage: "sparkles")
                }
                .tag(AppTab.today)

            AffirmationsView()
                .tabItem {
                    Label("Affirmations", systemImage: "text.quote")
                }
                .tag(AppTab.affirmations)

            Eleven11SettingsView()
                .tabItem {
                    Label("Eleven11", systemImage: "moon.stars")
                }
                .tag(AppTab.eleven11)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(AppTab.settings)
        }
        .fullScreenCover(item: $router.sessionPresentation) { presentation in
            Eleven11SessionView(
                texts: texts(for: presentation),
                focusIndex: presentation.focusIndex
            )
        }
        .onChange(of: settingsStore.settings) { _, newValue in
            settingsStore.persist()
            WidgetDataSync.sync(context: modelContext, settings: newValue)
            Task {
                await NotificationScheduler.shared.reschedule(settings: newValue, context: modelContext)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                WidgetDataSync.sync(context: modelContext, settings: settingsStore.settings)
                Task {
                    await NotificationScheduler.shared.reschedule(
                        settings: settingsStore.settings,
                        context: modelContext
                    )
                }
            }
        }
    }

    private func texts(for presentation: SessionPresentation) -> [String] {
        if let session = sessions.first(where: { $0.id == presentation.id }) {
            return session.affirmationTexts
        }
        let pool = WidgetSnapshotStore.load()?.affirmations ?? []
        return AffirmationSelectionService.select(
            count: settingsStore.settings.clampedCount,
            from: pool,
            source: settingsStore.settings.affirmationSource
        ).map(\.text)
    }
}
