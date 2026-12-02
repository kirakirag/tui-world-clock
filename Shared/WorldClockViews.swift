import SwiftUI
import WidgetKit

public struct WorldClockSnapshotData: Sendable, Equatable {
    public let date: Date
    public let cities: [CityTimezone]
    public let timeFormat: TimeFormatOption
    public let theme: TUIThemeID
    public let localTimeZone: TimeZone

    public init(
        date: Date,
        cities: [CityTimezone],
        timeFormat: TimeFormatOption,
        theme: TUIThemeID,
        localTimeZone: TimeZone = .autoupdatingCurrent
    ) {
        self.date = date
        self.cities = cities.filter { !$0.isNoneSentinel }
        self.timeFormat = timeFormat
        self.theme = theme
        self.localTimeZone = localTimeZone
    }

    public func rows(limit: Int) -> [ClockRowModel] {
        Array(cities.prefix(limit)).map { city in
            ClockFormatting.makeRow(
                for: city,
                at: date,
                localTimeZone: localTimeZone,
                timeFormat: timeFormat
            )
        }
    }
}

public struct WorldClockWidgetView: View {
    public let data: WorldClockSnapshotData
    public let family: WidgetFamily

    @Environment(\.widgetRenderingMode) private var renderingMode

    public init(data: WorldClockSnapshotData, family: WidgetFamily) {
        self.data = data
        self.family = family
    }

    private var palette: TUIPalette { data.theme.palette }
    private var isFullColor: Bool { renderingMode == .fullColor }

    public var body: some View {
        let rows: [ClockRowModel] = switch family {
        case .systemSmall: data.rows(limit: 3)
        case .systemLarge: data.rows(limit: 6)
        default: data.rows(limit: 4)
        }

        TUIBox(title: "clock", palette: palette, isFullColor: isFullColor) {
            if rows.isEmpty {
                Text("edit widget")
                    .font(.system(size: 11, weight: .regular, design: .monospaced))
                    .foregroundStyle(isFullColor ? palette.dim : Color.secondary)
            } else {
                switch family {
                case .systemSmall:
                    SmallListView(rows: rows, palette: palette, isFullColor: isFullColor)
                case .systemLarge:
                    LargeListView(
                        rows: rows,
                        showMeridiem: data.timeFormat == .twelveHour,
                        palette: palette,
                        isFullColor: isFullColor
                    )
                default:
                    MediumListView(
                        rows: rows,
                        showMeridiem: data.timeFormat == .twelveHour,
                        palette: palette,
                        isFullColor: isFullColor
                    )
                }
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Minimal TUI Box (border with title set into it)

private struct TUIBox<Content: View>: View {
    let title: String
    let palette: TUIPalette
    let isFullColor: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Border with true transparent notch cut out behind the title (works on Liquid Glass & solid themes)
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(
                        isFullColor ? palette.line2 : Color.primary.opacity(0.32),
                        lineWidth: 1
                    )
                    .padding(.top, 6)

                Text(title)
                    .font(.system(size: 10, weight: .regular, design: .monospaced))
                    .padding(.horizontal, 5)
                    .foregroundStyle(.clear)
                    .background(Color.black)
                    .blendMode(.destinationOut)
                    .padding(.leading, 12)
                    .frame(height: 12)
            }
            .compositingGroup()

            VStack(spacing: 0) {
                HStack {
                    Text(title)
                        .font(.system(size: 10, weight: .regular, design: .monospaced))
                        .foregroundStyle(isFullColor ? palette.dim : Color.secondary)
                        .padding(.horizontal, 5)
                    Spacer()
                }
                .padding(.horizontal, 12)
                .frame(height: 12)

                content()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal, 12)
                    .padding(.top, 6)
                    .padding(.bottom, 10)
            }
        }
    }
}

// MARK: - Small (3 Cities)

private struct SmallListView: View {
    let rows: [ClockRowModel]
    let palette: TUIPalette
    let isFullColor: Bool

    var body: some View {
        VStack(spacing: rows.count <= 2 ? 18 : 14) {
            ForEach(rows) { row in
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(row.city.code)
                        .font(.system(size: 12, weight: row.isLocal ? .bold : .medium, design: .monospaced))
                        .foregroundStyle(
                            isFullColor
                                ? (row.isLocal ? palette.accent : palette.dim)
                                : Color.primary
                        )
                        .widgetAccentable(row.isLocal)

                    if let delta = row.dayDeltaLabel {
                        Text(delta)
                            .font(.system(size: 9, weight: .regular, design: .monospaced))
                            .foregroundStyle(isFullColor ? palette.faint : Color.secondary)
                    }

                    Spacer(minLength: 2)

                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text(row.timeDigits)
                            .font(.system(size: 13.5, weight: .semibold, design: .monospaced))
                            .monospacedDigit()
                            .foregroundStyle(isFullColor ? palette.fg : Color.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)

                        if let meridiem = row.meridiem {
                            Text(meridiem.prefix(1).lowercased())
                                .font(.system(size: 10, weight: .regular, design: .monospaced))
                                .foregroundStyle(isFullColor ? palette.dim : Color.secondary)
                        }
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(row.accessibilityLabel)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
}

// MARK: - Medium (4 Cities)

private struct MediumListView: View {
    let rows: [ClockRowModel]
    let showMeridiem: Bool
    let palette: TUIPalette
    let isFullColor: Bool

    var body: some View {
        VStack(spacing: rows.count <= 2 ? 18 : (rows.count == 3 ? 14 : 11)) {
            ForEach(rows) { row in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(row.city.name)
                        .font(.system(size: 12.5, weight: row.isLocal ? .semibold : .regular, design: .monospaced))
                        .foregroundStyle(
                            isFullColor
                                ? (row.isLocal ? palette.accent : palette.fg)
                                : Color.primary
                        )
                        .widgetAccentable(row.isLocal)
                        .lineLimit(1)
                        .truncationMode(.tail)

                    Spacer(minLength: 6)

                    if let delta = row.dayDeltaLabel {
                        Text(delta)
                            .font(.system(size: 10, weight: .regular, design: .monospaced))
                            .foregroundStyle(isFullColor ? palette.dim : Color.secondary)
                    }

                    Text(row.offsetLabel)
                        .font(.system(size: 10.5, weight: .regular, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(isFullColor ? palette.faint : Color.secondary)
                        .frame(minWidth: 34, alignment: .trailing)

                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text(row.timeDigits)
                            .font(.system(size: 13.5, weight: .semibold, design: .monospaced))
                            .monospacedDigit()
                            .foregroundStyle(isFullColor ? palette.fg : Color.primary)

                        if showMeridiem, let meridiem = row.meridiem {
                            Text(meridiem)
                                .font(.system(size: 10, weight: .regular, design: .monospaced))
                                .foregroundStyle(isFullColor ? palette.dim : Color.secondary)
                        }
                    }
                    .frame(width: showMeridiem ? 68 : 48, alignment: .trailing)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(row.accessibilityLabel)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
}

// MARK: - Large (6 Cities)

private struct LargeListView: View {
    let rows: [ClockRowModel]
    let showMeridiem: Bool
    let palette: TUIPalette
    let isFullColor: Bool

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                if index > 0 {
                    Rectangle()
                        .fill(isFullColor ? palette.line : Color.primary.opacity(0.14))
                        .frame(height: 0.5)
                }

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(row.city.name)
                        .font(.system(size: 14, weight: row.isLocal ? .semibold : .regular, design: .monospaced))
                        .foregroundStyle(
                            isFullColor
                                ? (row.isLocal ? palette.accent : palette.fg)
                                : Color.primary
                        )
                        .widgetAccentable(row.isLocal)
                        .lineLimit(1)
                        .truncationMode(.tail)

                    Spacer(minLength: 6)

                    if let delta = row.dayDeltaLabel {
                        Text(delta)
                            .font(.system(size: 11, weight: .regular, design: .monospaced))
                            .foregroundStyle(isFullColor ? palette.dim : Color.secondary)
                    }

                    Text(row.offsetLabel)
                        .font(.system(size: 11.5, weight: .regular, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(isFullColor ? palette.faint : Color.secondary)
                        .frame(minWidth: 38, alignment: .trailing)

                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(row.timeDigits)
                            .font(.system(size: 16, weight: .semibold, design: .monospaced))
                            .monospacedDigit()
                            .foregroundStyle(isFullColor ? palette.fg : Color.primary)

                        if showMeridiem, let meridiem = row.meridiem {
                            Text(meridiem)
                                .font(.system(size: 11, weight: .regular, design: .monospaced))
                                .foregroundStyle(isFullColor ? palette.dim : Color.secondary)
                        }
                    }
                    .frame(width: showMeridiem ? 80 : 56, alignment: .trailing)
                }
                .frame(height: rows.count >= 5 ? nil : 52)
                .frame(maxHeight: rows.count >= 5 ? .infinity : 52)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(row.accessibilityLabel)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
}
