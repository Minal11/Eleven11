import SwiftUI

struct Eleven11SessionView: View {
    @Environment(\.dismiss) private var dismiss
    let texts: [String]
    var focusIndex: Int?

    var body: some View {
        NavigationStack {
            ZStack {
                ElevenBackground(style: .moment)

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: ElevenSpacing.xl) {
                            Text(ElevenBrand.moment)
                                .font(ElevenFont.moment)
                                .foregroundStyle(ElevenGradient.rose)
                                .shadow(color: ElevenColor.glow.opacity(0.4), radius: 16)
                                .padding(.top, ElevenSpacing.lg)

                            ForEach(Array(texts.enumerated()), id: \.offset) { index, text in
                                GlassCard {
                                    Text(text)
                                        .font(ElevenFont.affirmation(size: 26))
                                        .foregroundStyle(ElevenColor.primaryText)
                                        .multilineTextAlignment(.center)
                                        .lineSpacing(8)
                                        .frame(maxWidth: .infinity)
                                }
                                .padding(.horizontal, ElevenSpacing.lg)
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
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.medium)
                        .foregroundStyle(ElevenColor.deepRose)
                }
            }
        }
    }
}
