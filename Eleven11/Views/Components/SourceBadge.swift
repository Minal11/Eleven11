import SwiftUI

struct SourceBadge: View {
    let isDefault: Bool

    var body: some View {
        Text(isDefault ? "Default" : "My Affirmation")
            .font(.system(size: 12, weight: .medium))
            .tracking(0.4)
            .foregroundStyle(ElevenColor.deepRose)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background {
                Capsule()
                    .fill(ElevenColor.paleBlush.opacity(0.7))
            }
            .overlay {
                Capsule()
                    .stroke(ElevenColor.borderSoft.opacity(0.55), lineWidth: 1)
            }
    }
}
