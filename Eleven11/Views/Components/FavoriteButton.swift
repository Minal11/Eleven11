import SwiftUI

struct FavoriteButton: View {
    var isFavorite: Bool
    var showsLabel: Bool = false
    var action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var popped = false

    var body: some View {
        Button(action: toggle) {
            HStack(spacing: 8) {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .font(.system(size: showsLabel ? 16 : 18, weight: .medium))
                    .foregroundStyle(isFavorite ? ElevenColor.primaryRose : ElevenColor.deepRose.opacity(0.7))
                    .symbolRenderingMode(.monochrome)

                if showsLabel {
                    Text(isFavorite ? "Favorited" : "Favorite")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(isFavorite ? ElevenColor.deepRose : ElevenColor.primaryRose)
                }
            }
            .padding(.horizontal, showsLabel ? 18 : 8)
            .padding(.vertical, showsLabel ? 12 : 8)
            .background {
                if showsLabel {
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            Capsule().fill(ElevenColor.cardSurface.opacity(0.45))
                        }
                        .overlay {
                            Capsule().stroke(ElevenColor.borderSoft.opacity(0.6), lineWidth: 1)
                        }
                }
            }
        }
        .buttonStyle(.plain)
        .frame(minWidth: showsLabel ? nil : 44, minHeight: 44)
        .scaleEffect(popped ? 1.12 : 1)
        .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
    }

    private func toggle() {
        action()
        guard !reduceMotion else { return }
        withAnimation(.spring(response: 0.28, dampingFraction: 0.55)) {
            popped = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.72)) {
                popped = false
            }
        }
    }
}
