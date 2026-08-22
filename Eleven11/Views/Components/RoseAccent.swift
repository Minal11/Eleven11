import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Optional rose photographs. Drop PNGs into the matching imagesets later.
/// The layout already draws a faint petal fallback if the files are missing.
enum RoseAsset {
    static let corner = "RoseCorner"
    static let watermark = "RoseWatermark"
    static let petal = "PetalAccent"

    static func image(_ name: String) -> Image? {
        #if canImport(UIKit)
        guard UIImage(named: name) != nil else { return nil }
        return Image(name)
        #else
        return nil
        #endif
    }
}

struct RoseAccent: View {
    var intensity: Double = 1

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                petalBlob
                    .frame(width: size.width * 0.72, height: size.width * 0.72)
                    .offset(x: size.width * 0.28, y: size.height * 0.42)
                    .opacity(0.22 * intensity)

                if let image = RoseAsset.image(RoseAsset.corner) {
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: size.width * 0.62)
                        .offset(x: size.width * 0.28, y: size.height * 0.38)
                        .opacity(0.28 * intensity)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }

                if let image = RoseAsset.image(RoseAsset.watermark) {
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: size.width * 0.9)
                        .opacity(0.08 * intensity)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .frame(width: size.width, height: size.height)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var petalBlob: some View {
        ZStack {
            Circle()
                .fill(ElevenColor.freshRose.opacity(0.35))
                .offset(x: 18, y: 10)
            Circle()
                .fill(ElevenColor.rose.opacity(0.28))
                .scaleEffect(0.72)
                .offset(x: -24, y: 22)
            Circle()
                .fill(ElevenColor.softBlush.opacity(0.55))
                .scaleEffect(0.5)
                .offset(x: 8, y: -16)
            if let image = RoseAsset.image(RoseAsset.petal) {
                image
                    .resizable()
                    .scaledToFit()
                    .opacity(0.55)
            }
        }
        .blur(radius: 18)
    }
}
