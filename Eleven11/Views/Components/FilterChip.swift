import SwiftUI

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isSelected ? ElevenColor.softWhite : ElevenColor.secondaryText)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? ElevenColor.primary : ElevenColor.surface)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
