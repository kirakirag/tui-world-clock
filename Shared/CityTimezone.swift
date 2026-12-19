import Foundation

public enum TimeFormatOption: String, CaseIterable, Identifiable, Sendable, Codable {
    case twelveHour
    case twentyFourHour

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .twelveHour: return "12-Hour (2:30 PM)"
        case .twentyFourHour: return "24-Hour (14:30)"
        }
    }

    public var shortLabel: String {
        switch self {
        case .twelveHour: return "12h"
        case .twentyFourHour: return "24h"
        }
    }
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

    public var isLocalSentinel: Bool {
        id == Self.localID
    }

    public var isNoneSentinel: Bool {
        id == Self.noneID
    }

    public func resolvedTimeZone(local: TimeZone = .autoupdatingCurrent) -> TimeZone {
        if isLocalSentinel {
            return local
        }
        return TimeZone(identifier: timeZoneIdentifier) ?? TimeZone(secondsFromGMT: 0)!
    }

    public static let localID = "local"
    public static let noneID = "none"

    public static let none = CityTimezone(
        id: noneID,
        code: "---",
        name: "None (Hide Slot)",
        region: "",
        timeZoneIdentifier: "UTC"
    )

    public static let local = CityTimezone(
        id: localID,
        code: "LOC",
        name: "Local Time",
        region: "System",
        timeZoneIdentifier: "local"
    )

    public static let utc = CityTimezone(
        id: "UTC",
        code: "UTC",
        name: "UTC",
        region: "Universal",
        timeZoneIdentifier: "UTC"
    )

    // Well-known 3-letter codes for major world cities (IANA identifier -> IATA/display code)
    private static let knownCodes: [String: String] = [
        "America/Los_Angeles": "LAX",
        "America/New_York": "NYC",
        "America/Chicago": "CHI",
        "America/Denver": "DEN",
        "America/Phoenix": "PHX",
        "America/Toronto": "YYZ",
        "America/Vancouver": "YVR",
        "America/Mexico_City": "MEX",
        "America/Bogota": "BOG",
        "America/Lima": "LIM",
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
        "Europe/Brussels": "BRU",
        "Europe/Zurich": "ZRH",
        "Europe/Berlin": "BER",
        "Europe/Vienna": "VIE",
        "Europe/Prague": "PRG",
        "Europe/Rome": "ROM",
        "Europe/Stockholm": "STO",
        "Europe/Oslo": "OSL",
        "Europe/Copenhagen": "CPH",
        "Europe/Warsaw": "WAW",
        "Europe/Helsinki": "HEL",
        "Europe/Athens": "ATH",
        "Europe/Bucharest": "OTP",
        "Europe/Kyiv": "IEV",
        "Europe/Kiev": "IEV",
        "Europe/Istanbul": "IST",
        "Europe/Moscow": "MOW",
        "Africa/Casablanca": "CMN",
        "Africa/Lagos": "LOS",
        "Africa/Cairo": "CAI",
        "Africa/Johannesburg": "JNB",
        "Africa/Nairobi": "NBO",
        "Asia/Jerusalem": "TLV",
        "Asia/Riyadh": "RUH",
        "Asia/Qatar": "DOH",
        "Asia/Dubai": "DXB",
        "Asia/Tehran": "THR",
        "Asia/Tbilisi": "TBS",
        "Asia/Yerevan": "EVN",
        "Asia/Baku": "GYD",
        "Asia/Karachi": "KHI",
        "Asia/Tashkent": "TAS",
        "Asia/Almaty": "ALA",
        "Asia/Kolkata": "DEL",
        "Asia/Kathmandu": "KTM",
        "Asia/Dhaka": "DAC",
        "Asia/Yangon": "RGN",
        "Asia/Bangkok": "BKK",
        "Asia/Ho_Chi_Minh": "SGN",
        "Asia/Jakarta": "JKT",
        "Asia/Kuala_Lumpur": "KUL",
        "Asia/Singapore": "SIN",
        "Asia/Manila": "MNL",
        "Asia/Hong_Kong": "HKG",
        "Asia/Taipei": "TPE",
        "Asia/Shanghai": "SHA",
        "Asia/Seoul": "SEL",
        "Asia/Tokyo": "TYO",
        "Asia/Vladivostok": "VVO",
        "Australia/Perth": "PER",
        "Australia/Adelaide": "ADL",
        "Australia/Brisbane": "BNE",
        "Australia/Sydney": "SYD",
        "Australia/Melbourne": "MEL",
        "Pacific/Auckland": "AKL"
    ]

    // Major cities whose name differs from their IANA timezone identifier
    private static let popularAliases: [CityTimezone] = [
        CityTimezone(id: "sfo", code: "SFO", name: "San Francisco", region: "America", timeZoneIdentifier: "America/Los_Angeles"),
        CityTimezone(id: "sea", code: "SEA", name: "Seattle", region: "America", timeZoneIdentifier: "America/Los_Angeles"),
        CityTimezone(id: "aus", code: "AUS", name: "Austin", region: "America", timeZoneIdentifier: "America/Chicago"),
        CityTimezone(id: "mia", code: "MIA", name: "Miami", region: "America", timeZoneIdentifier: "America/New_York"),
        CityTimezone(id: "bos", code: "BOS", name: "Boston", region: "America", timeZoneIdentifier: "America/New_York"),
        CityTimezone(id: "spb", code: "LED", name: "Saint Petersburg", region: "Europe", timeZoneIdentifier: "Europe/Moscow"),
        CityTimezone(id: "bjs", code: "BJS", name: "Beijing", region: "Asia", timeZoneIdentifier: "Asia/Shanghai"),
        CityTimezone(id: "szx", code: "SZX", name: "Shenzhen", region: "Asia", timeZoneIdentifier: "Asia/Shanghai"),
        CityTimezone(id: "bom", code: "BOM", name: "Mumbai", region: "Asia", timeZoneIdentifier: "Asia/Kolkata"),
        CityTimezone(id: "del", code: "DEL", name: "New Delhi", region: "Asia", timeZoneIdentifier: "Asia/Kolkata"),
        CityTimezone(id: "blr", code: "BLR", name: "Bengaluru", region: "Asia", timeZoneIdentifier: "Asia/Kolkata"),
        CityTimezone(id: "osa", code: "OSA", name: "Osaka", region: "Asia", timeZoneIdentifier: "Asia/Tokyo"),
        CityTimezone(id: "muc", code: "MUC", name: "Munich", region: "Europe", timeZoneIdentifier: "Europe/Berlin"),
        CityTimezone(id: "bcn", code: "BCN", name: "Barcelona", region: "Europe", timeZoneIdentifier: "Europe/Madrid"),
        CityTimezone(id: "mil", code: "MIL", name: "Milan", region: "Europe", timeZoneIdentifier: "Europe/Rome")
    ]

    // Legacy short IDs -> canonical IDs so previously saved preferences keep working
    private static let legacyIDMap: [String: String] = [
        "utc": "UTC",
        "nyc": "America/New_York",
        "lon": "Europe/London",
        "tyo": "Asia/Tokyo",
        "ber": "Europe/Berlin",
        "syd": "Australia/Sydney",
        "lax": "America/Los_Angeles",
        "chi": "America/Chicago",
        "den": "America/Denver",
        "phx": "America/Phoenix",
        "yyz": "America/Toronto",
        "yvr": "America/Vancouver",
        "mex": "America/Mexico_City",
        "bog": "America/Bogota",
        "scl": "America/Santiago",
        "gru": "America/Sao_Paulo",
        "bue": "America/Argentina/Buenos_Aires",
        "hnl": "Pacific/Honolulu",
        "anc": "America/Anchorage",
        "yyt": "America/St_Johns",
        "rek": "Atlantic/Reykjavik",
        "dub": "Europe/Dublin",
        "lis": "Europe/Lisbon",
        "par": "Europe/Paris",
        "ams": "Europe/Amsterdam",
        "zrh": "Europe/Zurich",
        "mad": "Europe/Madrid",
        "rom": "Europe/Rome",
        "sto": "Europe/Stockholm",
        "waw": "Europe/Warsaw",
        "hel": "Europe/Helsinki",
        "ath": "Europe/Athens",
        "ist": "Europe/Istanbul",
        "mow": "Europe/Moscow",
        "los": "Africa/Lagos",
        "cai": "Africa/Cairo",
        "jnb": "Africa/Johannesburg",
        "nbo": "Africa/Nairobi",
        "dxb": "Asia/Dubai",
        "khi": "Asia/Karachi",
        "ktm": "Asia/Kathmandu",
        "bkk": "Asia/Bangkok",
        "jkt": "Asia/Jakarta",
        "kul": "Asia/Kuala_Lumpur",
        "sin": "Asia/Singapore",
        "hkg": "Asia/Hong_Kong",
        "tpe": "Asia/Taipei",
        "sha": "Asia/Shanghai",
        "sel": "Asia/Seoul",
        "adl": "Australia/Adelaide",
        "mel": "Australia/Melbourne",
        "akl": "Pacific/Auckland"
    ]

    public static let defaultCities: [CityTimezone] = [
        "sfo", "America/New_York", "Europe/London", "Asia/Tokyo", "Europe/Berlin", "Australia/Sydney"
    ].compactMap(lookup)

    /// Full global catalog built directly from Foundation's `TimeZone.knownTimeZoneIdentifiers`
    /// plus popular city aliases (San Francisco, Beijing, Mumbai, etc.).
    public static let allCities: [CityTimezone] = {
        var cities: [CityTimezone] = [local, utc]
        var seenNames = Set<String>(["local time", "utc"])

        // Add all IANA region/city timezones shipped with macOS
        for identifier in TimeZone.knownTimeZoneIdentifiers {
            guard identifier.contains("/") else { continue }
            let parts = identifier.split(separator: "/")
            guard let regionPart = parts.first, let cityPart = parts.last else { continue }

            let region = String(regionPart)
            // Skip synthetic Etc/GMT* entries
            if region == "Etc" { continue }

            let name = String(cityPart).replacingOccurrences(of: "_", with: " ")
            let code = knownCodes[identifier] ?? deriveCode(from: name)

            cities.append(CityTimezone(
                id: identifier,
                code: code,
                name: name,
                region: region,
                timeZoneIdentifier: identifier
            ))
            seenNames.insert(name.lowercased())
        }

        // Add popular aliases whose names aren't already IANA city names
        for alias in popularAliases where !seenNames.contains(alias.name.lowercased()) {
            cities.append(alias)
            seenNames.insert(alias.name.lowercased())
        }

        // Keep Local and UTC first, then sort alphabetically by city name
        let pinned = Array(cities.prefix(2))
        let rest = cities.dropFirst(2).sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
        return pinned + rest
    }()

    public static let pickerOptions: [CityTimezone] = [none] + allCities

    public static let catalogByID: [String: CityTimezone] = {
        var map: [String: CityTimezone] = [none.id: none]
        for city in allCities {
            map[city.id] = city
        }
        for (legacy, canonical) in legacyIDMap {
            if let city = map[canonical], map[legacy] == nil {
                map[legacy] = city
            }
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

        let matched = pickerOptions.filter { city in
            city.code.lowercased().contains(needle)
                || city.name.lowercased().contains(needle)
                || city.region.lowercased().contains(needle)
                || city.timeZoneIdentifier.lowercased().contains(needle)
        }

        // Rank exact code / name prefix matches first
        return matched.sorted { lhs, rhs in
            let lScore = matchRank(lhs, needle: needle)
            let rScore = matchRank(rhs, needle: needle)
            if lScore != rScore { return lScore < rScore }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
    }

    private static func matchRank(_ city: CityTimezone, needle: String) -> Int {
        let name = city.name.lowercased()
        let code = city.code.lowercased()
        if name == needle || code == needle { return 0 }
        if name.hasPrefix(needle) { return 1 }
        if code.hasPrefix(needle) { return 2 }
        if name.contains(needle) { return 3 }
        return 4
    }

    private static func deriveCode(from cityName: String) -> String {
        let words = cityName
            .split(whereSeparator: { !$0.isLetter })
            .map(String.init)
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
