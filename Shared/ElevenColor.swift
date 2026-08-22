import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Eleven11 design tokens. Views should use these instead of raw hex values.
enum ElevenColor {
    // MARK: Palette

    static let freshRose = Color(light: 0xE66F91, dark: 0xE88BA6)
    static let rose = Color(light: 0xD85D83, dark: 0xE07A9A)
    static let dustyRose = Color(light: 0xC96F8A, dark: 0xC98A9C)
    static let softBlush = Color(light: 0xF7C9D7, dark: 0x6A3A4A)
    static let paleBlush = Color(light: 0xFBE5EC, dark: 0x3A222C)
    static let warmCream = Color(light: 0xFFF8F6, dark: 0x2A1620)
    static let roseWhite = Color(light: 0xFFF4F7, dark: 0x24151C)
    static let deepRose = Color(light: 0xA83F64, dark: 0xE8A0B4)
    static let deepPlum = Color(light: 0x4A2433, dark: 0x1C1016)
    static let mutedMauve = Color(light: 0x80636E, dark: 0xC4A8B2)

    // MARK: Semantic

    static let backgroundTop = Color(light: 0xFFF8F6, dark: 0x2A1620)
    static let backgroundMiddle = Color(light: 0xFBE5EC, dark: 0x351C28)
    static let backgroundBottom = Color(light: 0xF2B7C8, dark: 0x1C1016)
    static let cardSurface = Color(light: 0xFFF4F7, dark: 0x3A222C)
    static let primaryRose = freshRose
    static let primaryText = Color(light: 0x4A2433, dark: 0xFFF4F7)
    static let secondaryText = mutedMauve
    static let borderSoft = Color(light: 0xFFFFFF, dark: 0xE8A0B4)
    static let highlight = Color(light: 0xF7C9D7, dark: 0xE66F91)
    static let glow = Color(light: 0xE66F91, dark: 0xE88BA6)
    static let cardShadow = Color(light: 0x4A2433, dark: 0x000000).opacity(0.10)

    // MARK: Compatibility aliases

    static let primary = primaryRose
    static let primaryLight = paleBlush
    static let background = backgroundTop
    static let surface = cardSurface
    static let accent = deepRose
    static let softWhite = roseWhite
}

enum ElevenGradient {
    static var canvas: LinearGradient {
        LinearGradient(
            colors: [
                ElevenColor.backgroundTop,
                ElevenColor.backgroundMiddle,
                ElevenColor.backgroundBottom
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static var immersive: LinearGradient {
        LinearGradient(
            colors: [
                ElevenColor.warmCream,
                ElevenColor.paleBlush,
                ElevenColor.softBlush,
                ElevenColor.freshRose.opacity(0.55)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static var widget: LinearGradient {
        LinearGradient(
            colors: [
                ElevenColor.roseWhite,
                ElevenColor.paleBlush,
                ElevenColor.softBlush
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var rose: LinearGradient {
        LinearGradient(
            colors: [ElevenColor.freshRose, ElevenColor.rose, ElevenColor.deepRose],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

extension Color {
    init(hex: UInt, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }

    init(light: UInt, dark: UInt) {
        #if canImport(UIKit)
        self.init(
            uiColor: UIColor { traits in
                let hex = traits.userInterfaceStyle == .dark ? dark : light
                return UIColor(
                    red: CGFloat((hex >> 16) & 0xFF) / 255,
                    green: CGFloat((hex >> 8) & 0xFF) / 255,
                    blue: CGFloat(hex & 0xFF) / 255,
                    alpha: 1
                )
            }
        )
        #else
        self.init(hex: light)
        #endif
    }
}
