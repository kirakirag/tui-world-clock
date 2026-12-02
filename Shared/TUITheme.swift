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

    public var palette: TUIPalette {
        switch self {
        case .dark:
            return TUIPalette(
                bg: Color(hex: 0x0B0B0D),
                bg2: Color(hex: 0x131316),
                line: Color(hex: 0x26262B),
                line2: Color(hex: 0x3A3A41),
                fg: Color(hex: 0xE6E6E9),
                dim: Color(hex: 0x7A7A84),
                faint: Color(hex: 0x4A4A52),
                accent: Color(hex: 0xA3E635),
                accentFg: Color(hex: 0x0B0B0D)
            )
        case .light:
            return TUIPalette(
                bg: Color(hex: 0xFAFAF8),
                bg2: Color(hex: 0xF0F0EC),
                line: Color(hex: 0xE0E0DA),
                line2: Color(hex: 0xC8C8C1),
                fg: Color(hex: 0x1C1C1F),
                dim: Color(hex: 0x6F6F77),
                faint: Color(hex: 0xAAAAB0),
                accent: Color(hex: 0x4D7C0F),
                accentFg: Color(hex: 0xFAFAF8)
            )
        case .amber:
            return TUIPalette(
                bg: Color(hex: 0x120C02),
                bg2: Color(hex: 0x1C1305),
                line: Color(hex: 0x2E2108),
                line2: Color(hex: 0x4A3510),
                fg: Color(hex: 0xFFCC66),
                dim: Color(hex: 0xB3883D),
                faint: Color(hex: 0x6B4F1F),
                accent: Color(hex: 0xFFB000),
                accentFg: Color(hex: 0x120C02)
            )
        case .phosphor:
            return TUIPalette(
                bg: Color(hex: 0x020A04),
                bg2: Color(hex: 0x06140A),
                line: Color(hex: 0x0D2A14),
                line2: Color(hex: 0x16431F),
                fg: Color(hex: 0xB6FFC8),
                dim: Color(hex: 0x5FAE75),
                faint: Color(hex: 0x2F6B40),
                accent: Color(hex: 0x39FF6A),
                accentFg: Color(hex: 0x020A04)
            )
        case .dusk:
            return TUIPalette(
                bg: Color(hex: 0x14101F),
                bg2: Color(hex: 0x1C1730),
                line: Color(hex: 0x2C2445),
                line2: Color(hex: 0x43375F),
                fg: Color(hex: 0xECE6FF),
                dim: Color(hex: 0x9488B8),
                faint: Color(hex: 0x5A4F7A),
                accent: Color(hex: 0xFF6AC1),
                accentFg: Color(hex: 0x14101F)
            )
        case .frost:
            return TUIPalette(
                bg: Color(hex: 0x20242C),
                bg2: Color(hex: 0x272C36),
                line: Color(hex: 0x333A47),
                line2: Color(hex: 0x4C566A),
                fg: Color(hex: 0xE5E9F0),
                dim: Color(hex: 0x8F9BB3),
                faint: Color(hex: 0x5C667A),
                accent: Color(hex: 0x88C0D0),
                accentFg: Color(hex: 0x20242C)
            )
        case .paper:
            return TUIPalette(
                bg: Color(hex: 0xF4ECD8),
                bg2: Color(hex: 0xEBE1C8),
                line: Color(hex: 0xDDD0B3),
                line2: Color(hex: 0xC4B493),
                fg: Color(hex: 0x3B2F22),
                dim: Color(hex: 0x7D6A52),
                faint: Color(hex: 0xB3A283),
                accent: Color(hex: 0xB5452B),
                accentFg: Color(hex: 0xF4ECD8)
            )
        case .tokyoNight:
            return TUIPalette(
                bg: Color(hex: 0x1A1B26),
                bg2: Color(hex: 0x24283B),
                line: Color(hex: 0x292E42),
                line2: Color(hex: 0x414868),
                fg: Color(hex: 0xC0CAF5),
                dim: Color(hex: 0x7982A9),
                faint: Color(hex: 0x565F89),
                accent: Color(hex: 0x7AA2F7),
                accentFg: Color(hex: 0x1A1B26)
            )
        case .catppuccinMocha:
            return TUIPalette(
                bg: Color(hex: 0x1E1E2E),
                bg2: Color(hex: 0x313244),
                line: Color(hex: 0x313244),
                line2: Color(hex: 0x45475A),
                fg: Color(hex: 0xCDD6F4),
                dim: Color(hex: 0x9399B2),
                faint: Color(hex: 0x6C7086),
                accent: Color(hex: 0x89B4FA),
                accentFg: Color(hex: 0x1E1E2E)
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
