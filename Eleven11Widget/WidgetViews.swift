import SwiftUI
import WidgetKit

struct Eleven11WidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: AffirmationEntry

    var body: some View {
        switch family {
        case .systemSmall:
            smallLayout
        case .systemMedium:
            mediumLayout
        case .accessoryCircular:
            circularLayout
        case .accessoryRectangular:
            rectangularLayout
        case .accessoryInline:
            Text("\(ElevenBrand.moment)  \(entry.text)")
        default:
            mediumLayout
        }
    }

    private var smallLayout: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(ElevenBrand.moment)
                .font(.system(size: 12, weight: .semibold, design: .serif))
                .tracking(3)
                .foregroundStyle(ElevenColor.deepRose)

            Spacer(minLength: 0)

            Text(entry.text)
                .font(.system(size: 14, weight: .regular, design: .serif))
                .foregroundStyle(ElevenColor.primaryText)
                .lineSpacing(2)
                .lineLimit(5)
                .minimumScaleFactor(0.8)

            Spacer(minLength: 0)

            Text(ElevenBrand.name.uppercased())
                .font(.system(size: 9, weight: .semibold))
                .tracking(1.6)
                .foregroundStyle(ElevenColor.secondaryText)
        }
        .padding(4)
        .widgetURL(URL(string: "eleven11://today"))
    }

    private var mediumLayout: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(ElevenBrand.moment)
                .font(.system(size: 13, weight: .semibold, design: .serif))
                .tracking(4)
                .foregroundStyle(ElevenColor.deepRose)

            Spacer(minLength: 0)

            Text(entry.text)
                .font(.system(size: 18, weight: .regular, design: .serif))
                .foregroundStyle(ElevenColor.primaryText)
                .lineSpacing(4)
                .lineLimit(4)
                .minimumScaleFactor(0.75)

            Spacer(minLength: 0)

            Text(ElevenBrand.name.uppercased())
                .font(.system(size: 10, weight: .semibold))
                .tracking(2)
                .foregroundStyle(ElevenColor.secondaryText)
        }
        .padding(.vertical, 2)
        .widgetURL(URL(string: "eleven11://today"))
    }

    private var circularLayout: some View {
        ZStack {
            AccessoryWidgetBackground()
            Text(ElevenBrand.moment)
                .font(.system(size: 16, weight: .semibold, design: .serif))
                .foregroundStyle(ElevenColor.deepRose)
                .minimumScaleFactor(0.7)
        }
        .widgetURL(URL(string: "eleven11://today"))
    }

    private var rectangularLayout: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(ElevenBrand.moment)
                .font(.system(size: 11, weight: .semibold, design: .serif))
                .foregroundStyle(ElevenColor.deepRose)
                .widgetAccentable()
            Text(entry.text)
                .font(.system(size: 13, weight: .regular))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .widgetURL(URL(string: "eleven11://today"))
    }
}

#Preview(as: .systemSmall) {
    Eleven11Widget()
} timeline: {
    AffirmationEntry(date: .now, text: AffirmationDTO.placeholder.text, isDefault: true)
}

#Preview(as: .systemMedium) {
    Eleven11Widget()
} timeline: {
    AffirmationEntry(date: .now, text: AffirmationDTO.placeholder.text, isDefault: true)
}
