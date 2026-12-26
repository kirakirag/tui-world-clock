import AppKit
import SwiftUI
import WidgetKit

@MainActor
@main
struct PreviewGenerator {
    static func main() throws {
        let outDir = "docs/previews"
        try FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        let sampleDate = cal.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 10, minute: 18))!
        let localTZ = TimeZone(identifier: "Europe/Berlin")!

        func preview(_ family: WidgetFamily, _ theme: TUIThemeID, _ format: TimeFormatOption) -> some View {
            let data = WorldClockSnapshotData(
                date: sampleDate, cities: CityTimezone.defaultCities, timeFormat: format,
                theme: theme, localTimeZone: localTZ
            )
            return WorldClockPreview(data: data, family: family)
        }

        let darkShowcase = HStack(alignment: .top, spacing: 20) {
            VStack(alignment: .leading, spacing: 20) {
                preview(.systemSmall, .dark, .twelveHour)
                preview(.systemMedium, .dark, .twelveHour)
            }
            preview(.systemLarge, .dark, .twelveHour)
        }
        .padding(28)
        .background(Color(hex: 0x070709))

        try writePNG(view: darkShowcase, to: "\(outDir)/showcase-dark-12h.png")

        let themeGrid = VStack(spacing: 20) {
            HStack(spacing: 20) {
                preview(.systemMedium, .amber, .twentyFourHour)
                preview(.systemMedium, .phosphor, .twentyFourHour)
            }
            HStack(spacing: 20) {
                preview(.systemMedium, .frost, .twentyFourHour)
                preview(.systemMedium, .paper, .twentyFourHour)
            }
        }
        .padding(28)
        .background(Color(hex: 0x070709))

        try writePNG(view: themeGrid, to: "\(outDir)/showcase-themes-24h.png")

        print("Rendered previews to \(outDir)")
    }

    private static func writePNG<V: View>(view: V, to path: String) throws {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2.0
        guard let img = renderer.cgImage,
              let data = NSBitmapImageRep(cgImage: img).representation(using: .png, properties: [:]) else {
            throw NSError(domain: "PreviewGenerator", code: 1)
        }
        try data.write(to: URL(fileURLWithPath: path))
    }
}
