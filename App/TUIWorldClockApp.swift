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

private enum PreviewMode: String, CaseIterable, Identifiable {
    case small
    case medium
    case large

    var id: String { rawValue }

    var label: String { rawValue }
}

private struct CompanionAppView: View {
    @Binding var prefs: ClockPreferences
    @Binding var saveError: String?
    @Binding var savedAt: Date?
    @State private var previewMode: PreviewMode = .medium
    @State private var searchQuery: String = ""
    @State private var selectedSearchIndex: Int = 0
    @State private var hoveredCityID: String?
    @FocusState private var isSearchFocused: Bool

    private var palette: TUIPalette { prefs.theme.palette }

    private var activeCities: [CityTimezone] {
        prefs.resolvedCities
    }

    private var isSearching: Bool {
        !searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func isAdded(_ city: CityTimezone) -> Bool {
        let canonical = CityTimezone.canonicalID(for: city.id)
        return prefs.cityIDs.contains { CityTimezone.canonicalID(for: $0) == canonical }
    }

    private var searchResults: [CityTimezone] {
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return [] }
        return Array(CityTimezone.search(q).filter { !$0.isNoneSentinel }.prefix(25))
    }

    var body: some View {
        TimelineView(.everyMinute) { context in
            let snapshot = WorldClockSnapshotData(
                date: context.date,
                cities: activeCities,
                timeFormat: prefs.timeFormat,
                theme: prefs.theme
            )

            VStack(spacing: 12) {
                HStack(spacing: 14) {
                    citiesPane(at: context.date)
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

    private func citiesPane(at date: Date) -> some View {
        AppTUIBox(
            title: "cities (\(activeCities.count))",
            palette: palette,
            isFocused: isSearchFocused
        ) {
            VStack(spacing: 0) {
                // Search / add bar
                HStack(spacing: 8) {
                    Text(isSearchFocused ? "›" : "/")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(isSearchFocused ? palette.accent : palette.faint)

                    TextField("add / toggle city…", text: $searchQuery)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12, weight: .regular, design: .monospaced))
                        .foregroundStyle(palette.fg)
                        .focused($isSearchFocused)
                        .onChange(of: searchQuery) { _, _ in
                            selectedSearchIndex = 0
                        }
                        .onKeyPress(.downArrow) {
                            guard !searchResults.isEmpty else { return .ignored }
                            selectedSearchIndex = (selectedSearchIndex + 1) % searchResults.count
                            return .handled
                        }
                        .onKeyPress(.upArrow) {
                            guard !searchResults.isEmpty else { return .ignored }
                            selectedSearchIndex = (selectedSearchIndex - 1 + searchResults.count) % searchResults.count
                            return .handled
                        }
                        .onKeyPress(.escape) {
                            if !searchQuery.isEmpty {
                                searchQuery = ""
                                selectedSearchIndex = 0
                                return .handled
                            }
                            isSearchFocused = false
                            return .handled
                        }
                        .onSubmit {
                            guard searchResults.indices.contains(selectedSearchIndex) else { return }
                            toggleCity(searchResults[selectedSearchIndex])
                        }

                    if !searchQuery.isEmpty {
                        Button {
                            searchQuery = ""
                        } label: {
                            Text("×")
                                .font(.system(size: 12, weight: .medium, design: .monospaced))
                                .foregroundStyle(palette.dim)
                        }
                        .buttonStyle(.plain)
                    } else {
                        Text("⌘K")
                            .font(.system(size: 10, weight: .regular, design: .monospaced))
                            .foregroundStyle(palette.faint)
                    }
                }
                .padding(.horizontal, 10)
                .frame(height: 34)

                Rectangle()
                    .fill(palette.line)
                    .frame(height: 1)

                // Separate ScrollViews so search rows and active rows never collide
                if isSearching {
                    ScrollViewReader { scrollProxy in
                        ScrollView {
                            VStack(spacing: 0) {
                                searchResultsList
                            }
                            .padding(.vertical, 4)
                        }
                        .id("search-results-scroll")
                        .onChange(of: selectedSearchIndex) { _, newIndex in
                            guard searchResults.indices.contains(newIndex) else { return }
                            scrollProxy.scrollTo("search-\(searchResults[newIndex].id)", anchor: .center)
                        }
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 0) {
                            if activeCities.isEmpty {
                                Text("no cities — type above to add")
                                    .font(.system(size: 11.5, weight: .regular, design: .monospaced))
                                    .foregroundStyle(palette.faint)
                                    .padding(.vertical, 28)
                            } else {
                                activeCitiesList(at: date)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .id("active-cities-scroll")
                }
            }
        }
    }

    private var searchResultsList: some View {
        Group {
            if searchResults.isEmpty {
                Text("no matching timezone")
                    .font(.system(size: 11.5, weight: .regular, design: .monospaced))
                    .foregroundStyle(palette.faint)
                    .padding(.vertical, 24)
            } else {
                ForEach(Array(searchResults.enumerated()), id: \.element.id) { index, city in
                    let alreadyAdded = isAdded(city)
                    let isSelected = index == selectedSearchIndex

                    Button {
                        selectedSearchIndex = index
                        toggleCity(city)
                    } label: {
                        HStack(spacing: 8) {
                            Text(isSelected ? "›" : " ")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(palette.accent)
                                .frame(width: 8, alignment: .leading)

                            Text(city.code)
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundStyle(alreadyAdded ? palette.accent : (isSelected ? palette.fg : palette.dim))
                                .frame(width: 28, alignment: .leading)

                            Text(city.name)
                                .font(.system(size: 12, weight: isSelected ? .medium : .regular, design: .monospaced))
                                .foregroundStyle(palette.fg)
                                .lineLimit(1)

                            Spacer(minLength: 4)

                            Text(alreadyAdded ? "✓" : "+")
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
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
    }

    private func activeCitiesList(at date: Date) -> some View {
        ForEach(Array(activeCities.enumerated()), id: \.element.id) { index, city in
            let row = ClockFormatting.makeRow(
                for: city,
                at: date,
                localTimeZone: .autoupdatingCurrent,
                timeFormat: prefs.timeFormat
            )
            let isHovered = hoveredCityID == city.id

            HStack(spacing: 8) {
                Text("\(index + 1)")
                    .font(.system(size: 10.5, weight: .regular, design: .monospaced))
                    .foregroundStyle(index < previewCapacity ? palette.faint : palette.dim.opacity(0.4))
                    .frame(width: 14, alignment: .trailing)

                Text(city.name)
                    .font(.system(size: 12, weight: row.isLocal ? .semibold : .regular, design: .monospaced))
                    .foregroundStyle(row.isLocal ? palette.accent : palette.fg)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Spacer(minLength: 4)

                if isHovered {
                    HStack(spacing: 6) {
                        Button { moveCity(city, offset: -1) } label: {
                            Text("↑")
                                .foregroundStyle(index > 0 ? palette.dim : palette.faint.opacity(0.35))
                        }
                        .buttonStyle(.plain)
                        .disabled(index == 0)
                        .help("Move up")

                        Button { moveCity(city, offset: 1) } label: {
                            Text("↓")
                                .foregroundStyle(index < activeCities.count - 1 ? palette.dim : palette.faint.opacity(0.35))
                        }
                        .buttonStyle(.plain)
                        .disabled(index == activeCities.count - 1)
                        .help("Move down")

                        Button { removeCity(city) } label: {
                            Text("×")
                                .foregroundStyle(palette.dim)
                        }
                        .buttonStyle(.plain)
                        .help("Remove \(city.name)")
                    }
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                } else {
                    Text(row.fullTimeString)
                        .font(.system(size: 11.5, weight: .medium, design: .monospaced))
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

    // MARK: - Right Pane: Responsive Live Preview

    private func previewPane(snapshot: WorldClockSnapshotData) -> some View {
        AppTUIBox(title: "preview", palette: palette, isFocused: false) {
            VStack(spacing: 0) {
                // Size selector tabs
                HStack(spacing: 12) {
                    ForEach(PreviewMode.allCases) { mode in
                        let selected = previewMode == mode
                        Button {
                            previewMode = mode
                        } label: {
                            Text(mode.label)
                                .font(.system(size: 11, weight: selected ? .semibold : .regular, design: .monospaced))
                                .foregroundStyle(selected ? palette.accent : palette.dim)
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                    Text("top \(previewCapacity) cities")
                        .font(.system(size: 10, weight: .regular, design: .monospaced))
                        .foregroundStyle(palette.faint)
                }
                .padding(.horizontal, 14)
                .frame(height: 34)

                Rectangle()
                    .fill(palette.line)
                    .frame(height: 1)

                GeometryReader { proxy in
                    ScrollView([.vertical, .horizontal], showsIndicators: false) {
                        previewContent(snapshot: snapshot)
                            .frame(
                                minWidth: proxy.size.width,
                                minHeight: proxy.size.height
                            )
                    }
                }
            }
        }
    }

    private var previewCapacity: Int {
        switch previewMode {
        case .small: return 4
        case .medium: return 6
        case .large: return 8
        }
    }

    @ViewBuilder
    private func previewContent(snapshot: WorldClockSnapshotData) -> some View {
        switch previewMode {
        case .small:
            widgetCard(width: 170, height: 170) {
                WorldClockWidgetView(data: snapshot, family: .systemSmall)
            }
            .padding(24)

        case .medium:
            widgetCard(width: 360, height: 170) {
                WorldClockWidgetView(data: snapshot, family: .systemMedium)
            }
            .padding(24)

        case .large:
            widgetCard(width: 360, height: 360) {
                WorldClockWidgetView(data: snapshot, family: .systemLarge)
            }
            .padding(24)
        }
    }

    private func widgetCard<Content: View>(
        width: CGFloat,
        height: CGFloat,
        @ViewBuilder content: () -> Content
    ) -> some View {
        let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
        return content()
            .frame(width: width, height: height)
            .background(palette.bg)
            .clipShape(shape)
            .overlay(shape.strokeBorder(palette.line, lineWidth: 1))
            .shadow(color: .black.opacity(prefs.theme.isLight ? 0.10 : 0.45), radius: 14, y: 6)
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
        .font(.system(size: 11, weight: .regular, design: .monospaced))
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
        let canonical = CityTimezone.canonicalID(for: city.id)
        if isAdded(city) {
            prefs.cityIDs.removeAll { CityTimezone.canonicalID(for: $0) == canonical }
        } else {
            prefs.cityIDs.append(canonical)
        }
        prefs.normalize()
        persistAndReload()
    }

    private func removeCity(_ city: CityTimezone) {
        let canonical = CityTimezone.canonicalID(for: city.id)
        prefs.cityIDs.removeAll { CityTimezone.canonicalID(for: $0) == canonical }
        prefs.normalize()
        persistAndReload()
    }

    private func moveCity(_ city: CityTimezone, offset: Int) {
        guard prefs.move(cityID: city.id, offset: offset) else { return }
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
                    .font(.system(size: 10.5, weight: .regular, design: .monospaced))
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
                        .font(.system(size: 10.5, weight: .regular, design: .monospaced))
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
