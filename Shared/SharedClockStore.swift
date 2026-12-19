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

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        cityIDs = try container.decodeIfPresent([String].self, forKey: .cityIDs) ?? CityTimezone.defaultCities.map(\.id)
        timeFormat = (try? container.decode(TimeFormatOption.self, forKey: .timeFormat)) ?? .twelveHour
        theme = (try? container.decodeIfPresent(TUIThemeID.self, forKey: .theme)) ?? .dark
    }

    public var resolvedCities: [CityTimezone] {
        cityIDs.compactMap { CityTimezone.catalogByID[$0] }.filter { !$0.isNoneSentinel }
    }

    // Other companion windows can change the order between drawing a row
    // and activating its button. Resolve the city in the current order.
    mutating func move(cityID: String, offset: Int) -> Bool {
        guard offset == 1 || offset == -1,
              let index = cityIDs.firstIndex(of: cityID),
              cityIDs.indices.contains(index + offset) else { return false }
        cityIDs.swapAt(index, index + offset)
        return true
    }

    public mutating func normalize() {
        var seen = Set<String>()
        var normalized: [String] = []
        for raw in cityIDs {
            let canonical = CityTimezone.canonicalID(for: raw)
            guard
                let city = CityTimezone.catalogByID[canonical],
                !city.isNoneSentinel,
                seen.insert(city.id).inserted
            else {
                continue
            }
            normalized.append(city.id)
        }
        cityIDs = normalized
    }
}

public enum SharedClockStore {
    private static let widgetBundleID = "dev.tuiworldclock.app.widget"

    public static var configURL: URL {
        let base: URL
        if Bundle.main.bundleURL.pathExtension == "appex" {
            // Inside the sandboxed WidgetKit extension, Application Support resolves
            // directly to ~/Library/Containers/dev.tuiworldclock.app.widget/Data/Library/Application Support
            base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
        } else {
            // Inside the unsandboxed host app, write directly into the widget's container
            // so both processes share the exact same file without requiring an App Group provisioning profile.
            base = URL(fileURLWithPath: NSHomeDirectory())
                .appendingPathComponent("Library/Containers/\(widgetBundleID)/Data/Library/Application Support", isDirectory: true)
        }
        return base
            .appendingPathComponent("TUIWorldClock", isDirectory: true)
            .appendingPathComponent("preferences.json", isDirectory: false)
    }

    /// The widget can render defaults when the file is temporarily unavailable.
    public static func load() -> ClockPreferences {
        (try? read()) ?? ClockPreferences()
    }

    /// The editor must distinguish a first launch from an unreadable file so
    /// the next edit can't silently replace an existing configuration.
    public static func read(from url: URL = configURL) throws -> ClockPreferences {
        let data: Data
        do { data = try Data(contentsOf: url) } catch CocoaError.fileReadNoSuchFile { return ClockPreferences() }
        var decoded = try JSONDecoder().decode(ClockPreferences.self, from: data)
        decoded.normalize()
        return decoded
    }

    public static func save(_ prefs: ClockPreferences, to url: URL = configURL) throws {
        var copy = prefs
        copy.normalize()
        let dir = url.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(copy).write(to: url, options: .atomic)
    }
}
