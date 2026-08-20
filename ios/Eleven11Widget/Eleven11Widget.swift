import WidgetKit
import SwiftUI

struct WidgetEntry: TimelineEntry {
  let date: Date
  let text: String
}

struct SnapshotFile: Codable {
  let placeholder: String
  let entries: [SnapshotEntry]
}

struct SnapshotEntry: Codable {
  let date: String
  let text: String
}

enum WidgetSnapshotStore {
  static let appGroup = "group.com.eleven11.app"
  static let placeholder = "I trust that beautiful things are unfolding for me."

  static func load() -> SnapshotFile? {
    let base = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)
    guard let url = base?.appendingPathComponent("WidgetSnapshot.json"),
          let data = try? Data(contentsOf: url)
    else { return nil }
    return try? JSONDecoder().decode(SnapshotFile.self, from: data)
  }

  static func parseDate(_ value: String) -> Date? {
    let fractional = ISO8601DateFormatter()
    fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    if let date = fractional.date(from: value) { return date }
    return ISO8601DateFormatter().date(from: value)
  }
}

struct Provider: TimelineProvider {
  func placeholder(in context: Context) -> WidgetEntry {
    WidgetEntry(date: Date(), text: WidgetSnapshotStore.placeholder)
  }

  func getSnapshot(in context: Context, completion: @escaping (WidgetEntry) -> Void) {
    completion(entry(for: Date()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<WidgetEntry>) -> Void) {
    let snapshot = WidgetSnapshotStore.load()
    var entries: [WidgetEntry] = []
    if let snapshot {
      for item in snapshot.entries.prefix(24) {
        let date = WidgetSnapshotStore.parseDate(item.date) ?? Date()
        entries.append(WidgetEntry(date: date, text: item.text))
      }
    }
    if entries.isEmpty {
      let hour = Calendar.current.dateInterval(of: .hour, for: Date())?.start ?? Date()
      for offset in 0..<24 {
        if let date = Calendar.current.date(byAdding: .hour, value: offset, to: hour) {
          entries.append(WidgetEntry(date: date, text: WidgetSnapshotStore.placeholder))
        }
      }
    }
    let refresh = entries.last?.date.addingTimeInterval(60 * 60) ?? Date().addingTimeInterval(24 * 60 * 60)
    completion(Timeline(entries: entries, policy: .after(refresh)))
  }

  private func entry(for date: Date) -> WidgetEntry {
    let snapshot = WidgetSnapshotStore.load()
    if let snapshot {
      let match = snapshot.entries.min { lhs, rhs in
        let left = abs((WidgetSnapshotStore.parseDate(lhs.date) ?? date).timeIntervalSince(date))
        let right = abs((WidgetSnapshotStore.parseDate(rhs.date) ?? date).timeIntervalSince(date))
        return left < right
      }
      return WidgetEntry(date: date, text: match?.text ?? snapshot.placeholder)
    }
    return WidgetEntry(date: date, text: WidgetSnapshotStore.placeholder)
  }
}

struct Eleven11WidgetEntryView: View {
  @Environment(\.widgetFamily) private var family
  var entry: Provider.Entry

  var body: some View {
    switch family {
    case .systemSmall:
      widgetStack(size: 14, lines: 5)
    case .systemMedium:
      widgetStack(size: 18, lines: 4)
    case .accessoryCircular:
      ZStack {
        AccessoryWidgetBackground()
        Text("11:11").font(.system(size: 16, weight: .semibold))
      }
      .widgetURL(URL(string: "eleven11://today"))
    case .accessoryRectangular:
      VStack(alignment: .leading, spacing: 2) {
        Text("11:11").font(.system(size: 11, weight: .semibold))
        Text(entry.text).font(.system(size: 13)).lineLimit(2)
      }
      .widgetURL(URL(string: "eleven11://today"))
    case .accessoryInline:
      Text("11:11  \(entry.text)")
    default:
      widgetStack(size: 16, lines: 4)
    }
  }

  private func widgetStack(size: CGFloat, lines: Int) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("11:11")
        .font(.system(size: 11, weight: .semibold))
        .tracking(3)
        .foregroundStyle(Color(red: 0.50, green: 0.39, blue: 0.43))
      Spacer(minLength: 0)
      Text(entry.text)
        .font(.system(size: size))
        .foregroundStyle(Color(red: 0.24, green: 0.16, blue: 0.20))
        .lineLimit(lines)
        .minimumScaleFactor(0.8)
      Spacer(minLength: 0)
      Text("ELEVEN11")
        .font(.system(size: 9, weight: .semibold))
        .tracking(1.6)
        .foregroundStyle(Color(red: 0.50, green: 0.39, blue: 0.43))
    }
    .widgetURL(URL(string: "eleven11://today"))
  }
}

@main
struct Eleven11Widget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "Eleven11Widget", provider: Provider()) { entry in
      Eleven11WidgetEntryView(entry: entry)
        .containerBackground(for: .widget) {
          Color(red: 1.0, green: 0.969, blue: 0.976)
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
