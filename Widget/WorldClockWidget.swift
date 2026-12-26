import SwiftUI
import WidgetKit

extension WorldClockSnapshotData: TimelineEntry {
    fileprivate init(at date: Date, using prefs: ClockPreferences) {
        self.init(date: date, cities: prefs.resolvedCities, timeFormat: prefs.timeFormat, theme: prefs.theme)
    }

    // Reuse the resolved, filtered city array across the entire timeline.
    fileprivate init(at date: Date, copying entry: Self) {
        self.date = date
        cities = entry.cities
        timeFormat = entry.timeFormat
        theme = entry.theme
        localTimeZone = entry.localTimeZone
    }
}

struct WorldClockTimelineProvider: TimelineProvider {
    typealias Entry = WorldClockSnapshotData

    func placeholder(in context: Context) -> Entry {
        Entry(at: .now, using: SharedClockStore.load())
    }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let prefs = SharedClockStore.load()
        let snapshot = Entry(at: .now, using: prefs)
        let dates = ClockFormatting.buildMinuteAlignedDates(from: snapshot.date)
        let entries = dates.map { Entry(at: $0, copying: snapshot) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct WorldClockWidgetEntryView: View {
    let entry: WorldClockSnapshotData

    @Environment(\.widgetFamily) private var family

    var body: some View {
        WorldClockWidgetView(data: entry, family: family)
            .widgetURL(URL(string: "tuiworldclock://open"))
            .containerBackground(for: .widget) {
                entry.theme.palette.bg
                    .ignoresSafeArea()
            }
    }
}

struct WorldClockWidget: Widget {
    static let kind = "dev.tuiworldclock.widget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: WorldClockTimelineProvider()) { entry in
            WorldClockWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("TUI World Clock")
        .description("Minimal terminal-style world clock. Click the widget to manage cities, 12h/24h, themes, and Liquid Glass.")
        .supportedFamilies(WidgetFamily.clockFamilies)
        .contentMarginsDisabled()
    }
}

@main
struct TUIWorldClockWidgetBundle: WidgetBundle {
    var body: some Widget {
        WorldClockWidget()
    }
}
