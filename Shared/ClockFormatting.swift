import Foundation

public struct ClockRowModel: Sendable, Equatable, Identifiable {
    public let id: String
    public let city: CityTimezone
    public let timeDigits: String
    public let meridiem: String?
    public let offsetLabel: String
    public let dayDeltaLabel: String?
    public let isLocal: Bool
    public let accessibilityLabel: String

    public var fullTimeString: String {
        meridiem.map { "\(timeDigits) \($0)" } ?? timeDigits
    }
}

public enum ClockFormatting {
    private static let gregorianBase: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.locale = Locale(identifier: "en_US_POSIX")
        return cal
    }()

    public static func makeRow(
        for city: CityTimezone,
        at date: Date,
        localTimeZone: TimeZone,
        timeFormat: TimeFormatOption
    ) -> ClockRowModel {
        let targetTZ = city.resolvedTimeZone(local: localTimeZone)
        var targetCal = gregorianBase
        targetCal.timeZone = targetTZ

        let comps = targetCal.dateComponents([.hour, .minute], from: date)
        let (digits, meridiem) = formatTime(hour24: comps.hour ?? 0, minute: comps.minute ?? 0, format: timeFormat)
        let target = targetTZ.secondsFromGMT(for: date)
        let local = localTimeZone.secondsFromGMT(for: date)
        let isLocal = city.isLocalSentinel || (target == local && targetTZ.identifier == localTimeZone.identifier)
        let offsetLabel = formatRelativeOffset(seconds: target - local)
        let dayDeltaLabel = formatDayDelta(dayDelta(at: date, local: local, target: target))

        let fullTime = meridiem.map { "\(digits) \($0)" } ?? digits
        let deltaSpeech = dayDeltaLabel.map { ", \($0)" } ?? ""

        return ClockRowModel(
            id: city.id, city: city, timeDigits: digits, meridiem: meridiem,
            offsetLabel: offsetLabel, dayDeltaLabel: dayDeltaLabel, isLocal: isLocal,
            accessibilityLabel: "\(city.name), \(fullTime)\(deltaSpeech), \(offsetLabel)"
        )
    }

    private static func padded(_ value: Int) -> String {
        value < 10 ? "0\(value)" : "\(value)"
    }

    public static func formatTime(
        hour24: Int,
        minute: Int,
        format: TimeFormatOption
    ) -> (digits: String, meridiem: String?) {
        let h = ((hour24 % 24) + 24) % 24
        let mm = padded(((minute % 60) + 60) % 60)
        switch format {
        case .twentyFourHour:
            return ("\(padded(h)):\(mm)", nil)
        case .twelveHour:
            let h12 = h % 12 == 0 ? 12 : h % 12
            return ("\(h12):\(mm)", h >= 12 ? "PM" : "AM")
        }
    }

    public static func formatRelativeOffset(seconds: Int) -> String {
        guard seconds != 0 else { return "±0h" }
        let sign = seconds > 0 ? "+" : "-"
        let hours = abs(seconds) / 3600
        switch abs(seconds) / 60 % 60 {
        case 0: return "\(sign)\(hours)h"
        case 30: return "\(sign)\(hours).5h"
        case let minutes: return "\(sign)\(hours):\(padded(minutes))"
        }
    }

    public static func calendarDayDelta(
        from localTimeZone: TimeZone,
        to targetTimeZone: TimeZone,
        at date: Date
    ) -> Int {
        dayDelta(
            at: date,
            local: localTimeZone.secondsFromGMT(for: date),
            target: targetTimeZone.secondsFromGMT(for: date)
        )
    }

    private static func dayDelta(at date: Date, local: Int, target: Int) -> Int {
        // Shift the same instant by each zone's actual offset (including DST).
        // Count civil date boundaries, even before the reference midnight.
        let seconds = date.timeIntervalSinceReferenceDate
        func day(_ offset: Int) -> Double { floor((seconds + Double(offset)) / 86_400) }
        return Int(exactly: day(target) - day(local)) ?? 0
    }

    public static func formatDayDelta(_ delta: Int) -> String? {
        guard delta != 0 else { return nil }
        return delta > 0 ? "+\(delta)d" : "\(delta)d"
    }

    /// Generates `count` timeline dates: entry 0 is `startDate` for immediate rendering,
    /// followed by exact `:00` minute boundaries for subsequent minutes.
    public static func buildMinuteAlignedDates(from startDate: Date, count: Int = 60) -> [Date] {
        guard count > 0 else { return [] }
        var dates: [Date] = [startDate]
        dates.reserveCapacity(count)

        let first = (floor(startDate.timeIntervalSince1970 / 60) + 1) * 60
        for step in 0..<(count - 1) {
            dates.append(Date(timeIntervalSince1970: first + Double(step) * 60))
        }
        return dates
    }
}
