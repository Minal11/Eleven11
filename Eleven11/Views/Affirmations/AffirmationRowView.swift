import SwiftData
import SwiftUI

struct AffirmationRowView: View {
    let affirmation: Affirmation
    let onFavorite: () -> Void

    var body: some View {
        GlassCard(padding: ElevenSpacing.md, cornerRadius: 24) {
            HStack(alignment: .top, spacing: ElevenSpacing.md) {
                VStack(alignment: .leading, spacing: ElevenSpacing.sm) {
                    Text(affirmation.text)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(ElevenColor.primaryText)
                        .lineSpacing(4)

                    SourceBadge(isDefault: affirmation.isDefault)
                }

                Spacer(minLength: 8)

                FavoriteButton(isFavorite: affirmation.isFavorite, action: onFavorite)
            }
        }
    }
}
