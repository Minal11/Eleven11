import SwiftUI

struct SettingsView: View {
    @Environment(SettingsStore.self) private var settingsStore

    var body: some View {
        @Bindable var settingsStore = settingsStore

        NavigationStack {
            Form {
                Section {
                    Picker("Source", selection: $settingsStore.settings.affirmationSource) {
                        ForEach(AffirmationSource.allCases) { source in
                            Text(source.title).tag(source)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(settingsStore.settings.affirmationSource.detail)
                        .font(.footnote)
                        .foregroundStyle(ElevenColor.secondaryText)
                } header: {
                    Text("Affirmation Source")
                } footer: {
                    Text("Today, the Eleven11 widget, and 11:11 notifications all use this same pool.")
                }

                Section("Add the Eleven11 Widget") {
                    VStack(alignment: .leading, spacing: ElevenSpacing.sm) {
                        Text("Eleven11 cannot place a widget on your Home Screen or Lock Screen automatically. iOS keeps that control with you.")
                        Text("To add it:")
                            .fontWeight(.medium)
                            .padding(.top, 4)
                        labeledStep("1", "Touch and hold an empty area on the Home Screen, then tap Edit and Add Widget.")
                        labeledStep("2", "Search for Eleven11.")
                        labeledStep("3", "Choose a Small or Medium Home Screen widget, or a Lock Screen widget, then tap Add Widget.")
                        Text("The widget shows one affirmation and uses WidgetKit to prepare about 24 hours of hourly entries. iOS decides when it actually refreshes, so the change may not land at the exact start of every hour.")
                            .padding(.top, 4)
                    }
                    .font(.subheadline)
                    .foregroundStyle(ElevenColor.primaryText)
                }

                Section("Eleven11") {
                    LabeledContent("11:11 feature") {
                        Text(settingsStore.settings.eleven11Enabled ? "On" : "Off")
                            .foregroundStyle(ElevenColor.secondaryText)
                    }
                    LabeledContent("Appearance") {
                        Text("Follows iPhone Light or Dark Mode")
                            .foregroundStyle(ElevenColor.secondaryText)
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section("About") {
                    LabeledContent("App") {
                        Text(ElevenBrand.name)
                            .foregroundStyle(ElevenColor.secondaryText)
                    }
                    LabeledContent("Version") {
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .foregroundStyle(ElevenColor.secondaryText)
                    }
                    Text("A calm, offline companion for daily affirmations. Phase 1 keeps everything on this iPhone.")
                        .font(.footnote)
                        .foregroundStyle(ElevenColor.secondaryText)
                }
            }
            .scrollContentBackground(.hidden)
            .background {
                ElevenBackground()
                    .ignoresSafeArea()
            }
            .tint(ElevenColor.primaryRose)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }

    private func labeledStep(_ number: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: ElevenSpacing.sm) {
            Text(number)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(ElevenColor.deepRose)
                .frame(width: 18, alignment: .leading)
            Text(text)
        }
    }
}
