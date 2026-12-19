import SwiftUI
import WidgetKit

struct WorldClockTimelineEntry: TimelineEntry, Sendable {
    let date: Date
    let cities: [CityTimezone]
    let timeFormat: TimeFormatOption
    let theme: TUIThemeID

    var snapshotData: WorldClockSnapshotData {
        WorldClockSnapshotData(
            date: date,
            cities: cities,
            timeFormat: timeFormat,
            theme: theme
        )
    }
}

struct WorldClockTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> WorldClockTimelineEntry {
        makeEntry(at: .now)
    }

    func getSnapshot(in context: Context, completion: @escaping (WorldClockTimelineEntry) -> Void) {
        completion(makeEntry(at: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WorldClockTimelineEntry>) -> Void) {
        // Use the same preferences for the entire timeline, even if the user
        // edits the city list while WidgetKit is generating it.
        let prefs = SharedClockStore.load()
        let cities = prefs.resolvedCities
        let dates = ClockFormatting.buildMinuteAlignedDates(from: .now, count: 60)
        let entries = dates.map {
            WorldClockTimelineEntry(date: $0, cities: cities, timeFormat: prefs.timeFormat, theme: prefs.theme)
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func makeEntry(at date: Date) -> WorldClockTimelineEntry {
        let prefs = SharedClockStore.load()
        return WorldClockTimelineEntry(
            date: date,
            cities: prefs.resolvedCities,
            timeFormat: prefs.timeFormat,
            theme: prefs.theme
        )
    }
}

struct WorldClockWidgetEntryView: View {
    let entry: WorldClockTimelineEntry

    @Environment(\.widgetFamily) private var family

    var body: some View {
        WorldClockWidgetView(data: entry.snapshotData, family: family)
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
        StaticConfiguration(
            kind: Self.kind,
            provider: WorldClockTimelineProvider()
        ) { entry in
            WorldClockWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("TUI World Clock")
        .description("Minimal terminal-style world clock. Click the widget to manage cities, 12h/24h, themes, and Liquid Glass.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}

@main
struct TUIWorldClockWidgetBundle: WidgetBundle {
    var body: some Widget {
        WorldClockWidget()
    }
}
