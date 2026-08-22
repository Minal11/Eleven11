import SwiftUI

enum ElevenBackgroundStyle {
    case standard
    case immersive
    case moment
}

/// Soft rose canvas used behind every screen. Motion is optional and Reduce Motion-aware.
struct ElevenBackground: View {
    var style: ElevenBackgroundStyle = .standard

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @State private var glowShift = false

    var body: some View {
        ZStack {
            gradient
                .ignoresSafeArea()

            glow(color: ElevenColor.warmCream.opacity(colorScheme == .dark ? 0.18 : 0.55),
                 size: 340,
                 xFactor: glowShift ? -0.18 : -0.28,
                 yFactor: glowShift ? -0.22 : -0.32)

            glow(color: ElevenColor.freshRose.opacity(colorScheme == .dark ? 0.16 : 0.22),
                 size: 280,
                 xFactor: glowShift ? 0.32 : 0.22,
                 yFactor: glowShift ? 0.08 : 0.18)

            glow(color: ElevenColor.rose.opacity(style == .moment ? 0.28 : 0.14),
                 size: style == .immersive ? 360 : 260,
                 xFactor: glowShift ? 0.04 : -0.06,
                 yFactor: glowShift ? 0.42 : 0.34)

            RoseAccent(intensity: style == .standard ? 0.7 : 1)
        }
        .ignoresSafeArea()
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 16).repeatForever(autoreverses: true)) {
                glowShift = true
            }
        }
    }

    private var gradient: LinearGradient {
        switch style {
        case .standard:
            ElevenGradient.canvas
        case .immersive, .moment:
            ElevenGradient.immersive
        }
    }

    private func glow(color: Color, size: CGFloat, xFactor: CGFloat, yFactor: CGFloat) -> some View {
        GeometryReader { proxy in
            RadialGradient(
                colors: [color, color.opacity(0.001)],
                center: .center,
                startRadius: 10,
                endRadius: size / 2
            )
            .frame(width: size, height: size)
            .position(
                x: proxy.size.width * (0.5 + xFactor),
                y: proxy.size.height * (0.5 + yFactor)
            )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
