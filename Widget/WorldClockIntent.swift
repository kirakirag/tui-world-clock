import AppIntents
import Foundation

struct CityEntity: AppEntity, Sendable {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "City"
    static let defaultQuery = CityEntityQuery()

    let id: String
    let code: String
    let name: String
    let region: String

    var displayRepresentation: DisplayRepresentation {
        if id == CityTimezone.noneID {
            return DisplayRepresentation(title: "None (Hide Slot)")
        }
        if id == CityTimezone.localID {
            return DisplayRepresentation(title: "Local Time", subtitle: "System Time Zone")
        }
        return DisplayRepresentation(
            title: "\(name) (\(code))",
            subtitle: LocalizedStringResource(stringLiteral: region)
        )
    }

    init(city: CityTimezone) {
        self.id = city.id
        self.code = city.code
        self.name = city.name
        self.region = city.region
    }

    var cityTimezone: CityTimezone {
        CityTimezone.catalogByID[id] ?? .none
    }
}

struct CityEntityQuery: EntityStringQuery, Sendable {
    func entities(for identifiers: [CityEntity.ID]) async throws -> [CityEntity] {
        identifiers.compactMap { CityTimezone.catalogByID[$0] }.map(CityEntity.init)
    }

    func entities(matching string: String) async throws -> [CityEntity] {
        CityTimezone.search(string).map(CityEntity.init)
    }

    func suggestedEntities() async throws -> [CityEntity] {
        CityTimezone.pickerOptions.map(CityEntity.init)
    }
}

enum TimeFormatAppEnum: String, AppEnum, Sendable {
    case appDefault
    case twelveHour
    case twentyFourHour

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Time Format"
    static let caseDisplayRepresentations: [TimeFormatAppEnum: DisplayRepresentation] = [
        .appDefault: "Use App Setting",
        .twelveHour: "12-Hour (2:30 PM)",
        .twentyFourHour: "24-Hour (14:30)"
    ]

    func resolve(fallback: TimeFormatOption) -> TimeFormatOption {
        switch self {
        case .appDefault: return fallback
        case .twelveHour: return .twelveHour
        case .twentyFourHour: return .twentyFourHour
        }
    }
}

enum ThemeAppEnum: String, AppEnum, Sendable {
    case appDefault
    case dark
    case light
    case amber
    case phosphor
    case dusk
    case frost
    case paper
    case tokyoNight
    case catppuccinMocha

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Theme"
    static let caseDisplayRepresentations: [ThemeAppEnum: DisplayRepresentation] = [
        .appDefault: "Use App Setting",
        .dark: "Dark",
        .light: "Light",
        .amber: "Amber",
        .phosphor: "Phosphor",
        .dusk: "Dusk",
        .frost: "Frost",
        .paper: "Paper",
        .tokyoNight: "Tokyo Night",
        .catppuccinMocha: "Catppuccin"
    ]

    func resolve(fallback: TUIThemeID) -> TUIThemeID {
        if self == .appDefault { return fallback }
        return TUIThemeID(rawValue: rawValue) ?? fallback
    }
}

enum GlassModeAppEnum: String, AppEnum, Sendable {
    case appDefault
    case solid
    case liquidGlass

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Surface"
    static let caseDisplayRepresentations: [GlassModeAppEnum: DisplayRepresentation] = [
        .appDefault: "Use App Setting",
        .solid: "Solid",
        .liquidGlass: "Liquid Glass"
    ]

    func resolve(fallback: Bool) -> Bool {
        switch self {
        case .appDefault: return fallback
        case .solid: return false
        case .liquidGlass: return true
        }
    }
}

struct WorldClockConfigurationIntent: WidgetConfigurationIntent, Sendable {
    static let title: LocalizedStringResource = "World Clock"
    static let description = IntentDescription("Uses your TUI World Clock app settings by default, or override per widget.")

    @Parameter(title: "City 1")
    var city1: CityEntity?

    @Parameter(title: "City 2")
    var city2: CityEntity?

    @Parameter(title: "City 3")
    var city3: CityEntity?

    @Parameter(title: "City 4")
    var city4: CityEntity?

    @Parameter(title: "City 5")
    var city5: CityEntity?

    @Parameter(title: "City 6")
    var city6: CityEntity?

    @Parameter(title: "Time Format", default: .appDefault)
    var timeFormat: TimeFormatAppEnum

    @Parameter(title: "Theme", default: .appDefault)
    var theme: ThemeAppEnum

    @Parameter(title: "Surface", default: .appDefault)
    var surface: GlassModeAppEnum

    func resolveCities(appDefaults: [CityTimezone]) -> [CityTimezone] {
        let overrides: [CityEntity?] = [city1, city2, city3, city4, city5, city6]
        let hasAnyOverride = overrides.contains { $0 != nil }
        guard hasAnyOverride else {
            return appDefaults
        }

        var result: [CityTimezone] = []
        for index in 0..<6 {
            if let override = overrides[index]?.cityTimezone {
                if !override.isNoneSentinel {
                    result.append(override)
                }
            } else if index < appDefaults.count {
                result.append(appDefaults[index])
            }
        }
        return result
    }
}
