import SwiftUI
import UIKit

struct Eleven11SettingsView: View {
    @Environment(SettingsStore.self) private var settingsStore
    @State private var viewModel = Eleven11ViewModel()

    var body: some View {
        @Bindable var settingsStore = settingsStore

        NavigationStack {
            Form {
                Section {
                    momentHeader
                        .listRowInsets(EdgeInsets(top: 12, leading: 0, bottom: 8, trailing: 0))
                        .listRowBackground(Color.clear)
                }

                Section {
                    Toggle("Enable Eleven11", isOn: enableBinding)
                } footer: {
                    Text("Receive a special affirmation moment at 11:11.")
                }

                if viewModel.isDenied {
                    Section {
                        Button("Open iPhone Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                    } footer: {
                        Text("Notifications are turned off for Eleven11. Enable them in iPhone Settings to use 11:11.")
                    }
                }

                Section("Time") {
                    Toggle("11:11 AM", isOn: $settingsStore.settings.eleven11AMEnabled)
                    Toggle("11:11 PM", isOn: $settingsStore.settings.eleven11PMEnabled)
                }

                Section {
                    Stepper(value: $settingsStore.settings.affirmationCount, in: UserSettings.minAffirmationCount...UserSettings.maxAffirmationCount) {
                        Text("\(settingsStore.settings.clampedCount) affirmations")
                    }
                } header: {
                    Text("Number of Affirmations")
                } footer: {
                    Text("Choose how many affirmations to include in each 11:11 session.")
                }

                Section {
                    Picker("Source", selection: $settingsStore.settings.affirmationSource) {
                        ForEach(AffirmationSource.allCases) { source in
                            Text(source.title).tag(source)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Affirmation Source")
                } footer: {
                    Text("This is the same pool used by Today, the widget, and 11:11 notifications.")
                }

                Section {
                    Picker("Style", selection: $settingsStore.settings.notificationMode) {
                        ForEach(NotificationMode.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(settingsStore.settings.notificationMode.detail)
                        .font(.footnote)
                        .foregroundStyle(ElevenColor.secondaryText)
                } header: {
                    Text("Notification Style")
                }

                Section {
                    Toggle("Sound", isOn: $settingsStore.settings.soundEnabled)
                } footer: {
                    Text(settingsStore.settings.soundEnabled ? "Sound On" : "Sound Off")
                }
            }
            .scrollContentBackground(.hidden)
            .background {
                ElevenBackground(style: .moment)
                    .ignoresSafeArea()
            }
            .tint(ElevenColor.primaryRose)
            .navigationTitle("Eleven11")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(.hidden, for: .navigationBar)
            .task {
                await viewModel.refreshStatus()
            }
        }
    }

    private var momentHeader: some View {
        VStack(spacing: 8) {
            Text(ElevenBrand.moment)
                .font(ElevenFont.moment)
                .foregroundStyle(ElevenGradient.rose)
                .shadow(color: ElevenColor.glow.opacity(0.45), radius: 18)
                .frame(maxWidth: .infinity)
            Text("A quiet rose-hour for your affirmations.")
                .font(.subheadline)
                .foregroundStyle(ElevenColor.secondaryText)
        }
        .padding(.vertical, ElevenSpacing.sm)
        .accessibilityElement(children: .combine)
    }

    private var enableBinding: Binding<Bool> {
        Binding(
            get: { settingsStore.settings.eleven11Enabled },
            set: { newValue in
                Task {
                    await viewModel.setEnabled(newValue, settingsStore: settingsStore)
                }
            }
        )
    }
}
