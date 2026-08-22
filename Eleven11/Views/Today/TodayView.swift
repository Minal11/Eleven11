import SwiftData
import SwiftUI

struct TodayView: View {
    @Query(sort: \Affirmation.createdAt) private var affirmations: [Affirmation]
    @Environment(\.modelContext) private var modelContext
    @Environment(SettingsStore.self) private var settingsStore
    @Environment(DeepLinkRouter.self) private var router
    @State private var viewModel = TodayViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                ElevenBackground(style: .immersive)

                if let current = displayed {
                    affirmationLayout(current)
                } else {
                    emptyState
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear(perform: refresh)
        .onChange(of: affirmations.map(\.id)) { _, _ in refresh() }
        .onChange(of: settingsStore.settings.affirmationSource) { _, _ in refresh() }
    }

    private func affirmationLayout(_ current: Affirmation) -> some View {
        VStack(spacing: 0) {
            Text(ElevenBrand.moment)
                .font(ElevenFont.brand)
                .tracking(8)
                .foregroundStyle(ElevenColor.deepRose)
                .shadow(color: ElevenColor.glow.opacity(0.28), radius: 12)
                .padding(.top, ElevenSpacing.lg)

            Spacer()

            GlassCard(padding: ElevenSpacing.xl) {
                VStack(spacing: ElevenSpacing.lg) {
                    Text(current.text)
                        .font(ElevenFont.hero)
                        .foregroundStyle(ElevenColor.primaryText)
                        .multilineTextAlignment(.center)
                        .lineSpacing(8)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)

                    SourceBadge(isDefault: current.isDefault)

                    if isShowingMineFallback {
                        Text("Your collection is empty, so a default affirmation is shown.")
                            .font(.footnote)
                            .foregroundStyle(ElevenColor.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                }
            }
            .padding(.horizontal, ElevenSpacing.lg)

            Spacer()

            HStack(spacing: ElevenSpacing.lg) {
                FavoriteButton(isFavorite: current.isFavorite, showsLabel: true) {
                    viewModel.toggleFavorite(context: modelContext, settings: settingsStore.settings)
                }

                ElevenRoseButton(title: "Next", systemImage: "arrow.right") {
                    viewModel.next(affirmations: affirmations, settingsStore: settingsStore)
                    settingsStore.persist()
                }
                .accessibilityHint("Show another affirmation")
            }
            .padding(.bottom, ElevenSpacing.xl)
        }
        .contentShape(Rectangle())
        .gesture(swipeGesture)
    }

    private var emptyState: some View {
        VStack(spacing: ElevenSpacing.md) {
            Text(ElevenBrand.moment)
                .font(ElevenFont.brand)
                .tracking(8)
                .foregroundStyle(ElevenColor.deepRose)

            Text("Add an affirmation to begin.")
                .font(ElevenFont.affirmation(size: 22))
                .foregroundStyle(ElevenColor.primaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, ElevenSpacing.xl)

            ElevenRoseButton(title: "Add Affirmation") {
                router.selectedTab = .affirmations
            }
        }
    }

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 40)
            .onEnded { value in
                if value.translation.width < -40 {
                    viewModel.next(affirmations: affirmations, settingsStore: settingsStore)
                    settingsStore.persist()
                } else if value.translation.width > 40 {
                    viewModel.previous(affirmations: affirmations, settingsStore: settingsStore)
                    settingsStore.persist()
                }
            }
    }

    private var displayed: Affirmation? {
        guard let id = viewModel.current?.id else { return nil }
        return affirmations.first(where: { $0.id == id }) ?? viewModel.current
    }

    private var isShowingMineFallback: Bool {
        settingsStore.settings.affirmationSource == .mine
            && !affirmations.contains(where: { !$0.isDefault })
            && viewModel.current?.isDefault == true
    }

    private func refresh() {
        viewModel.update(affirmations: affirmations, settingsStore: settingsStore)
        settingsStore.persist()
    }
}
