import SwiftUI

struct SourceBadge: View {
    let isDefault: Bool

    var body: some View {
        Text(isDefault ? "Default" : "My Affirmation")
            .font(.system(size: 12, weight: .medium))
            .tracking(0.4)
            .foregroundStyle(ElevenColor.secondaryText)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(ElevenColor.surface)
            .clipShape(Capsule())
    }
}
