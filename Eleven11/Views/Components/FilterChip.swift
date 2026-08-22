import SwiftUI

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isSelected ? Color.white : ElevenColor.deepRose)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background {
                    if isSelected {
                        Capsule().fill(ElevenGradient.rose)
                    } else {
                        Capsule().fill(ElevenColor.paleBlush.opacity(0.72))
                    }
                }
                .overlay {
                    Capsule()
                        .stroke(isSelected ? Color.white.opacity(0.25) : ElevenColor.borderSoft.opacity(0.7), lineWidth: 1)
                }
                .shadow(color: isSelected ? ElevenColor.freshRose.opacity(0.22) : .clear, radius: 8, y: 3)
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.22), value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
