import SwiftData
import SwiftUI

struct AffirmationRowView: View {
    let affirmation: Affirmation
    let onFavorite: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: ElevenSpacing.md) {
            VStack(alignment: .leading, spacing: ElevenSpacing.sm) {
                Text(affirmation.text)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(ElevenColor.primaryText)
                    .lineSpacing(4)

                SourceBadge(isDefault: affirmation.isDefault)
            }

            Spacer(minLength: 8)

            Button(action: onFavorite) {
                Image(systemName: affirmation.isFavorite ? "heart.fill" : "heart")
                    .font(.system(size: 18))
                    .foregroundStyle(affirmation.isFavorite ? ElevenColor.accent : ElevenColor.secondaryText)
                    .padding(8)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(affirmation.isFavorite ? "Remove from favorites" : "Add to favorites")
        }
        .padding(ElevenSpacing.md)
        .background(ElevenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
