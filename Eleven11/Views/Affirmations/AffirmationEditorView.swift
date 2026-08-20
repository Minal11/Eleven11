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
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(ElevenColor.primaryText)
                    .scrollContentBackground(.hidden)
                    .padding(ElevenSpacing.sm)
                    .frame(minHeight: 180)
                    .background(ElevenColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: ElevenRadius.card, style: .continuous))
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
            .background(ElevenColor.background.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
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
                }
            }
        }
    }
}
