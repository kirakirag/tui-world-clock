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
        case .systemSmall: data.rows(limit: 4)
        case .systemLarge: data.rows(limit: 8)
        default: data.rows(limit: 6)
        }

        Group {
            if rows.isEmpty {
                Text("Click to add cities")
                    .font(.system(size: 13, weight: .medium))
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
        .padding(.horizontal, family == .systemSmall ? 14 : 18)
        .padding(.vertical, family == .systemSmall ? 12 : 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Small (4 Cities)

private struct SmallListView: View {
    let rows: [ClockRowModel]
    let palette: TUIPalette
    let isFullColor: Bool

    var body: some View {
        let rowSpacing: CGFloat = switch rows.count {
        case ...2: 18
        case 3: 14
        default: 10
        }

        VStack(spacing: rowSpacing) {
            ForEach(rows) { row in
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(row.city.code)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(
                            isFullColor
                                ? (row.isLocal ? palette.accent : palette.dim)
                                : (row.isLocal ? Color.primary : Color.secondary)
                        )
                        .widgetAccentable(row.isLocal)

                    if let delta = row.dayDeltaLabel {
                        Text(delta)
                            .font(.system(size: 9.5, weight: .medium))
                            .foregroundStyle(isFullColor ? palette.faint : Color.secondary)
                    }

                    Spacer(minLength: 2)

                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text(row.timeDigits)
                            .font(.system(size: 14.5, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(isFullColor ? palette.fg : Color.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)

                        if let meridiem = row.meridiem {
                            Text(meridiem)
                                .font(.system(size: 10, weight: .medium))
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

// MARK: - Medium (Up to 6 Cities)

private struct MediumListView: View {
    let rows: [ClockRowModel]
    let showMeridiem: Bool
    let palette: TUIPalette
    let isFullColor: Bool

    var body: some View {
        let isDense = rows.count >= 6
        let isFive = rows.count == 5
        let rowSpacing: CGFloat = switch rows.count {
        case ...2: 18
        case 3: 15
        case 4: 11
        case 5: 7.5
        default: 5
        }
        let nameSize: CGFloat = isDense ? 13 : (isFive ? 14 : 15)
        let offsetSize: CGFloat = isDense ? 11 : (isFive ? 11.5 : 12.5)
        let timeSize: CGFloat = isDense ? 13.5 : (isFive ? 14.5 : 16)
        let meridiemSize: CGFloat = isDense ? 10 : (isFive ? 10.5 : 11.5)
        let timeWidth: CGFloat = showMeridiem ? (isDense ? 66 : 76) : (isDense ? 46 : 52)

        VStack(spacing: rowSpacing) {
            ForEach(rows) { row in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(row.city.name)
                        .font(.system(size: nameSize, weight: .semibold))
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
                            .font(.system(size: offsetSize - 1, weight: .medium))
                            .foregroundStyle(isFullColor ? palette.dim : Color.secondary)
                    }

                    Text(row.offsetLabel)
                        .font(.system(size: offsetSize, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(isFullColor ? palette.faint : Color.secondary)
                        .frame(minWidth: 34, alignment: .trailing)

                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text(row.timeDigits)
                            .font(.system(size: timeSize, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(isFullColor ? palette.fg : Color.primary)

                        if showMeridiem, let meridiem = row.meridiem {
                            Text(meridiem)
                                .font(.system(size: meridiemSize, weight: .medium))
                                .foregroundStyle(isFullColor ? palette.dim : Color.secondary)
                        }
                    }
                    .frame(width: timeWidth, alignment: .trailing)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(row.accessibilityLabel)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
}

// MARK: - Large (8 Cities)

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
                        .fill(isFullColor ? palette.line : Color.primary.opacity(0.16))
                        .frame(height: 0.5)
                }

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(row.city.name)
                        .font(.system(size: 15.5, weight: .semibold))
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
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(isFullColor ? palette.dim : Color.secondary)
                    }

                    Text(row.offsetLabel)
                        .font(.system(size: 13, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(isFullColor ? palette.faint : Color.secondary)
                        .frame(minWidth: 38, alignment: .trailing)

                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(row.timeDigits)
                            .font(.system(size: 17, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(isFullColor ? palette.fg : Color.primary)

                        if showMeridiem, let meridiem = row.meridiem {
                            Text(meridiem)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(isFullColor ? palette.dim : Color.secondary)
                        }
                    }
                    .frame(width: showMeridiem ? 84 : 58, alignment: .trailing)
                }
                .padding(.vertical, rows.count >= 6 ? 6 : 12)
                .frame(maxHeight: rows.count >= 6 ? .infinity : nil)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(row.accessibilityLabel)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
}
