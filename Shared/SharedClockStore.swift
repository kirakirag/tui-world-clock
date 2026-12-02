import Foundation

public struct ClockPreferences: Codable, Equatable, Sendable {
    public var cityIDs: [String]
    public var timeFormat: TimeFormatOption
    public var theme: TUIThemeID

    public init(
        cityIDs: [String] = CityTimezone.defaultCities.map(\.id),
        timeFormat: TimeFormatOption = .twelveHour,
        theme: TUIThemeID = .dark
    ) {
        self.cityIDs = cityIDs
        self.timeFormat = timeFormat
        self.theme = theme
    }

    public var resolvedCities: [CityTimezone] {
        cityIDs.compactMap { CityTimezone.catalogByID[$0] }.filter { !$0.isNoneSentinel }
    }
}

public enum SharedClockStore {
    public static var configURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
        return base
            .appendingPathComponent("TUIWorldClock", isDirectory: true)
            .appendingPathComponent("preferences.json", isDirectory: false)
    }

    public static func load() -> ClockPreferences {
        guard
            let data = try? Data(contentsOf: configURL),
            let decoded = try? JSONDecoder().decode(ClockPreferences.self, from: data)
        else {
            return ClockPreferences()
        }
        return decoded
    }

    public static func save(_ prefs: ClockPreferences) {
        let url = configURL
        let dir = url.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(prefs) else { return }
        try? data.write(to: url, options: .atomic)
    }
}
