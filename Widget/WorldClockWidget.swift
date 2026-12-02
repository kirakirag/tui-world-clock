import SwiftUI
import WidgetKit

struct WorldClockTimelineEntry: TimelineEntry, Sendable {
    let date: Date
    let cities: [CityTimezone]
    let timeFormat: TimeFormatOption
    let theme: TUIThemeID
    let isGlass: Bool

    var snapshotData: WorldClockSnapshotData {
        WorldClockSnapshotData(
            date: date,
            cities: cities,
            timeFormat: timeFormat,
            theme: theme
        )
    }
}

struct WorldClockTimelineProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> WorldClockTimelineEntry {
        let prefs = SharedClockStore.load()
        return WorldClockTimelineEntry(
            date: .now,
            cities: prefs.resolvedCities,
            timeFormat: prefs.timeFormat,
            theme: prefs.theme,
            isGlass: prefs.glass
        )
    }

    func snapshot(
        for configuration: WorldClockConfigurationIntent,
        in context: Context
    ) async -> WorldClockTimelineEntry {
        makeEntry(at: .now, configuration: configuration)
    }

    func timeline(
        for configuration: WorldClockConfigurationIntent,
        in context: Context
    ) async -> Timeline<WorldClockTimelineEntry> {
        let dates = ClockFormatting.buildMinuteAlignedDates(from: .now, count: 60)
        let entries = dates.map { date in
            makeEntry(at: date, configuration: configuration)
        }
        return Timeline(entries: entries, policy: .atEnd)
    }

    private func makeEntry(
        at date: Date,
        configuration: WorldClockConfigurationIntent
    ) -> WorldClockTimelineEntry {
        let prefs = SharedClockStore.load()
        return WorldClockTimelineEntry(
            date: date,
            cities: configuration.resolveCities(appDefaults: prefs.resolvedCities),
            timeFormat: configuration.timeFormat.resolve(fallback: prefs.timeFormat),
            theme: configuration.theme.resolve(fallback: prefs.theme),
            isGlass: configuration.surface.resolve(fallback: prefs.glass)
        )
    }
}

struct WorldClockWidgetEntryView: View {
    let entry: WorldClockTimelineEntry

    @Environment(\.widgetFamily) private var family

    var body: some View {
        WorldClockWidgetView(data: entry.snapshotData, family: family)
            .containerBackground(for: .widget) {
                if entry.isGlass {
                    ZStack {
                        Rectangle().fill(.ultraThinMaterial)
                        entry.theme.palette.bg.opacity(entry.theme.isLight ? 0.48 : 0.58)
                    }
                } else {
                    entry.theme.palette.bg
                }
            }
    }
}

struct WorldClockWidget: Widget {
    static let kind = "dev.tuiworldclock.widget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: Self.kind,
            intent: WorldClockConfigurationIntent.self,
            provider: WorldClockTimelineProvider()
        ) { entry in
            WorldClockWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("TUI World Clock")
        .description("Minimal terminal-style world clock with 12h/24h toggle and themes.")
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
