import SwiftUI

struct AffirmationCard: View {
    let text: String
    var isDefault: Bool = true
    var showsSource: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: ElevenSpacing.md) {
            Text(text)
                .font(ElevenFont.affirmation(size: 22))
                .foregroundStyle(ElevenColor.primaryText)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)

            if showsSource {
                SourceBadge(isDefault: isDefault)
            }
        }
        .padding(ElevenSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ElevenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: ElevenRadius.card, style: .continuous))
        .shadow(color: ElevenColor.cardShadow, radius: 12, x: 0, y: 6)
    }
}
