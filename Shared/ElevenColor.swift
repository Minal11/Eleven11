import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Eleven11 design tokens. Views should use these instead of raw hex values.
enum ElevenColor {
    static let primary = Color(light: 0xC96F8A, dark: 0xE99AAF)
    static let primaryLight = Color(light: 0xF2C6D3, dark: 0x6A3A4A)
    static let background = Color(light: 0xFFF7F9, dark: 0x1A1216)
    static let surface = Color(light: 0xFCE8EE, dark: 0x2C1E24)
    static let accent = Color(light: 0xA84F6A, dark: 0xE8A0B4)
    static let highlight = Color(light: 0xE99AAF, dark: 0xC96F8A)
    static let primaryText = Color(light: 0x3D2932, dark: 0xFFFBFC)
    static let secondaryText = Color(light: 0x80636E, dark: 0xC4A8B2)
    static let softWhite = Color(light: 0xFFFBFC, dark: 0x24181C)
    static let cardShadow = Color(light: 0x3D2932, dark: 0x000000).opacity(0.08)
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
