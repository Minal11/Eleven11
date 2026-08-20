import SwiftData
import SwiftUI

struct AffirmationsView: View {
    @Query(sort: \Affirmation.createdAt) private var affirmations: [Affirmation]
    @Environment(\.modelContext) private var modelContext
    @Environment(SettingsStore.self) private var settingsStore
    @State private var viewModel = AffirmationsViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                ElevenColor.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    filterRow
                        .padding(.horizontal, ElevenSpacing.md)
                        .padding(.top, ElevenSpacing.sm)
                        .padding(.bottom, ElevenSpacing.md)

                    if viewModel.visible(from: affirmations).isEmpty {
                        emptyState
                    } else {
                        list
                    }
                }
            }
            .navigationTitle("Affirmations")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.editor = .add
                    } label: {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                    .accessibilityLabel("Add Affirmation")
                }
            }
            .sheet(item: $viewModel.editor) { destination in
                switch destination {
                case .add:
                    AffirmationEditorView(title: "Add Affirmation") { text in
                        viewModel.add(text: text, context: modelContext, settings: settingsStore.settings)
                    }
                case .edit(let affirmation):
                    AffirmationEditorView(title: "Edit Affirmation", initialText: affirmation.text) { text in
                        viewModel.update(affirmation, text: text, context: modelContext, settings: settingsStore.settings)
                    }
                }
            }
        }
    }

    private var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: ElevenSpacing.sm) {
                ForEach(AffirmationFilter.allCases) { filter in
                    FilterChip(
                        title: filter.title,
                        isSelected: viewModel.filter == filter
                    ) {
                        viewModel.filter = filter
                    }
                }
            }
        }
    }

    private var list: some View {
        List {
            ForEach(viewModel.visible(from: affirmations)) { affirmation in
                AffirmationRowView(affirmation: affirmation) {
                    viewModel.toggleFavorite(
                        affirmation,
                        context: modelContext,
                        settings: settingsStore.settings
                    )
                }
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .contentShape(Rectangle())
                .onTapGesture {
                    if !affirmation.isDefault {
                        viewModel.editor = .edit(affirmation)
                    }
                }
                .contextMenu {
                    if !affirmation.isDefault {
                        Button("Edit") { viewModel.editor = .edit(affirmation) }
                        Button("Delete", role: .destructive) {
                            viewModel.delete(
                                affirmation,
                                context: modelContext,
                                settings: settingsStore.settings
                            )
                        }
                    }
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    if !affirmation.isDefault {
                        Button(role: .destructive) {
                            viewModel.delete(
                                affirmation,
                                context: modelContext,
                                settings: settingsStore.settings
                            )
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private var emptyState: some View {
        VStack(spacing: ElevenSpacing.md) {
            Spacer()
            Text(emptyTitle)
                .font(.system(size: 22, weight: .light))
                .foregroundStyle(ElevenColor.primaryText)
                .multilineTextAlignment(.center)
            Text(emptyMessage)
                .font(.subheadline)
                .foregroundStyle(ElevenColor.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, ElevenSpacing.xl)
            if viewModel.filter == .mine || viewModel.filter == .all {
                Button("Add Affirmation") { viewModel.editor = .add }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(ElevenColor.softWhite)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 12)
                    .background(ElevenColor.primary)
                    .clipShape(Capsule())
                    .padding(.top, ElevenSpacing.sm)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var emptyTitle: String {
        switch viewModel.filter {
        case .mine: return "No personal affirmations yet"
        case .favorites: return "No favorites yet"
        case .defaults: return "No default affirmations"
        case .all: return "No affirmations"
        }
    }

    private var emptyMessage: String {
        switch viewModel.filter {
        case .mine: return "Add your own words. Default affirmations stay read-only."
        case .favorites: return "Tap the heart on any affirmation to save it here."
        case .defaults: return "Default affirmations will appear after Eleven11 finishes setup."
        case .all: return "Add an affirmation to start your collection."
        }
    }
}
