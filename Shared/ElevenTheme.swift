import SwiftUI

enum ElevenFont {
    static func affirmation(size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .default)
    }

    static var brand: Font {
        .system(size: 12, weight: .semibold, design: .default)
    }

    static var sectionTitle: Font {
        .system(size: 13, weight: .medium, design: .default)
    }
}

enum ElevenSpacing {
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

enum ElevenRadius {
    static let card: CGFloat = 24
    static let pill: CGFloat = 20
    static let button: CGFloat = 16
}

enum ElevenBrand {
    static let name = "Eleven11"
    static let moment = "11:11"
}
