import Foundation

public struct ClockPreferences: Codable, Equatable, Sendable {
    public var cityIDs: [String]
    public var timeFormat: TimeFormatOption
    public var theme: TUIThemeID
    public var glass: Bool

    public init(
        cityIDs: [String] = CityTimezone.defaultCities.map(\.id),
        timeFormat: TimeFormatOption = .twelveHour,
        theme: TUIThemeID = .dark,
        glass: Bool = false
    ) {
        self.cityIDs = cityIDs
        self.timeFormat = timeFormat
        self.theme = theme
        self.glass = glass
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        cityIDs = try container.decodeIfPresent([String].self, forKey: .cityIDs) ?? CityTimezone.defaultCities.map(\.id)
        timeFormat = try container.decodeIfPresent(TimeFormatOption.self, forKey: .timeFormat) ?? .twelveHour
        theme = try container.decodeIfPresent(TUIThemeID.self, forKey: .theme) ?? .dark
        glass = try container.decodeIfPresent(Bool.self, forKey: .glass) ?? false
    }

    public var resolvedCities: [CityTimezone] {
        cityIDs.compactMap { CityTimezone.catalogByID[$0] }.filter { !$0.isNoneSentinel }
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

    public static func load() -> ClockPreferences {
        guard
            let data = try? Data(contentsOf: configURL),
            var decoded = try? JSONDecoder().decode(ClockPreferences.self, from: data)
        else {
            return ClockPreferences()
        }
        decoded.normalize()
        return decoded
    }

    public static func save(_ prefs: ClockPreferences) {
        var copy = prefs
        copy.normalize()
        let url = configURL
        let dir = url.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(copy) else { return }
        try? data.write(to: url, options: .atomic)
    }
}
