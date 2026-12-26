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
        cities.prefix(limit).map {
            ClockFormatting.makeRow(for: $0, at: date, localTimeZone: localTimeZone, timeFormat: timeFormat)
        }
    }
}

extension WidgetFamily {
    static var clockFamilies: [WidgetFamily] { [.systemSmall, .systemMedium, .systemLarge] }

    var cityLimit: Int {
        switch self {
        case .systemSmall: 4
        case .systemLarge: 8
        default: 6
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

    private var small: Bool { family == .systemSmall }
    private var large: Bool { family == .systemLarge }
    private var foreground: Color { isFullColor ? palette.fg : .primary }
    private var accent: Color { isFullColor ? palette.accent : .primary }
    private var dim: Color { isFullColor ? palette.dim : .secondary }
    private var faint: Color { isFullColor ? palette.faint : .secondary }

    public var body: some View {
        let rows = data.rows(limit: family.cityLimit)
        Group {
            if rows.isEmpty {
                Text("Click to add cities")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(dim)
            } else {
                VStack(spacing: rowSpacing(count: rows.count)) {
                    ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                        if large && index > 0 {
                            Rectangle()
                                .fill(isFullColor ? palette.line : Color.primary.opacity(0.16))
                                .frame(height: 0.5)
                        }
                        Group {
                            if small {
                                compactRow(row)
                            } else if large {
                                wideRow(row, count: rows.count)
                                    .padding(.vertical, rows.count >= 6 ? 6 : 12)
                                    .frame(maxHeight: rows.count >= 6 ? .infinity : nil)
                            } else {
                                wideRow(row, count: rows.count)
                            }
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(row.accessibilityLabel)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding(.horizontal, small ? 14 : 18)
        .padding(.vertical, small ? 12 : 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func rowSpacing(count: Int) -> CGFloat {
        if large { return 0 }
        switch count {
        case ...2: return 18
        case 3: return small ? 14 : 15
        case 4: return small ? 10 : 11
        case 5: return 7.5
        default: return 5
        }
    }

    private func compactRow(_ row: ClockRowModel) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(row.city.code)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(row.isLocal ? accent : dim)
                .widgetAccentable(row.isLocal)
            if let delta = row.dayDeltaLabel {
                Text(delta)
                    .font(.system(size: 9.5, weight: .medium))
                    .foregroundStyle(faint)
            }
            Spacer(minLength: 2)
            time(row, size: 14.5, suffixSize: 10, spacing: 2)
        }
    }

    // Medium and large share columns. Only medium shrinks the type for dense lists.
    private func wideRow(_ row: ClockRowModel, count: Int) -> some View {
        let sizes: (name: CGFloat, offset: CGFloat, time: CGFloat, suffix: CGFloat) = switch (large, count) {
        case (true, _): (15.5, 13, 17, 12)
        case (false, 6...): (13, 11, 13.5, 10)
        case (false, 5): (14, 11.5, 14.5, 10.5)
        default: (15, 12.5, 16, 11.5)
        }
        let width: CGFloat = switch (large, data.timeFormat) {
        case (true, .twelveHour): 84
        case (true, .twentyFourHour): 58
        case (false, .twelveHour): count >= 6 ? 66 : 76
        case (false, .twentyFourHour): count >= 6 ? 46 : 52
        }

        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(row.city.name)
                .font(.system(size: sizes.name, weight: .semibold))
                .foregroundStyle(row.isLocal ? accent : foreground)
                .widgetAccentable(row.isLocal)
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer(minLength: 6)
            if let delta = row.dayDeltaLabel {
                Text(delta)
                    .font(.system(size: sizes.offset - 1, weight: .medium))
                    .foregroundStyle(dim)
            }
            Text(row.offsetLabel)
                .font(.system(size: sizes.offset, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(faint)
                .frame(minWidth: large ? 38 : 34, alignment: .trailing)
            time(row, size: sizes.time, suffixSize: sizes.suffix, spacing: large ? 4 : 3)
                .frame(width: width, alignment: .trailing)
        }
    }

    private func time(_ row: ClockRowModel, size: CGFloat, suffixSize: CGFloat, spacing: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: spacing) {
            let digits = Text(row.timeDigits)
                .font(.system(size: size, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(foreground)
            if small {
                digits.lineLimit(1).minimumScaleFactor(0.85)
            } else {
                digits
            }
            if let meridiem = row.meridiem {
                Text(meridiem)
                    .font(.system(size: suffixSize, weight: .medium))
                    .foregroundStyle(dim)
            }
        }
    }
}

/// The companion app and the preview renderer use the same widget dimensions and chrome.
struct WorldClockPreview: View {
    let data: WorldClockSnapshotData
    let family: WidgetFamily
    var shadowOpacity: Double = 0.45

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
        WorldClockWidgetView(data: data, family: family)
            .frame(width: family == .systemSmall ? 170 : 360, height: family == .systemLarge ? 360 : 170)
            .background(data.theme.palette.bg)
            .clipShape(shape)
            .overlay(shape.strokeBorder(data.theme.palette.line, lineWidth: 1))
            .shadow(color: .black.opacity(shadowOpacity), radius: 14, y: 6)
    }
}
