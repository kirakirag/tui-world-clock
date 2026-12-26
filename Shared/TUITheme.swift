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
        case .dark: .dark
        case .light: .light
        case .amber: .amber
        case .phosphor: .phosphor
        case .dusk: .dusk
        case .frost: .frost
        case .paper: .paper
        case .tokyoNight: .tokyoNight
        case .catppuccinMocha: .catppuccinMocha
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

fileprivate extension TUIPalette {
    init(bg: UInt32, bg2: UInt32, line: UInt32, line2: UInt32,
         fg: UInt32, dim: UInt32, faint: UInt32, accent: UInt32) {
        self.bg = Color(hex: bg)
        self.bg2 = Color(hex: bg2)
        self.line = Color(hex: line)
        self.line2 = Color(hex: line2)
        self.fg = Color(hex: fg)
        self.dim = Color(hex: dim)
        self.faint = Color(hex: faint)
        self.accent = Color(hex: accent)
        self.accentFg = self.bg
    }

    static let dark = TUIPalette(
        bg: 0x0C0C0F, bg2: 0x16161B, line: 0x2A2A32, line2: 0x45454F,
        fg: 0xF2F2F5, dim: 0xA1A1AD, faint: 0x767684, accent: 0xA3E635
    )
    static let light = TUIPalette(
        bg: 0xF7F7F4, bg2: 0xEAEAE4, line: 0xD4D4CC, line2: 0xB8B8AE,
        fg: 0x141417, dim: 0x52525B, faint: 0x6E6E78, accent: 0x3F6212
    )
    static let amber = TUIPalette(
        bg: 0x140E04, bg2: 0x221707, line: 0x3B290D, line2: 0x614418,
        fg: 0xFFD980, dim: 0xD6A654, faint: 0xA87F3A, accent: 0xFFB81C
    )
    static let phosphor = TUIPalette(
        bg: 0x041007, bg2: 0x091F10, line: 0x133A1E, line2: 0x225E33,
        fg: 0xC8FFD6, dim: 0x79C98F, faint: 0x529966, accent: 0x4ADE80
    )
    static let dusk = TUIPalette(
        bg: 0x141020, bg2: 0x1F1933, line: 0x342B52, line2: 0x52457A,
        fg: 0xF2EDFF, dim: 0xB3A7D6, faint: 0x877AA8, accent: 0xFF7AC6
    )
    static let frost = TUIPalette(
        bg: 0x1C212A, bg2: 0x252C38, line: 0x364052, line2: 0x54627A,
        fg: 0xEDF2F7, dim: 0xA8B5CC, faint: 0x7F8FA8, accent: 0x88C0D0
    )
    static let paper = TUIPalette(
        bg: 0xF3EBD6, bg2: 0xE6DAC0, line: 0xD1C2A3, line2: 0xB5A382,
        fg: 0x2B2117, dim: 0x614F3C, faint: 0x7D6952, accent: 0xA83820
    )
    static let tokyoNight = TUIPalette(
        bg: 0x171923, bg2: 0x222638, line: 0x313752, line2: 0x4B5478,
        fg: 0xD5DEFF, dim: 0x9AA5CE, faint: 0x7682AD, accent: 0x7AA2F7
    )
    static let catppuccinMocha = TUIPalette(
        bg: 0x1B1B2A, bg2: 0x2B2C40, line: 0x3B3D57, line2: 0x56597A,
        fg: 0xDCE3FA, dim: 0xA6ADC8, faint: 0x8289A6, accent: 0x89B4FA
    )
}

public extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }
}
