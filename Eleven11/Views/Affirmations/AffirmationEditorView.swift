import SwiftData
import SwiftUI

struct AffirmationEditorView: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let initialText: String
    let onSave: (String) -> Void

    @State private var text: String
    private let maxLength = 280

    init(title: String, initialText: String = "", onSave: @escaping (String) -> Void) {
        self.title = title
        self.initialText = initialText
        self.onSave = onSave
        _text = State(initialValue: initialText)
    }

    private var trimmed: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: ElevenSpacing.md) {
                Text("Write a short, positive affirmation.")
                    .font(.subheadline)
                    .foregroundStyle(ElevenColor.secondaryText)

                TextEditor(text: $text)
                    .font(ElevenFont.affirmation(size: 20))
                    .foregroundStyle(ElevenColor.primaryText)
                    .scrollContentBackground(.hidden)
                    .padding(ElevenSpacing.sm)
                    .frame(minHeight: 180)
                    .background {
                        RoundedRectangle(cornerRadius: ElevenRadius.card, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .overlay {
                                RoundedRectangle(cornerRadius: ElevenRadius.card, style: .continuous)
                                    .fill(ElevenColor.cardSurface.opacity(0.55))
                            }
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: ElevenRadius.card, style: .continuous)
                            .stroke(ElevenColor.borderSoft.opacity(0.55), lineWidth: 1)
                    }
                    .onChange(of: text) { _, newValue in
                        if newValue.count > maxLength {
                            text = String(newValue.prefix(maxLength))
                        }
                    }

                Text("\(trimmed.count)/\(maxLength)")
                    .font(.caption)
                    .foregroundStyle(ElevenColor.secondaryText)

                Spacer()
            }
            .padding(ElevenSpacing.lg)
            .background {
                ElevenBackground()
                    .ignoresSafeArea()
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(trimmed)
                        dismiss()
                    }
                    .disabled(trimmed.isEmpty)
                    .fontWeight(.semibold)
                    .foregroundStyle(ElevenColor.deepRose)
                }
            }
        }
    }
}
