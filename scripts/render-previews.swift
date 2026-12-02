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

        let dark12h = WorldClockSnapshotData(
            date: sampleDate,
            cities: CityTimezone.defaultCities,
            timeFormat: .twelveHour,
            theme: .dark,
            localTimeZone: localTZ
        )

        let darkShowcase = HStack(alignment: .top, spacing: 20) {
            VStack(alignment: .leading, spacing: 20) {
                widgetCard(data: dark12h, family: .systemSmall, width: 170, height: 170)
                widgetCard(data: dark12h, family: .systemMedium, width: 360, height: 170)
            }
            widgetCard(data: dark12h, family: .systemLarge, width: 360, height: 360)
        }
        .padding(28)
        .background(Color(hex: 0x070709))

        try writePNG(view: darkShowcase, to: "\(outDir)/showcase-dark-12h.png")

        // Theme sampler: Amber, Phosphor, Frost, Paper (24h)
        let themes: [TUIThemeID] = [.amber, .phosphor, .frost, .paper]
        let themeGrid = VStack(spacing: 20) {
            HStack(spacing: 20) {
                widgetCard(
                    data: WorldClockSnapshotData(date: sampleDate, cities: CityTimezone.defaultCities, timeFormat: .twentyFourHour, theme: themes[0], localTimeZone: localTZ),
                    family: .systemMedium, width: 360, height: 170
                )
                widgetCard(
                    data: WorldClockSnapshotData(date: sampleDate, cities: CityTimezone.defaultCities, timeFormat: .twentyFourHour, theme: themes[1], localTimeZone: localTZ),
                    family: .systemMedium, width: 360, height: 170
                )
            }
            HStack(spacing: 20) {
                widgetCard(
                    data: WorldClockSnapshotData(date: sampleDate, cities: CityTimezone.defaultCities, timeFormat: .twentyFourHour, theme: themes[2], localTimeZone: localTZ),
                    family: .systemMedium, width: 360, height: 170
                )
                widgetCard(
                    data: WorldClockSnapshotData(date: sampleDate, cities: CityTimezone.defaultCities, timeFormat: .twentyFourHour, theme: themes[3], localTimeZone: localTZ),
                    family: .systemMedium, width: 360, height: 170
                )
            }
        }
        .padding(28)
        .background(Color(hex: 0x070709))

        try writePNG(view: themeGrid, to: "\(outDir)/showcase-themes-24h.png")

        print("Rendered previews to \(outDir)")
    }

    @ViewBuilder
    private static func widgetCard(data: WorldClockSnapshotData, family: WidgetFamily, width: CGFloat, height: CGFloat) -> some View {
        WorldClockWidgetView(data: data, family: family)
            .frame(width: width, height: height)
            .background(data.theme.palette.bg)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(data.theme.palette.line, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.45), radius: 14, y: 6)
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
