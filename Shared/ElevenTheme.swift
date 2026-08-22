import SwiftUI

enum ElevenFont {
    static func affirmation(size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .serif)
    }

    static var hero: Font {
        .system(size: 34, weight: .regular, design: .serif)
    }

    static var screenTitle: Font {
        .system(size: 34, weight: .regular, design: .serif)
    }

    static var brand: Font {
        .system(size: 13, weight: .semibold, design: .serif)
    }

    static var moment: Font {
        .system(size: 48, weight: .light, design: .serif)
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
    static let card: CGFloat = 28
    static let pill: CGFloat = 20
    static let button: CGFloat = 16
}

enum ElevenBrand {
    static let name = "Eleven11"
    static let moment = "11:11"
}
