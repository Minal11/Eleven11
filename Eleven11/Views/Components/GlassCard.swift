import SwiftUI

struct GlassCard<Content: View>: View {
    var padding: CGFloat = ElevenSpacing.lg
    var cornerRadius: CGFloat = ElevenRadius.card
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(ElevenColor.cardSurface.opacity(0.55))
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(ElevenColor.borderSoft.opacity(0.55), lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: ElevenColor.cardShadow, radius: 18, x: 0, y: 8)
    }
}
