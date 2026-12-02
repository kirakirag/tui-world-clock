import SwiftUI

public enum TUIThemeID: String, CaseIterable, Identifiable, Sendable, Codable {
    case dark
    case light
    case amber
    case phosphor
    case dusk
    case frost
    case paper
    case tokyoNight
    case catppuccinMocha

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .dark: return "Dark"
        case .light: return "Light"
        case .amber: return "Amber"
        case .phosphor: return "Phosphor"
        case .dusk: return "Dusk"
        case .frost: return "Frost"
        case .paper: return "Paper"
        case .tokyoNight: return "Tokyo Night"
        case .catppuccinMocha: return "Catppuccin"
        }
    }

    public var isLight: Bool {
        self == .light || self == .paper
    }

    /// Tuned for real-world desktop readability over both light and dark wallpapers.
    public var palette: TUIPalette {
        switch self {
        case .dark:
            return TUIPalette(
                bg: Color(hex: 0x0C0C0F),
                bg2: Color(hex: 0x16161B),
                line: Color(hex: 0x2A2A32),
                line2: Color(hex: 0x45454F),
                fg: Color(hex: 0xF2F2F5),
                dim: Color(hex: 0xA1A1AD),
                faint: Color(hex: 0x767684),
                accent: Color(hex: 0xA3E635),
                accentFg: Color(hex: 0x0C0C0F)
            )
        case .light:
            return TUIPalette(
                bg: Color(hex: 0xF7F7F4),
                bg2: Color(hex: 0xEAEAE4),
                line: Color(hex: 0xD4D4CC),
                line2: Color(hex: 0xB8B8AE),
                fg: Color(hex: 0x141417),
                dim: Color(hex: 0x52525B),
                faint: Color(hex: 0x6E6E78),
                accent: Color(hex: 0x3F6212),
                accentFg: Color(hex: 0xF7F7F4)
            )
        case .amber:
            return TUIPalette(
                bg: Color(hex: 0x140E04),
                bg2: Color(hex: 0x221707),
                line: Color(hex: 0x3B290D),
                line2: Color(hex: 0x614418),
                fg: Color(hex: 0xFFD980),
                dim: Color(hex: 0xD6A654),
                faint: Color(hex: 0xA87F3A),
                accent: Color(hex: 0xFFB81C),
                accentFg: Color(hex: 0x140E04)
            )
        case .phosphor:
            return TUIPalette(
                bg: Color(hex: 0x041007),
                bg2: Color(hex: 0x091F10),
                line: Color(hex: 0x133A1E),
                line2: Color(hex: 0x225E33),
                fg: Color(hex: 0xC8FFD6),
                dim: Color(hex: 0x79C98F),
                faint: Color(hex: 0x529966),
                accent: Color(hex: 0x4ADE80),
                accentFg: Color(hex: 0x041007)
            )
        case .dusk:
            return TUIPalette(
                bg: Color(hex: 0x141020),
                bg2: Color(hex: 0x1F1933),
                line: Color(hex: 0x342B52),
                line2: Color(hex: 0x52457A),
                fg: Color(hex: 0xF2EDFF),
                dim: Color(hex: 0xB3A7D6),
                faint: Color(hex: 0x877AA8),
                accent: Color(hex: 0xFF7AC6),
                accentFg: Color(hex: 0x141020)
            )
        case .frost:
            return TUIPalette(
                bg: Color(hex: 0x1C212A),
                bg2: Color(hex: 0x252C38),
                line: Color(hex: 0x364052),
                line2: Color(hex: 0x54627A),
                fg: Color(hex: 0xEDF2F7),
                dim: Color(hex: 0xA8B5CC),
                faint: Color(hex: 0x7F8FA8),
                accent: Color(hex: 0x88C0D0),
                accentFg: Color(hex: 0x1C212A)
            )
        case .paper:
            return TUIPalette(
                bg: Color(hex: 0xF3EBD6),
                bg2: Color(hex: 0xE6DAC0),
                line: Color(hex: 0xD1C2A3),
                line2: Color(hex: 0xB5A382),
                fg: Color(hex: 0x2B2117),
                dim: Color(hex: 0x614F3C),
                faint: Color(hex: 0x7D6952),
                accent: Color(hex: 0xA83820),
                accentFg: Color(hex: 0xF3EBD6)
            )
        case .tokyoNight:
            return TUIPalette(
                bg: Color(hex: 0x171923),
                bg2: Color(hex: 0x222638),
                line: Color(hex: 0x313752),
                line2: Color(hex: 0x4B5478),
                fg: Color(hex: 0xD5DEFF),
                dim: Color(hex: 0x9AA5CE),
                faint: Color(hex: 0x7682AD),
                accent: Color(hex: 0x7AA2F7),
                accentFg: Color(hex: 0x171923)
            )
        case .catppuccinMocha:
            return TUIPalette(
                bg: Color(hex: 0x1B1B2A),
                bg2: Color(hex: 0x2B2C40),
                line: Color(hex: 0x3B3D57),
                line2: Color(hex: 0x56597A),
                fg: Color(hex: 0xDCE3FA),
                dim: Color(hex: 0xA6ADC8),
                faint: Color(hex: 0x8289A6),
                accent: Color(hex: 0x89B4FA),
                accentFg: Color(hex: 0x1B1B2A)
            )
        }
    }
}

public struct TUIPalette: Sendable {
    public let bg: Color
    public let bg2: Color
    public let line: Color
    public let line2: Color
    public let fg: Color
    public let dim: Color
    public let faint: Color
    public let accent: Color
    public let accentFg: Color
}

public extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }
}
