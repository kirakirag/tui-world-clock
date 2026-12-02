# TUI World Clock

A minimal, native macOS WidgetKit world clock with terminal box-border aesthetics, configurable 12h/24h time, and zero background daemon overhead.

![Dark 12-Hour Showcase](docs/previews/showcase-dark-12h.png)

![Themes 24-Hour Showcase](docs/previews/showcase-themes-24h.png)

## Features

- **Intuitive & Uncluttered** — just cities, relative offsets (`-6h`, `±0h`), optional day-shift markers (`+1d` / `-1d`), and crisp tabular times inside a single TUI box border.
- **Native macOS WidgetKit** — Small (3 zones), Medium (4 zones), and Large (6 zones) with macOS tinted/monochrome desktop rendering (`widgetRenderingMode`) and VoiceOver labels.
- **Companion App + Auto-Sync** — open **TUI World Clock** to search/toggle cities (`⌘K`, arrow keys + `Enter`), reorder/remove, toggle `12h`/`24h` (`⌘F`), toggle tinted **Liquid Glass** (`⌘G`), and cycle all 9 themes (`⌘T`) with live `small` / `medium` / `large` previews. Changes sync automatically to all Desktop widgets.
- **Per-Widget Overrides** (`AppIntentConfiguration`) — right-click any widget → **Edit Widget** to override cities, `12h`/`24h`, theme, or surface (`Solid` / `Liquid Glass`) per widget.
- **Zero Background Daemon** — pre-generates 60 exact `:00`-aligned minute timeline entries per batch (~1 extension wakeup/hour).
- **Zero Dependencies** — pure Swift 6 (`SwiftUI`, `WidgetKit`, `AppIntents`, `Foundation`) with strict concurrency and warnings-as-errors.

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
2. Right-click any placed widget → **Edit Widget** to choose cities, 12h/24h, and theme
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
