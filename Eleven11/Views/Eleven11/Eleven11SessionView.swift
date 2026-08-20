import SwiftUI

struct Eleven11SessionView: View {
    @Environment(\.dismiss) private var dismiss
    let texts: [String]
    var focusIndex: Int?

    var body: some View {
        NavigationStack {
            ZStack {
                ElevenColor.background.ignoresSafeArea()

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: ElevenSpacing.xxl) {
                            Text(ElevenBrand.moment)
                                .font(ElevenFont.brand)
                                .tracking(8)
                                .foregroundStyle(ElevenColor.secondaryText)
                                .padding(.top, ElevenSpacing.lg)

                            ForEach(Array(texts.enumerated()), id: \.offset) { index, text in
                                Text(text)
                                    .font(.system(size: 28, weight: .light))
                                    .foregroundStyle(ElevenColor.primaryText)
                                    .multilineTextAlignment(.center)
                                    .lineSpacing(8)
                                    .padding(.horizontal, ElevenSpacing.xl)
                                    .id(index)
                            }
                        }
                        .padding(.bottom, ElevenSpacing.xxl)
                        .frame(maxWidth: .infinity)
                    }
                    .onAppear {
                        if let focusIndex, texts.indices.contains(focusIndex) {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                withAnimation(.easeInOut(duration: 0.6)) {
                                    proxy.scrollTo(focusIndex, anchor: .center)
                                }
                            }
                        }
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.medium)
                }
            }
        }
    }
}
