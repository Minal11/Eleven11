import SwiftUI
import WidgetKit

struct Eleven11Widget: Widget {
    static let kind = "Eleven11Widget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: WidgetTimelineProvider()) { entry in
            Eleven11WidgetEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    ElevenColor.background
                }
        }
        .configurationDisplayName("Eleven11")
        .description("A calm affirmation that changes throughout the day.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}
