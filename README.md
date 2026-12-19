# TUI World Clock

A minimal, native macOS WidgetKit world clock with terminal box-border aesthetics, configurable 12h/24h time, and zero background daemon overhead.

![Dark 12-Hour Showcase](docs/previews/showcase-dark-12h.png)

![Themes 24-Hour Showcase](docs/previews/showcase-themes-24h.png)

## Features

- **Intuitive & Uncluttered** — just cities, relative offsets (`-6h`, `±0h`), optional day-shift markers (`+1d` / `-1d`), and crisp tabular times inside a single TUI box border.
- **Native macOS WidgetKit** — Small (4 zones), Medium (up to 6 zones), and Large (up to 8 zones) styled with native SF Pro + tabular numerals, adapting automatically to macOS Dimmed / Clear Liquid Glass desktop styles (`widgetRenderingMode`), plus VoiceOver labels.
- **Companion App + Auto-Sync** — click any placed widget (or open **TUI World Clock**) to search/toggle cities (`⌘K`, arrow keys + `Enter`), reorder/remove, toggle `12h`/`24h` (`⌘F`), and cycle all 9 themes (`⌘T`) with live `small` / `medium` / `large` previews. Changes sync automatically to all Desktop widgets.
- **Zero Background Daemon** — pre-generates 60 exact `:00`-aligned minute timeline entries per batch (~1 extension wakeup/hour).
- **Zero Dependencies** — pure Swift 6 (`SwiftUI`, `WidgetKit`, `Foundation`) with strict concurrency and warnings-as-errors.

## Requirements

- macOS 14.0 (Sonoma) or later
- Xcode 16+ (to build from source)

## Build & Install

```bash
# Run unit tests
make test

# Build and install to /Applications
make install
open /Applications/TUIWorldClock.app
```

After launching once to register the WidgetKit extension:
1. Right-click Desktop → **Edit Widgets…** → **TUI World Clock**
2. Click a placed widget to choose cities, 12h/24h, and theme in the companion app. All widgets share the same list. If a save fails, use **Retry** before quitting.
3. Quit the host app — widgets run natively via WidgetKit

## Packaging a Release

```bash
# Ad-hoc universal ZIP + DMG + SHA256SUMS.txt
make release

# Signed & notarized universal release
CODESIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
DEVELOPMENT_TEAM="TEAMID" \
NOTARY_PROFILE="notary-profile" \
VERSION="1.0.0" \
make release
```

## License

MIT — see [LICENSE](LICENSE).
