import SwiftUI

struct FloatingAddButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(ElevenColor.primaryRose)
                .frame(width: 44, height: 44)
                .background {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            Circle().fill(ElevenColor.roseWhite.opacity(0.55))
                        }
                        .overlay {
                            Circle().stroke(ElevenColor.borderSoft.opacity(0.7), lineWidth: 1)
                        }
                }
                .shadow(color: ElevenColor.cardShadow, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add Affirmation")
    }
}

struct ElevenRoseButton: View {
    let title: String
    var systemImage: String? = nil
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 22)
            .padding(.vertical, 12)
            .background(ElevenGradient.rose, in: Capsule())
            .shadow(color: ElevenColor.freshRose.opacity(0.28), radius: 10, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .frame(minHeight: 44)
    }
}
