import Foundation
import XCTest

final class ClockFormattingTests: XCTestCase {
    private let utc = TimeZone(secondsFromGMT: 0)!

    private func makeUTCDate(year: Int, month: Int, day: Int, hour: Int, minute: Int, second: Int = 0) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = utc
        return cal.date(from: DateComponents(
            year: year, month: month, day: day, hour: hour, minute: minute, second: second
        ))!
    }

    func testTwelveHourFormattingBoundaries() {
        let midnight = ClockFormatting.formatTime(hour24: 0, minute: 0, format: .twelveHour)
        XCTAssertEqual(midnight.digits, "12:00")
        XCTAssertEqual(midnight.meridiem, "AM")

        let morning = ClockFormatting.formatTime(hour24: 9, minute: 5, format: .twelveHour)
        XCTAssertEqual(morning.digits, "9:05")
        XCTAssertEqual(morning.meridiem, "AM")

        let noon = ClockFormatting.formatTime(hour24: 12, minute: 0, format: .twelveHour)
        XCTAssertEqual(noon.digits, "12:00")
        XCTAssertEqual(noon.meridiem, "PM")

        let afternoon = ClockFormatting.formatTime(hour24: 14, minute: 30, format: .twelveHour)
        XCTAssertEqual(afternoon.digits, "2:30")
        XCTAssertEqual(afternoon.meridiem, "PM")

        let lateNight = ClockFormatting.formatTime(hour24: 23, minute: 59, format: .twelveHour)
        XCTAssertEqual(lateNight.digits, "11:59")
        XCTAssertEqual(lateNight.meridiem, "PM")
    }

    func testTwentyFourHourFormattingBoundaries() {
        let midnight = ClockFormatting.formatTime(hour24: 0, minute: 0, format: .twentyFourHour)
        XCTAssertEqual(midnight.digits, "00:00")
        XCTAssertNil(midnight.meridiem)

        let morning = ClockFormatting.formatTime(hour24: 9, minute: 5, format: .twentyFourHour)
        XCTAssertEqual(morning.digits, "09:05")
        XCTAssertNil(morning.meridiem)

        let afternoon = ClockFormatting.formatTime(hour24: 14, minute: 30, format: .twentyFourHour)
        XCTAssertEqual(afternoon.digits, "14:30")
        XCTAssertNil(afternoon.meridiem)

        let lateNight = ClockFormatting.formatTime(hour24: 23, minute: 59, format: .twentyFourHour)
        XCTAssertEqual(lateNight.digits, "23:59")
        XCTAssertNil(lateNight.meridiem)
    }

    func testRelativeOffsetFormatting() {
        XCTAssertEqual(ClockFormatting.formatRelativeOffset(seconds: 0), "±0h")
        XCTAssertEqual(ClockFormatting.formatRelativeOffset(seconds: -6 * 3600), "-6h")
        XCTAssertEqual(ClockFormatting.formatRelativeOffset(seconds: 8 * 3600), "+8h")
        XCTAssertEqual(ClockFormatting.formatRelativeOffset(seconds: 5 * 3600 + 30 * 60), "+5.5h")
        XCTAssertEqual(ClockFormatting.formatRelativeOffset(seconds: -(3 * 3600 + 30 * 60)), "-3.5h")
        XCTAssertEqual(ClockFormatting.formatRelativeOffset(seconds: 5 * 3600 + 45 * 60), "+5:45")
    }

    func testCalendarDayDeltaAcrossYearBoundary() {
        let nyeUTC = makeUTCDate(year: 2025, month: 12, day: 31, hour: 23, minute: 30)
        let tokyo = TimeZone(identifier: "Asia/Tokyo")!
        let sf = TimeZone(identifier: "America/Los_Angeles")!

        XCTAssertEqual(ClockFormatting.calendarDayDelta(from: utc, to: tokyo, at: nyeUTC), 1)
        XCTAssertEqual(ClockFormatting.calendarDayDelta(from: tokyo, to: utc, at: nyeUTC), -1)
        XCTAssertEqual(ClockFormatting.calendarDayDelta(from: utc, to: sf, at: nyeUTC), 0)
        XCTAssertEqual(ClockFormatting.calendarDayDelta(from: tokyo, to: sf, at: nyeUTC), -1)
    }

    func testDayDeltaAcrossDateLineBeforeReferenceDate() throws {
        let instant = makeUTCDate(year: 2000, month: 12, day: 31, hour: 10, minute: 30)
        let west = try XCTUnwrap(TimeZone(identifier: "Pacific/Pago_Pago"))
        let east = try XCTUnwrap(TimeZone(identifier: "Pacific/Kiritimati"))
        XCTAssertEqual(ClockFormatting.calendarDayDelta(from: west, to: east, at: instant), 2)
        XCTAssertEqual(ClockFormatting.calendarDayDelta(from: east, to: west, at: instant), -2)
    }

    func testCalendarDayDeltaAcrossLeapDay() {
        let leapUTC = makeUTCDate(year: 2024, month: 2, day: 29, hour: 22, minute: 0)
        let sydney = TimeZone(identifier: "Australia/Sydney")!

        XCTAssertEqual(ClockFormatting.calendarDayDelta(from: utc, to: sydney, at: leapUTC), 1)
        XCTAssertEqual(ClockFormatting.formatDayDelta(1), "+1d")
        XCTAssertEqual(ClockFormatting.formatDayDelta(-1), "-1d")
        XCTAssertNil(ClockFormatting.formatDayDelta(0))
    }

    func testTimelineBuilderProducesExactMinuteBoundaries() {
        let start = makeUTCDate(year: 2026, month: 6, day: 15, hour: 10, minute: 14, second: 37)
        let dates = ClockFormatting.buildMinuteAlignedDates(from: start, count: 60)

        XCTAssertEqual(dates.count, 60)
        XCTAssertEqual(dates[0], start)

        let expectedFirstBoundary = makeUTCDate(year: 2026, month: 6, day: 15, hour: 10, minute: 15, second: 0)
        XCTAssertEqual(dates[1], expectedFirstBoundary)

        for index in 2..<dates.count {
            XCTAssertEqual(dates[index].timeIntervalSince(dates[index - 1]), 60.0, accuracy: 0.0001)
        }

        XCTAssertTrue(ClockFormatting.buildMinuteAlignedDates(from: start, count: 0).isEmpty)
    }

    func testCityCatalogIdentifiersAndUniqueness() {
        let ids = CityTimezone.allCities.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count, "City IDs must be unique")

        for city in CityTimezone.allCities where !city.isLocalSentinel {
            XCTAssertNotNil(
                TimeZone(identifier: city.timeZoneIdentifier),
                "Invalid IANA timezone identifier: \(city.timeZoneIdentifier)"
            )
        }
    }

    func testDisplayCodesDoNotCreateNewPreferenceIDs() {
        XCTAssertEqual(CityTimezone.lookup("del")?.name, "New Delhi")
        XCTAssertEqual(CityTimezone.lookup("spb")?.code, "LED")
        XCTAssertNil(CityTimezone.lookup("led"))
        XCTAssertNil(CityTimezone.lookup("lim"))
        XCTAssertEqual(CityTimezone.lookup("utc"), .utc)
    }

    func testCitySearchAndNoneFiltering() {
        XCTAssertGreaterThan(CityTimezone.allCities.count, 350, "Catalog should expose full IANA timezone database")

        let tokyoMatches = CityTimezone.search("tyo")
        XCTAssertTrue(tokyoMatches.contains(where: { $0.timeZoneIdentifier == "Asia/Tokyo" }))

        let moscowMatches = CityTimezone.search("moscow")
        XCTAssertEqual(moscowMatches.first?.timeZoneIdentifier, "Europe/Moscow")

        let klMatches = CityTimezone.search("kuala lumpur")
        XCTAssertEqual(klMatches.first?.timeZoneIdentifier, "Asia/Kuala_Lumpur")

        let indiaMatches = CityTimezone.search("kolkata")
        XCTAssertTrue(indiaMatches.contains(where: { $0.timeZoneIdentifier == "Asia/Kolkata" }))

        let snapshot = WorldClockSnapshotData(
            date: makeUTCDate(year: 2026, month: 6, day: 15, hour: 12, minute: 0),
            cities: [CityTimezone.none, CityTimezone.catalogByID["nyc"]!, CityTimezone.none],
            timeFormat: .twelveHour,
            theme: .dark,
            localTimeZone: utc
        )
        XCTAssertEqual(snapshot.cities.count, 1)
        XCTAssertEqual(snapshot.cities.first?.code, "NYC")
    }

    func testRowModelEndToEndAndAccessibility() {
        let date = makeUTCDate(year: 2026, month: 1, day: 15, hour: 17, minute: 30)
        let nyc = CityTimezone.catalogByID["nyc"]! // EST = UTC-5 -> 12:30 PM
        let row = ClockFormatting.makeRow(
            for: nyc,
            at: date,
            localTimeZone: utc,
            timeFormat: .twelveHour
        )

        XCTAssertEqual(row.fullTimeString, "12:30 PM")
        XCTAssertEqual(row.offsetLabel, "-5h")
        XCTAssertNil(row.dayDeltaLabel)
        XCTAssertTrue(row.accessibilityLabel.contains("New York"))
        XCTAssertTrue(row.accessibilityLabel.contains("12:30 PM"))
    }

    func testClockPreferencesCodableAndResolution() throws {
        var prefs = ClockPreferences(
            cityIDs: ["tyo", "Asia/Tokyo", "lon", "mow", "kul", "invalid-id", "none"],
            timeFormat: .twentyFourHour,
            theme: .phosphor
        )
        prefs.normalize()
        let encoded = try JSONEncoder().encode(prefs)
        let decoded = try JSONDecoder().decode(ClockPreferences.self, from: encoded)

        XCTAssertEqual(decoded, prefs)
        XCTAssertEqual(decoded.cityIDs, ["Asia/Tokyo", "Europe/London", "Europe/Moscow", "Asia/Kuala_Lumpur"])
        XCTAssertEqual(decoded.resolvedCities.map(\.code), ["TYO", "LON", "MOW", "KUL"])
    }

    func testStoreDistinguishesFirstLaunchFromDamagedPreferences() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let url = dir.appendingPathComponent("preferences.json")
        XCTAssertEqual(try SharedClockStore.read(from: url), ClockPreferences())
        XCTAssertEqual(ClockPreferences().resolvedCities.count, 6)
        try SharedClockStore.save(ClockPreferences(cityIDs: ["lon", "Europe/London", "none", "sfo"]), to: url)
        XCTAssertEqual(try SharedClockStore.read(from: url).cityIDs, ["Europe/London", "sfo"])

        let broken = Data("{".utf8)
        try broken.write(to: url)
        XCTAssertThrowsError(try SharedClockStore.read(from: url))
        XCTAssertEqual(try Data(contentsOf: url), broken)
        XCTAssertThrowsError(try SharedClockStore.save(ClockPreferences(), to: url.appendingPathComponent("blocked")))
    }

    func testStoredCitiesSurviveUnknownDisplayOptionsAndEmptySelection() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: url) }
        try Data(#"{"cityIDs":["tyo","ams"],"timeFormat":"future","theme":"removed"}"#.utf8).write(to: url)
        let prefs = try SharedClockStore.read(from: url)
        XCTAssertEqual(prefs, ClockPreferences(cityIDs: ["Asia/Tokyo", "Europe/Amsterdam"]))
        try SharedClockStore.save(ClockPreferences(cityIDs: []), to: url)
        XCTAssertEqual(try SharedClockStore.read(from: url).cityIDs, [])
    }

    func testCitySearchWithAccentedNames() {
        XCTAssertEqual(CityTimezone.search("São Paulo").first?.timeZoneIdentifier, "America/Sao_Paulo")
        XCTAssertEqual(CityTimezone.search("ZÜRICH").first?.timeZoneIdentifier, "Europe/Zurich")
    }

    func testMinuteTimelineStepsAcrossAmsterdamDSTChange() throws {
        let amsterdam = try XCTUnwrap(CityTimezone.lookup("ams"))
        let start = makeUTCDate(year: 2026, month: 3, day: 29, hour: 0, minute: 59, second: 50)
        let rows = ClockFormatting.buildMinuteAlignedDates(from: start, count: 2).map {
            ClockFormatting.makeRow(for: amsterdam, at: $0, localTimeZone: utc, timeFormat: .twentyFourHour)
        }
        XCTAssertEqual(rows.map(\.timeDigits), ["01:59", "03:00"])
        XCTAssertEqual(rows.map(\.offsetLabel), ["+1h", "+2h"])
    }

    func testAmsterdamRepeatedHour() throws {
        let city = try XCTUnwrap(CityTimezone.lookup("ams"))
        let start = makeUTCDate(year: 2026, month: 10, day: 25, hour: 0, minute: 59, second: 50)
        let rows = ClockFormatting.buildMinuteAlignedDates(from: start, count: 2).map {
            ClockFormatting.makeRow(for: city, at: $0, localTimeZone: utc, timeFormat: .twentyFourHour)
        }
        XCTAssertEqual(rows.map(\.timeDigits), ["02:59", "02:00"])
        XCTAssertEqual(rows.map(\.offsetLabel), ["+2h", "+1h"])
    }

    func testRetryAfterFailedWriteUsesLatestCityOrder() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let url = dir.appendingPathComponent("preferences.json")
        try Data().write(to: dir)
        var prefs = ClockPreferences(cityIDs: ["Europe/Amsterdam", "Asia/Tokyo"])
        XCTAssertThrowsError(try SharedClockStore.save(prefs, to: url))
        // A second window inserted London above the row whose button was clicked.
        prefs.cityIDs.insert("Europe/London", at: 0)
        XCTAssertTrue(prefs.move(cityID: "Europe/Amsterdam", offset: 1))
        XCTAssertFalse(prefs.move(cityID: "Europe/Amsterdam", offset: 1))
        XCTAssertFalse(prefs.move(cityID: "Europe/Madrid", offset: -1))
        try FileManager.default.removeItem(at: dir)
        try SharedClockStore.save(prefs, to: url)
        XCTAssertEqual(try SharedClockStore.read(from: url).cityIDs, ["Europe/London", "Asia/Tokyo", "Europe/Amsterdam"])
    }
}
