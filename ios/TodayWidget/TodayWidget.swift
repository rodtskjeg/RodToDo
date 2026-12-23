import SwiftUI
import WidgetKit

/// Must match `appGroup` in lib/app_config.dart and both entitlement files.
private let appGroup = "group.io.github.rodtskjeg.rodtodo"

/// What the app sends, see lib/data/home_widget_updater.dart.
struct Payload: Decodable {
  struct Item: Decodable {
    let title: String
    /// Like 2026-12-23, so days compare correctly as text.
    let day: String
    /// Minutes after midnight.
    let time: Int?
  }

  let title: String
  let empty: String
  let tasks: [Item]

  static func load() -> Payload? {
    guard let text = UserDefaults(suiteName: appGroup)?.string(forKey: "today")
    else { return nil }
    return try? JSONDecoder().decode(Payload.self, from: Data(text.utf8))
  }
}

struct TodayEntry: TimelineEntry {
  let date: Date
  let payload: Payload?

  var today: String {
    let format = DateFormatter()
    format.calendar = Calendar(identifier: .gregorian)
    format.locale = Locale(identifier: "en_US_POSIX")
    format.dateFormat = "yyyy-MM-dd"
    return format.string(from: date)
  }

  var tasks: [Payload.Item] {
    (payload?.tasks ?? []).filter { $0.day <= today }
  }
}

struct Provider: TimelineProvider {
  func placeholder(in context: Context) -> TodayEntry {
    TodayEntry(date: Date(), payload: nil)
  }

  func getSnapshot(in context: Context, completion: @escaping (TodayEntry) -> Void) {
    completion(TodayEntry(date: Date(), payload: Payload.load()))
  }

  /// One entry for now and one per midnight, so the day changes without the app.
  func getTimeline(in context: Context, completion: @escaping (Timeline<TodayEntry>) -> Void) {
    let payload = Payload.load()
    let start = Calendar.current.startOfDay(for: Date())
    let dates = [Date()] + (1...6).compactMap {
      Calendar.current.date(byAdding: .day, value: $0, to: start)
    }
    completion(
      Timeline(entries: dates.map { TodayEntry(date: $0, payload: payload) }, policy: .atEnd))
  }
}

struct TodayView: View {
  let entry: TodayEntry
  @Environment(\.widgetFamily) private var family
  @Environment(\.colorScheme) private var scheme

  // The same values as in rod_colors.dart.
  private var accent: Color { scheme == .dark ? Color(rgb: 0x7FD6B5) : Color(rgb: 0x2F5BEA) }
  private var danger: Color { scheme == .dark ? Color(rgb: 0xFF9A8B) : Color(rgb: 0xB42318) }
  private var background: Color { scheme == .dark ? Color(rgb: 0x1E222A) : Color(rgb: 0xEEF2F7) }

  private func time(_ minutes: Int) -> String {
    let date = Calendar.current.date(
      bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: entry.date)
    return date.map { DateFormatter.localizedString(from: $0, dateStyle: .none, timeStyle: .short) }
      ?? ""
  }

  private var content: some View {
    let tasks = entry.tasks
    let name = entry.payload?.title ?? Texts.name
    return VStack(alignment: .leading, spacing: 6) {
      Text(tasks.isEmpty ? name : "\(name) · \(tasks.count)")
        .font(.headline)
        .foregroundColor(accent)
      if tasks.isEmpty {
        Text(entry.payload?.empty ?? Texts.description)
          .font(.subheadline)
          .foregroundColor(.secondary)
      }
      ForEach(Array(tasks.prefix(family == .systemLarge ? 11 : 4).enumerated()), id: \.offset) {
        _, task in
        HStack(spacing: 6) {
          Text(task.title).font(.subheadline).lineLimit(1)
          Spacer(minLength: 0)
          if task.day < entry.today {
            Image(systemName: "exclamationmark.circle.fill")
              .font(.caption)
              .foregroundColor(danger)
              .accessibilityLabel(Texts.overdue)
          } else if let minutes = task.time {
            Text(time(minutes)).font(.caption).foregroundColor(.secondary)
          }
        }
      }
      Spacer(minLength: 0)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
  }

  var body: some View {
    if #available(iOS 17.0, *) {
      content.containerBackground(background, for: .widget)
    } else {
      content.padding().background(background)
    }
  }
}

extension Color {
  fileprivate init(rgb: Int) {
    self.init(
      red: Double(rgb >> 16 & 0xFF) / 255,
      green: Double(rgb >> 8 & 0xFF) / 255,
      blue: Double(rgb & 0xFF) / 255)
  }
}

/// Shown in the widget gallery, and before the app has been opened once.
private enum Texts {
  private static let language = Bundle.preferredLocalizations(
    from: ["en", "de", "ru"], forPreferences: Locale.preferredLanguages
  ).first

  static var name: String {
    switch language {
    case "de": return "Heute"
    case "ru": return "Сегодня"
    default: return "Today"
    }
  }

  static var overdue: String {
    switch language {
    case "de": return "Überfällig"
    case "ru": return "Просрочено"
    default: return "Overdue"
    }
  }

  static var description: String {
    switch language {
    case "de": return "Deine Aufgaben für heute"
    case "ru": return "Ваши задачи на сегодня"
    default: return "Your tasks for today"
    }
  }
}

@main
struct TodayWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "TodayWidget", provider: Provider()) { entry in
      TodayView(entry: entry)
    }
    .configurationDisplayName(Texts.name)
    .description(Texts.description)
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
  }
}
