import Foundation

public enum TimeFormatOption: String, CaseIterable, Identifiable, Sendable, Codable {
    case twelveHour
    case twentyFourHour

    public var id: String { rawValue }

    public var displayName: String {
        self == .twelveHour ? "12-Hour (2:30 PM)" : "24-Hour (14:30)"
    }

    public var shortLabel: String { self == .twelveHour ? "12h" : "24h" }
}

public struct CityTimezone: Identifiable, Hashable, Sendable, Codable {
    public let id: String
    public let code: String
    public let name: String
    public let region: String
    public let timeZoneIdentifier: String

    public init(id: String, code: String, name: String, region: String, timeZoneIdentifier: String) {
        self.id = id
        self.code = code
        self.name = name
        self.region = region
        self.timeZoneIdentifier = timeZoneIdentifier
    }

    public var isLocalSentinel: Bool { id == Self.localID }
    public var isNoneSentinel: Bool { id == Self.noneID }

    public func resolvedTimeZone(local: TimeZone = .autoupdatingCurrent) -> TimeZone {
        if isLocalSentinel { return local }
        return TimeZone(identifier: timeZoneIdentifier) ?? TimeZone(secondsFromGMT: 0)!
    }

    public static let localID = "local"
    public static let noneID = "none"

    public static let none = CityTimezone(
        id: noneID, code: "---", name: "None (Hide Slot)", region: "", timeZoneIdentifier: "UTC"
    )
    public static let local = CityTimezone(
        id: localID, code: "LOC", name: "Local Time", region: "System", timeZoneIdentifier: "local"
    )
    public static let utc = CityTimezone(
        id: "UTC", code: "UTC", name: "UTC", region: "Universal", timeZoneIdentifier: "UTC"
    )

    // These display codes also served as lowercase IDs in older preferences.
    private static let legacyCodes = [
        "UTC": "UTC",
        "America/Los_Angeles": "LAX",
        "America/New_York": "NYC",
        "America/Chicago": "CHI",
        "America/Denver": "DEN",
        "America/Phoenix": "PHX",
        "America/Toronto": "YYZ",
        "America/Vancouver": "YVR",
        "America/Mexico_City": "MEX",
        "America/Bogota": "BOG",
        "America/Santiago": "SCL",
        "America/Sao_Paulo": "GRU",
        "America/Argentina/Buenos_Aires": "BUE",
        "America/Anchorage": "ANC",
        "America/St_Johns": "YYT",
        "Pacific/Honolulu": "HNL",
        "Atlantic/Reykjavik": "REK",
        "Europe/London": "LON",
        "Europe/Dublin": "DUB",
        "Europe/Lisbon": "LIS",
        "Europe/Madrid": "MAD",
        "Europe/Paris": "PAR",
        "Europe/Amsterdam": "AMS",
        "Europe/Zurich": "ZRH",
        "Europe/Berlin": "BER",
        "Europe/Rome": "ROM",
        "Europe/Stockholm": "STO",
        "Europe/Warsaw": "WAW",
        "Europe/Helsinki": "HEL",
        "Europe/Athens": "ATH",
        "Europe/Istanbul": "IST",
        "Europe/Moscow": "MOW",
        "Africa/Lagos": "LOS",
        "Africa/Cairo": "CAI",
        "Africa/Johannesburg": "JNB",
        "Africa/Nairobi": "NBO",
        "Asia/Dubai": "DXB",
        "Asia/Karachi": "KHI",
        "Asia/Kathmandu": "KTM",
        "Asia/Bangkok": "BKK",
        "Asia/Jakarta": "JKT",
        "Asia/Kuala_Lumpur": "KUL",
        "Asia/Singapore": "SIN",
        "Asia/Hong_Kong": "HKG",
        "Asia/Taipei": "TPE",
        "Asia/Shanghai": "SHA",
        "Asia/Seoul": "SEL",
        "Asia/Tokyo": "TYO",
        "Australia/Adelaide": "ADL",
        "Australia/Sydney": "SYD",
        "Australia/Melbourne": "MEL",
        "Pacific/Auckland": "AKL",
    ]

    // Display-only codes can collide with real IDs (e.g. DEL is New Delhi).
    private static let displayCodes = [
        "America/Lima": "LIM",
        "Europe/Brussels": "BRU",
        "Europe/Vienna": "VIE",
        "Europe/Prague": "PRG",
        "Europe/Oslo": "OSL",
        "Europe/Copenhagen": "CPH",
        "Europe/Bucharest": "OTP",
        "Europe/Kyiv": "IEV",
        "Europe/Kiev": "IEV",
        "Africa/Casablanca": "CMN",
        "Asia/Jerusalem": "TLV",
        "Asia/Riyadh": "RUH",
        "Asia/Qatar": "DOH",
        "Asia/Tehran": "THR",
        "Asia/Tbilisi": "TBS",
        "Asia/Yerevan": "EVN",
        "Asia/Baku": "GYD",
        "Asia/Tashkent": "TAS",
        "Asia/Almaty": "ALA",
        "Asia/Kolkata": "DEL",
        "Asia/Dhaka": "DAC",
        "Asia/Yangon": "RGN",
        "Asia/Ho_Chi_Minh": "SGN",
        "Asia/Manila": "MNL",
        "Asia/Vladivostok": "VVO",
        "Australia/Perth": "PER",
        "Australia/Brisbane": "BNE",
    ]

    private static func alias(_ id: String, _ name: String, _ zone: String, code: String? = nil) -> CityTimezone {
        CityTimezone(
            id: id, code: code ?? id.uppercased(), name: name,
            region: String(zone.prefix { $0 != "/" }), timeZoneIdentifier: zone
        )
    }

    private static let popularAliases = [
        alias("sfo", "San Francisco", "America/Los_Angeles"),
        alias("sea", "Seattle", "America/Los_Angeles"),
        alias("aus", "Austin", "America/Chicago"),
        alias("mia", "Miami", "America/New_York"),
        alias("bos", "Boston", "America/New_York"),
        alias("spb", "Saint Petersburg", "Europe/Moscow", code: "LED"),
        alias("bjs", "Beijing", "Asia/Shanghai"),
        alias("szx", "Shenzhen", "Asia/Shanghai"),
        alias("bom", "Mumbai", "Asia/Kolkata"),
        alias("del", "New Delhi", "Asia/Kolkata"),
        alias("blr", "Bengaluru", "Asia/Kolkata"),
        alias("osa", "Osaka", "Asia/Tokyo"),
        alias("muc", "Munich", "Europe/Berlin"),
        alias("bcn", "Barcelona", "Europe/Madrid"),
        alias("mil", "Milan", "Europe/Rome"),
    ]

    public static let defaultCities: [CityTimezone] = [
        "sfo", "America/New_York", "Europe/London", "Asia/Tokyo", "Europe/Berlin", "Australia/Sydney"
    ].compactMap(lookup)

    /// Full global catalog built directly from Foundation's `TimeZone.knownTimeZoneIdentifiers`
    /// plus popular city aliases (San Francisco, Beijing, Mumbai, etc.).
    public static let allCities: [CityTimezone] = {
        var cities: [CityTimezone] = []
        var seenNames: Set<String> = ["local time", "utc"]
        for identifier in TimeZone.knownTimeZoneIdentifiers {
            let parts = identifier.split(separator: "/")
            guard parts.count >= 2, let region = parts.first, region != "Etc", let city = parts.last else { continue }
            let name = city.replacingOccurrences(of: "_", with: " ")
            let code = legacyCodes[identifier] ?? displayCodes[identifier] ?? deriveCode(from: name)
            cities.append(CityTimezone(
                id: identifier, code: code, name: name, region: String(region), timeZoneIdentifier: identifier
            ))
            seenNames.insert(name.lowercased())
        }
        for alias in popularAliases where seenNames.insert(alias.name.lowercased()).inserted {
            cities.append(alias)
        }
        cities.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        return [local, utc] + cities
    }()

    public static let pickerOptions: [CityTimezone] = [none] + allCities

    public static let catalogByID: [String: CityTimezone] = {
        var map: [String: CityTimezone] = [:]
        for city in pickerOptions { map[city.id] = city }
        for (identifier, code) in legacyCodes {
            let id = code.lowercased()
            if map[id] == nil { map[id] = map[identifier] }
        }
        return map
    }()

    public static func lookup(_ id: String) -> CityTimezone? {
        catalogByID[id]
    }

    public static func canonicalID(for id: String) -> String {
        catalogByID[id]?.id ?? id
    }

    public static func search(_ query: String) -> [CityTimezone] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return pickerOptions }
        // IANA city names use ASCII, while people type São Paulo or Zürich.
        let needle = trimmed.folding(options: [.diacriticInsensitive, .widthInsensitive],
                                     locale: Locale(identifier: "en_US_POSIX")).lowercased()

        // Compute each match's rank once, before sorting.
        let matches = pickerOptions.compactMap { city -> (city: CityTimezone, rank: Int)? in
            let name = city.name.lowercased()
            let code = city.code.lowercased()
            if name == needle || code == needle { return (city, 0) }
            if name.hasPrefix(needle) { return (city, 1) }
            if code.hasPrefix(needle) { return (city, 2) }
            if name.contains(needle) { return (city, 3) }
            if code.contains(needle) || city.region.lowercased().contains(needle)
                || city.timeZoneIdentifier.lowercased().contains(needle) { return (city, 4) }
            return nil
        }
        return matches.sorted {
            if $0.rank != $1.rank { return $0.rank < $1.rank }
            return $0.city.name.localizedCaseInsensitiveCompare($1.city.name) == .orderedAscending
        }.map(\.city)
    }

    private static func deriveCode(from cityName: String) -> String {
        let words = cityName.split { !$0.isLetter }
        if words.count >= 3 {
            return words.prefix(3).compactMap(\.first).map { String($0).uppercased() }.joined()
        }
        if words.count == 2 {
            let a = words[0].prefix(1)
            let b = words[1].prefix(2)
            return "\(a)\(b)".uppercased()
        }
        let letters = cityName.filter(\.isLetter)
        return String(letters.prefix(3)).uppercased()
    }
}
