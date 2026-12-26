import SwiftUI
import WidgetKit

@main
struct TUIWorldClockApp: App {
    // Every companion window edits the same city list and sees the same save result.
    @State private var preferences: ClockPreferences?
    @State private var loadError: String?
    @State private var saveError: String?
    @State private var savedAt: Date?

    var body: some Scene {
        WindowGroup("TUI World Clock") {
            if let prefs = Binding($preferences) {
                CompanionAppView(prefs: prefs, saveError: $saveError, savedAt: $savedAt)
            } else if let loadError {
                ContentUnavailableView {
                    Label("Couldn’t load your cities", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(loadError)
                    Text(SharedClockStore.configURL.path).textSelection(.enabled)
                } actions: {
                    Button("Try again") { loadPreferences() }
                    Button("Show in Finder") {
                        NSWorkspace.shared.activateFileViewerSelecting([SharedClockStore.configURL])
                    }
                }
                .frame(minWidth: 480, minHeight: 300)
            } else {
                ProgressView().onAppear { loadPreferences() }
            }
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 820, height: 520)
    }

    private func loadPreferences() {
        do { preferences = try SharedClockStore.read() }
        catch { loadError = error.localizedDescription }
    }
}

private extension WidgetFamily {
    var previewLabel: String {
        switch self {
        case .systemSmall: "small"
        case .systemLarge: "large"
        default: "medium"
        }
    }
}

private extension Font {
    static func mono(_ size: CGFloat, _ weight: Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

private struct CompanionAppView: View {
    @Binding var prefs: ClockPreferences
    @Binding var saveError: String?
    @Binding var savedAt: Date?
    @State private var previewFamily: WidgetFamily = .systemMedium
    @State private var searchQuery: String = ""
    @State private var selectedSearchIndex: Int = 0
    @State private var hoveredCityID: String?
    @FocusState private var isSearchFocused: Bool

    private var palette: TUIPalette { prefs.theme.palette }

    // A nil result shows the active list. An empty array shows the no-match message.
    private var searchResults: [CityTimezone]? {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return nil }
        return Array(CityTimezone.search(query).lazy.filter { !$0.isNoneSentinel }.prefix(25))
    }

    var body: some View {
        TimelineView(.everyMinute) { context in
            let snapshot = WorldClockSnapshotData(
                date: context.date,
                cities: prefs.resolvedCities,
                timeFormat: prefs.timeFormat,
                theme: prefs.theme
            )

            VStack(spacing: 12) {
                HStack(spacing: 14) {
                    citiesPane(snapshot: snapshot)
                        .frame(minWidth: 260, idealWidth: 290, maxWidth: 320, maxHeight: .infinity)

                    previewPane(snapshot: snapshot)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                statusBar
            }
            .padding(.top, 28)
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
            .frame(minWidth: 660, minHeight: 450)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(palette.bg)
            .preferredColorScheme(prefs.theme.isLight ? .light : .dark)
        }
        .background {
            // Keyboard shortcuts (⌘K search, ⌘T theme, ⌘F 12h/24h)
            Group {
                Button("") { isSearchFocused = true }
                    .keyboardShortcut("k", modifiers: .command)
                Button("") { cycleTheme() }
                    .keyboardShortcut("t", modifiers: .command)
                Button("") { toggleTimeFormat() }
                    .keyboardShortcut("f", modifiers: .command)
            }
            .opacity(0)
            .frame(width: 0, height: 0)
        }
    }

    // MARK: - Left Pane: Cities Manager

    private func citiesPane(snapshot: WorldClockSnapshotData) -> some View {
        let results = searchResults
        let cities = snapshot.cities
        return AppTUIBox(title: "cities (\(cities.count))", palette: palette, isFocused: isSearchFocused) {
            VStack(spacing: 0) {
                searchBar(results ?? [])
                Rectangle().fill(palette.line).frame(height: 1)

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 0) {
                            if let results {
                                searchResultsList(results)
                            } else if cities.isEmpty {
                                emptyMessage("no cities — type above to add", padding: 28)
                            } else {
                                activeCitiesList(snapshot: snapshot)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    // Search and active cities keep distinct scroll identities.
                    .id(results == nil ? "active-cities-scroll" : "search-results-scroll")
                    .onChange(of: selectedSearchIndex) { _, index in
                        guard let results, results.indices.contains(index) else { return }
                        proxy.scrollTo("search-\(results[index].id)", anchor: .center)
                    }
                }
            }
        }
    }

    private func emptyMessage(_ text: String, padding: CGFloat) -> some View {
        Text(text)
            .font(.mono(11.5))
            .foregroundStyle(palette.faint)
            .padding(.vertical, padding)
    }

    private func stepSearch(_ offset: Int, count: Int) -> KeyPress.Result {
        guard count > 0 else { return .ignored }
        selectedSearchIndex = (selectedSearchIndex + offset + count) % count
        return .handled
    }

    private func searchBar(_ results: [CityTimezone]) -> some View {
        HStack(spacing: 8) {
            Text(isSearchFocused ? "›" : "/")
                .font(.mono(12, .bold))
                .foregroundStyle(isSearchFocused ? palette.accent : palette.faint)

            TextField("add / toggle city…", text: $searchQuery)
                .textFieldStyle(.plain)
                .font(.mono(12))
                .foregroundStyle(palette.fg)
                .focused($isSearchFocused)
                .onChange(of: searchQuery) { _, _ in selectedSearchIndex = 0 }
                .onKeyPress(.downArrow) { stepSearch(1, count: results.count) }
                .onKeyPress(.upArrow) { stepSearch(-1, count: results.count) }
                .onKeyPress(.escape) {
                    if searchQuery.isEmpty { isSearchFocused = false }
                    else { searchQuery = "" }
                    return .handled
                }
                .onSubmit {
                    guard results.indices.contains(selectedSearchIndex) else { return }
                    toggleCity(results[selectedSearchIndex])
                }

            if !searchQuery.isEmpty {
                Button {
                    searchQuery = ""
                } label: {
                    Text("×")
                        .font(.mono(12, .medium))
                        .foregroundStyle(palette.dim)
                }
                .buttonStyle(.plain)
            } else {
                Text("⌘K")
                    .font(.mono(10))
                    .foregroundStyle(palette.faint)
            }
        }
        .padding(.horizontal, 10)
        .frame(height: 34)
    }

    @ViewBuilder
    private func searchResultsList(_ results: [CityTimezone]) -> some View {
        if results.isEmpty {
            emptyMessage("no matching timezone", padding: 24)
        } else {
            ForEach(Array(results.enumerated()), id: \.element.id) { index, city in
                let alreadyAdded = prefs.cityIDs.contains(city.id)
                let isSelected = index == selectedSearchIndex

                Button {
                    selectedSearchIndex = index
                    toggleCity(city)
                } label: {
                    HStack(spacing: 8) {
                        Text(isSelected ? "›" : " ")
                            .font(.mono(11, .bold))
                            .foregroundStyle(palette.accent)
                            .frame(width: 8, alignment: .leading)

                        Text(city.code)
                            .font(.mono(11, .semibold))
                            .foregroundStyle(alreadyAdded ? palette.accent : (isSelected ? palette.fg : palette.dim))
                            .frame(width: 28, alignment: .leading)

                        Text(city.name)
                            .font(.mono(12, isSelected ? .medium : .regular))
                            .foregroundStyle(palette.fg)
                            .lineLimit(1)

                        Spacer(minLength: 4)

                        Text(alreadyAdded ? "✓" : "+")
                            .font(.mono(11, .semibold))
                            .foregroundStyle(alreadyAdded ? palette.accent : palette.dim)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(isSelected ? palette.bg2 : Color.clear)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .id("search-\(city.id)")
                .onHover { hovering in
                    if hovering {
                        selectedSearchIndex = index
                    }
                }
            }
        }
    }

    private func activeCitiesList(snapshot: WorldClockSnapshotData) -> some View {
        ForEach(Array(snapshot.cities.enumerated()), id: \.element.id) { index, city in
            let row = ClockFormatting.makeRow(
                for: city, at: snapshot.date, localTimeZone: snapshot.localTimeZone, timeFormat: snapshot.timeFormat
            )
            let isHovered = hoveredCityID == city.id

            HStack(spacing: 8) {
                Text("\(index + 1)")
                    .font(.mono(10.5))
                    .foregroundStyle(index < previewFamily.cityLimit ? palette.faint : palette.dim.opacity(0.4))
                    .frame(width: 14, alignment: .trailing)

                Text(city.name)
                    .font(.mono(12, row.isLocal ? .semibold : .regular))
                    .foregroundStyle(row.isLocal ? palette.accent : palette.fg)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Spacer(minLength: 4)

                if isHovered {
                    HStack(spacing: 6) {
                        moveButton(city, offset: -1, enabled: index > 0)
                        moveButton(city, offset: 1, enabled: index + 1 < snapshot.cities.count)
                        Button { removeCity(city) } label: {
                            Text("×").foregroundStyle(palette.dim)
                        }
                        .help("Remove \(city.name)")
                    }
                    .buttonStyle(.plain)
                    .font(.mono(12, .semibold))
                } else {
                    Text(row.fullTimeString)
                        .font(.mono(11.5, .medium))
                        .monospacedDigit()
                        .foregroundStyle(palette.dim)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(isHovered ? palette.bg2 : Color.clear)
            .contentShape(Rectangle())
            .onHover { hovering in
                hoveredCityID = hovering ? city.id : (hoveredCityID == city.id ? nil : hoveredCityID)
            }
        }
    }

    private func moveButton(_ city: CityTimezone, offset: Int, enabled: Bool) -> some View {
        Button {
            if prefs.move(cityID: city.id, offset: offset) { persistAndReload() }
        } label: {
            Text(offset < 0 ? "↑" : "↓")
                .foregroundStyle(enabled ? palette.dim : palette.faint.opacity(0.35))
        }
        .disabled(!enabled)
        .help(offset < 0 ? "Move up" : "Move down")
    }

    // MARK: - Right Pane: Responsive Live Preview

    private func previewPane(snapshot: WorldClockSnapshotData) -> some View {
        AppTUIBox(title: "preview", palette: palette, isFocused: false) {
            VStack(spacing: 0) {
                // Size selector tabs
                HStack(spacing: 12) {
                    ForEach(WidgetFamily.clockFamilies, id: \.self) { family in
                        let selected = previewFamily == family
                        Button {
                            previewFamily = family
                        } label: {
                            Text(family.previewLabel)
                                .font(.mono(11, selected ? .semibold : .regular))
                                .foregroundStyle(selected ? palette.accent : palette.dim)
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                    Text("top \(previewFamily.cityLimit) cities")
                        .font(.mono(10))
                        .foregroundStyle(palette.faint)
                }
                .padding(.horizontal, 14)
                .frame(height: 34)

                Rectangle().fill(palette.line).frame(height: 1)

                GeometryReader { proxy in
                    ScrollView([.vertical, .horizontal], showsIndicators: false) {
                        WorldClockPreview(
                            data: snapshot, family: previewFamily, shadowOpacity: prefs.theme.isLight ? 0.10 : 0.45
                        )
                        .padding(24)
                        .frame(minWidth: proxy.size.width, minHeight: proxy.size.height)
                    }
                }
            }
        }
    }

    // MARK: - Bottom Status Bar

    private var statusBar: some View {
        HStack(spacing: 14) {
            Button { cycleTheme() } label: {
                HStack(spacing: 4) {
                    Text("theme:")
                        .foregroundStyle(palette.faint)
                    Text(prefs.theme.displayName.lowercased())
                        .foregroundStyle(palette.accent)
                }
            }
            .buttonStyle(.plain)

            Button { toggleTimeFormat() } label: {
                HStack(spacing: 4) {
                    Text("fmt:")
                        .foregroundStyle(palette.faint)
                    Text(prefs.timeFormat.shortLabel)
                        .foregroundStyle(palette.fg)
                }
            }
            .buttonStyle(.plain)

            Button { resetDefaults() } label: {
                Text("reset")
                    .foregroundStyle(palette.dim)
            }
            .buttonStyle(.plain)

            Spacer()

            if let saveError {
                Button("Save failed · Retry") { persistAndReload() }
                    .foregroundStyle(.orange)
                    .help(saveError)
                    .accessibilityHint(saveError)
            } else if let savedAt {
                Text("✓ saved")
                    .foregroundStyle(palette.accent)
                    .task(id: savedAt) {
                        do { try await Task.sleep(for: .seconds(1.5)) } catch { return }
                        if self.savedAt == savedAt { self.savedAt = nil }
                    }
            } else {
                Text("⌘K add · ⌘T theme · ⌘F 12h/24h")
                    .foregroundStyle(palette.faint)
            }
        }
        .font(.mono(11))
        .padding(.horizontal, 4)
    }

    // MARK: - Actions (Auto-persist & Sync to WidgetKit)

    private func persistAndReload() {
        do {
            try SharedClockStore.save(prefs)
            saveError = nil
            savedAt = .now
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            savedAt = nil
            saveError = error.localizedDescription
        }
    }

    private func toggleCity(_ city: CityTimezone) {
        // Stored IDs are normalized on load. Search and default entries already carry canonical IDs.
        if prefs.cityIDs.contains(city.id) {
            removeCity(city)
        } else {
            prefs.cityIDs.append(city.id)
            persistAndReload()
        }
    }

    private func removeCity(_ city: CityTimezone) {
        prefs.cityIDs.removeAll { $0 == city.id }
        persistAndReload()
    }

    private func cycleTheme() {
        let all = TUIThemeID.allCases
        if let idx = all.firstIndex(of: prefs.theme) {
            prefs.theme = all[(idx + 1) % all.count]
            persistAndReload()
        }
    }

    private func toggleTimeFormat() {
        prefs.timeFormat = (prefs.timeFormat == .twelveHour) ? .twentyFourHour : .twelveHour
        persistAndReload()
    }

    private func resetDefaults() {
        prefs = ClockPreferences()
        searchQuery = ""
        persistAndReload()
    }
}

// MARK: - App TUI Box

private struct AppTUIBox<Content: View>: View {
    let title: String
    let palette: TUIPalette
    let isFocused: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack(alignment: .topLeading) {
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(isFocused ? palette.accent : palette.line2, lineWidth: 1)
                    .padding(.top, 6)

                Text(title)
                    .font(.mono(10.5))
                    .padding(.horizontal, 6)
                    .foregroundStyle(.clear)
                    .background(Color.black)
                    .blendMode(.destinationOut)
                    .padding(.leading, 10)
                    .frame(height: 12)
            }
            .compositingGroup()

            VStack(spacing: 0) {
                HStack {
                    Text(title)
                        .font(.mono(10.5))
                        .foregroundStyle(isFocused ? palette.accent : palette.dim)
                        .padding(.horizontal, 6)
                    Spacer()
                }
                .padding(.horizontal, 10)
                .frame(height: 12)

                content()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.top, 2)
            }
        }
    }
}
