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
        if let meridiem {
            return "\(timeDigits) \(meridiem)"
        }
        return timeDigits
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
        let hour24 = comps.hour ?? 0
        let minute = comps.minute ?? 0

        let (digits, meridiem) = formatTime(hour24: hour24, minute: minute, format: timeFormat)

        let targetOffsetSeconds = targetTZ.secondsFromGMT(for: date)
        let localOffsetSeconds = localTimeZone.secondsFromGMT(for: date)
        let isLocal = city.isLocalSentinel
            || (targetOffsetSeconds == localOffsetSeconds && targetTZ.identifier == localTimeZone.identifier)

        let offsetLabel = formatRelativeOffset(seconds: targetOffsetSeconds - localOffsetSeconds)
        let dayDelta = calendarDayDelta(from: localTimeZone, to: targetTZ, at: date)
        let dayDeltaLabel = formatDayDelta(dayDelta)

        let fullTime = meridiem.map { "\(digits) \($0)" } ?? digits
        let deltaSpeech = dayDeltaLabel.map { ", \($0)" } ?? ""
        let a11y = "\(city.name), \(fullTime)\(deltaSpeech), \(offsetLabel)"

        return ClockRowModel(
            id: city.id,
            city: city,
            timeDigits: digits,
            meridiem: meridiem,
            offsetLabel: offsetLabel,
            dayDeltaLabel: dayDeltaLabel,
            isLocal: isLocal,
            accessibilityLabel: a11y
        )
    }

    public static func formatTime(
        hour24: Int,
        minute: Int,
        format: TimeFormatOption
    ) -> (digits: String, meridiem: String?) {
        let h = ((hour24 % 24) + 24) % 24
        let m = ((minute % 60) + 60) % 60
        let mm = m < 10 ? "0\(m)" : "\(m)"

        switch format {
        case .twentyFourHour:
            let hh = h < 10 ? "0\(h)" : "\(h)"
            return ("\(hh):\(mm)", nil)
        case .twelveHour:
            let meridiem = h >= 12 ? "PM" : "AM"
            let h12 = h % 12 == 0 ? 12 : h % 12
            return ("\(h12):\(mm)", meridiem)
        }
    }

    public static func formatRelativeOffset(seconds: Int) -> String {
        if seconds == 0 {
            return "±0h"
        }
        let sign = seconds > 0 ? "+" : "-"
        let totalMinutes = abs(seconds) / 60
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if minutes == 0 {
            return "\(sign)\(hours)h"
        }
        if minutes == 30 {
            return "\(sign)\(hours).5h"
        }
        let mm = minutes < 10 ? "0\(minutes)" : "\(minutes)"
        return "\(sign)\(hours):\(mm)"
    }

    public static func calendarDayDelta(
        from localTimeZone: TimeZone,
        to targetTimeZone: TimeZone,
        at date: Date
    ) -> Int {
        var localCal = gregorianBase
        localCal.timeZone = localTimeZone
        var targetCal = gregorianBase
        targetCal.timeZone = targetTimeZone

        let localComps = localCal.dateComponents([.year, .month, .day], from: date)
        let targetComps = targetCal.dateComponents([.year, .month, .day], from: date)

        var utcCal = gregorianBase
        utcCal.timeZone = TimeZone(secondsFromGMT: 0)!

        guard
            let localMidnight = utcCal.date(from: localComps),
            let targetMidnight = utcCal.date(from: targetComps)
        else {
            return 0
        }

        let diffSeconds = targetMidnight.timeIntervalSince(localMidnight)
        return Int((diffSeconds / 86_400.0).rounded())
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

        let timestamp = startDate.timeIntervalSince1970
        let nextMinuteTimestamp = (floor(timestamp / 60.0) + 1.0) * 60.0

        for step in 0..<(count - 1) {
            let entryDate = Date(timeIntervalSince1970: nextMinuteTimestamp + Double(step) * 60.0)
            dates.append(entryDate)
        }
        return dates
    }
}
