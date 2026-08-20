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
                ElevenColor.background.ignoresSafeArea()

                if let current = displayed {
                    affirmationLayout(current)
                } else {
                    emptyState
                }
            }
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
                .foregroundStyle(ElevenColor.secondaryText)
                .padding(.top, ElevenSpacing.lg)

            Spacer()

            Text(current.text)
                .font(.system(size: 32, weight: .light))
                .foregroundStyle(ElevenColor.primaryText)
                .multilineTextAlignment(.center)
                .lineSpacing(8)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, ElevenSpacing.xl)

            SourceBadge(isDefault: current.isDefault)
                .padding(.top, ElevenSpacing.lg)

            if isShowingMineFallback {
                Text("Your collection is empty, so a default affirmation is shown.")
                    .font(.footnote)
                    .foregroundStyle(ElevenColor.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, ElevenSpacing.xl)
                    .padding(.top, ElevenSpacing.sm)
            }

            Spacer()

            HStack(spacing: ElevenSpacing.lg) {
                Button {
                    viewModel.toggleFavorite(context: modelContext, settings: settingsStore.settings)
                } label: {
                    Label(
                        current.isFavorite ? "Favorited" : "Favorite",
                        systemImage: current.isFavorite ? "heart.fill" : "heart"
                    )
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(current.isFavorite ? ElevenColor.accent : ElevenColor.primary)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(ElevenColor.surface)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(current.isFavorite ? "Remove from favorites" : "Add to favorites")

                Button {
                    viewModel.next(affirmations: affirmations, settingsStore: settingsStore)
                    settingsStore.persist()
                } label: {
                    Label("Next", systemImage: "arrow.right")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(ElevenColor.softWhite)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 12)
                        .background(ElevenColor.primary)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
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
                .foregroundStyle(ElevenColor.secondaryText)

            Text("Add an affirmation to begin.")
                .font(.system(size: 22, weight: .light))
                .foregroundStyle(ElevenColor.primaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, ElevenSpacing.xl)

            Button("Add Affirmation") {
                router.selectedTab = .affirmations
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(ElevenColor.softWhite)
            .padding(.horizontal, 22)
            .padding(.vertical, 12)
            .background(ElevenColor.primary)
            .clipShape(Capsule())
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
