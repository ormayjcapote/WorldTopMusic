import SwiftUI

struct ContentView: View {
    @StateObject private var chartService = ChartService()
    @StateObject private var audioPlayer = AudioPreviewPlayer()
    @StateObject private var syncManager = StreamingSyncManager()

    @AppStorage("preferredStreamingService") private var preferredServiceRaw: String = StreamingService.spotify.rawValue
    @AppStorage("appTheme") private var appThemeRaw: String = AppTheme.system.rawValue
    @AppStorage("appLanguage") private var appLanguageRaw: String = AppLanguage.es.rawValue
    @AppStorage("selectedChartType") private var selectedChartTypeRaw: String = ChartType.top10Songs.rawValue

    @State private var selectedCountry: Country = Country.allCountries.first!
    @State private var selectedRegion: Region = .all
    @State private var countrySearchText = ""
    @State private var streamingTierFilter: StreamingTier = .all
    @State private var songForSheet: Song?
    @State private var showDonateSheet = false

    private var appTheme: AppTheme {
        AppTheme(rawValue: appThemeRaw) ?? .system
    }

    private var appLanguage: AppLanguage {
        AppLanguage(rawValue: appLanguageRaw) ?? .es
    }

    private var l10n: L10n { L10n(lang: appLanguage) }

    private var selectedChartType: Binding<ChartType> {
        Binding(
            get: { ChartType(rawValue: selectedChartTypeRaw) ?? .top10Songs },
            set: { selectedChartTypeRaw = $0.rawValue }
        )
    }

    private var preferredService: Binding<StreamingService> {
        Binding(
            get: { StreamingService(rawValue: preferredServiceRaw) ?? .spotify },
            set: { preferredServiceRaw = $0.rawValue }
        )
    }

    private var filteredCountries: [Country] {
        Country.allCountries.filter { country in
            let matchesRegion = (selectedRegion == .all || country.region == selectedRegion)
            let matchesSearch = countrySearchText.isEmpty ||
                country.nameES.localizedCaseInsensitiveContains(countrySearchText) ||
                country.nameEN.localizedCaseInsensitiveContains(countrySearchText) ||
                country.id.localizedCaseInsensitiveContains(countrySearchText)
            return matchesRegion && matchesSearch
        }
    }

    private var availableServicesForPicker: [StreamingService] {
        switch streamingTierFilter {
        case .all:
            return StreamingService.allCases
        case .free:
            return StreamingService.freeServices
        case .paid:
            return StreamingService.paidServices
        }
    }

    private var fetchKey: String {
        "\(selectedCountry.id)-\(selectedChartTypeRaw)-\(appLanguageRaw)"
    }

    var body: some View {
        NavigationSplitView {
            VStack(spacing: 0) {
                Picker(l10n.t("Región", "Region"), selection: $selectedRegion) {
                    ForEach(Region.allCases) { region in
                        Text(region.title(in: appLanguage)).tag(region)
                    }
                }
                .pickerStyle(.menu)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)

                List(filteredCountries, selection: $selectedCountry) { country in
                    HStack(spacing: 8) {
                        Text(country.flag)
                            .font(.title3)
                        Text(country.name(in: appLanguage))
                            .font(.body)
                        Spacer()
                        Text(country.id.uppercased())
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .tag(country)
                    .padding(.vertical, 2)
                }
                .listStyle(.sidebar)

                Divider()

                Button {
                    showDonateSheet = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.pink)
                        Text(l10n.t("Donar por PayPal", "Donate via PayPal"))
                            .font(.caption.weight(.semibold))
                        Spacer()
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(l10n.t(
                    "Apoyar al desarrollador vía PayPal (ormayjcapote@gmail.com)",
                    "Support the developer via PayPal (ormayjcapote@gmail.com)"
                ))
            }
            .searchable(
                text: $countrySearchText,
                placement: .sidebar,
                prompt: l10n.t("Buscar país...", "Search country...")
            )
            .navigationSplitViewColumnWidth(min: 210, ideal: 240, max: 300)
        } detail: {
            VStack(spacing: 0) {
                headerBar

                Divider()

                if chartService.isLoading {
                    Spacer()
                    ProgressView(l10n.t(
                        "Cargando \(selectedChartType.wrappedValue.title(in: appLanguage)) de \(selectedCountry.name(in: appLanguage))...",
                        "Loading \(selectedChartType.wrappedValue.title(in: appLanguage)) for \(selectedCountry.name(in: appLanguage))..."
                    ))
                    .controlSize(.large)
                    Spacer()
                } else if let error = chartService.errorMessage {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "wifi.exclamationmark")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary)
                        Text(error)
                            .foregroundColor(.secondary)
                        Button(l10n.t("Reintentar", "Retry")) {
                            Task {
                                await chartService.fetchChart(
                                    selectedChartType.wrappedValue,
                                    for: selectedCountry,
                                    language: appLanguage,
                                    forceRefresh: true
                                )
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    Spacer()
                } else {
                    List(chartService.songs) { song in
                        SongRowView(
                            song: song,
                            preferredService: preferredService.wrappedValue,
                            language: appLanguage,
                            audioPlayer: audioPlayer,
                            syncManager: syncManager,
                            onOpenStreamingOptions: {
                                songForSheet = song
                            }
                        )
                        .listRowSeparator(.visible)
                    }
                    .listStyle(.inset)
                }

                if let playingSong = audioPlayer.currentSong {
                    Divider()
                    miniPlayerBar(for: playingSong)
                } else if let syncedSong = syncManager.syncedSong, let syncedService = syncManager.syncedService {
                    Divider()
                    syncedPlayerBar(for: syncedSong, service: syncedService)
                }
            }
        }
        .preferredColorScheme(appTheme.colorScheme)
        .frame(minWidth: 920, minHeight: 600)
        .task(id: fetchKey) {
            await chartService.fetchChart(
                selectedChartType.wrappedValue,
                for: selectedCountry,
                language: appLanguage
            )
        }
        .onChange(of: streamingTierFilter) { _ in
            if !availableServicesForPicker.contains(preferredService.wrappedValue),
               let first = availableServicesForPicker.first {
                preferredServiceRaw = first.rawValue
            }
        }
        .sheet(item: $songForSheet) { song in
            StreamingSheetView(
                song: song,
                language: appLanguage,
                audioPlayer: audioPlayer,
                syncManager: syncManager
            )
            .preferredColorScheme(appTheme.colorScheme)
        }
        .sheet(isPresented: $showDonateSheet) {
            DonateSheetView(language: appLanguage)
                .preferredColorScheme(appTheme.colorScheme)
        }
    }

    private var headerBar: some View {
        VStack(spacing: 10) {
            // Top Row: Country Title + Theme + Language + Donate + Refresh
            HStack(spacing: 12) {
                HStack(spacing: 10) {
                    Text(selectedCountry.flag)
                        .font(.system(size: 30))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(selectedChartType.wrappedValue.title(in: appLanguage)) — \(selectedCountry.name(in: appLanguage))")
                            .font(.title3.bold())
                            .lineLimit(1)
                        Text(l10n.t("Rankings oficiales en tiempo real", "Official real-time music charts"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                // Theme switcher (System / Light / Dark)
                Picker("", selection: $appThemeRaw) {
                    ForEach(AppTheme.allCases) { theme in
                        Label(theme.title(in: appLanguage), systemImage: theme.systemImage)
                            .tag(theme.rawValue)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 112)
                .help(l10n.t("Cambiar tema (Claro / Oscuro / Sistema)", "Switch theme (Light / Dark / System)"))

                // Language switcher (ES / EN)
                Picker("", selection: $appLanguageRaw) {
                    ForEach(AppLanguage.allCases) { lang in
                        Text(lang.displayName).tag(lang.rawValue)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 78)
                .help(l10n.t("Cambiar idioma (Español / English)", "Switch language (Español / English)"))

                Button {
                    showDonateSheet = true
                } label: {
                    Label(l10n.t("Donar", "Donate"), systemImage: "heart.fill")
                        .font(.caption.bold())
                        .foregroundColor(.pink)
                }
                .buttonStyle(.bordered)
                .help(l10n.t("Apoyar al desarrollador por PayPal", "Support the developer via PayPal"))

                Button {
                    Task {
                        await chartService.fetchChart(
                            selectedChartType.wrappedValue,
                            for: selectedCountry,
                            language: appLanguage,
                            forceRefresh: true
                        )
                    }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .help(l10n.t("Actualizar lista", "Refresh chart"))
            }

            // Second Row: Chart List Selector + Streaming Tier + Favorite Streaming Service
            HStack(spacing: 12) {
                HStack(spacing: 6) {
                    Image(systemName: "chart.bar.fill")
                        .foregroundColor(.accentColor)
                        .font(.caption)
                    Text(l10n.t("Lista:", "Chart:"))
                        .font(.caption.bold())
                        .foregroundColor(.secondary)
                    Picker("", selection: selectedChartType) {
                        ForEach(ChartType.allCases) { chart in
                            Text(chart.title(in: appLanguage)).tag(chart)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 195)
                }

                Spacer()

                Picker("", selection: $streamingTierFilter) {
                    ForEach(StreamingTier.allCases) { tier in
                        Text(tier.title(in: appLanguage)).tag(tier)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 175)

                HStack(spacing: 6) {
                    Text(l10n.t("App:", "App:"))
                        .font(.caption.bold())
                        .foregroundColor(.secondary)
                    Picker("", selection: preferredService) {
                        ForEach(availableServicesForPicker) { service in
                            Text(service.rawValue).tag(service)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 145)
                }
                .help(l10n.t(
                    "Tu app de streaming favorita para reproducción sincronizada",
                    "Your favorite streaming app for synchronized playback"
                ))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
    }

    private func miniPlayerBar(for song: Song) -> some View {
        HStack(spacing: 12) {
            AsyncImage(url: song.artworkURL) { phase in
                if case .success(let image) = phase {
                    image.resizable().aspectRatio(contentMode: .fill)
                } else {
                    RoundedRectangle(cornerRadius: 6).fill(Color.secondary.opacity(0.2))
                }
            }
            .frame(width: 40, height: 40)
            .clipShape(RoundedRectangle(cornerRadius: 6))

            VStack(alignment: .leading, spacing: 2) {
                Text(song.title)
                    .font(.subheadline.bold())
                    .lineLimit(1)
                Text("\(song.artist) • \(l10n.t("Vista previa gratis (30s)", "Free preview (30s)"))")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Button {
                audioPlayer.togglePlay(for: song)
            } label: {
                Image(systemName: audioPlayer.isPlaying ? "pause.fill" : "play.fill")
                    .font(.title3)
            }
            .buttonStyle(.plain)

            Button {
                audioPlayer.stop()
                syncManager.playInService(preferredService.wrappedValue, song: song)
            } label: {
                Label(
                    l10n.t("Abrir en \(preferredService.wrappedValue.rawValue)", "Open in \(preferredService.wrappedValue.rawValue)"),
                    systemImage: preferredService.wrappedValue.systemImage
                )
                .font(.caption.bold())
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)

            Button {
                audioPlayer.stop()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
            .help(l10n.t("Cerrar reproductor", "Close player"))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.regularMaterial)
    }

    private func syncedPlayerBar(for song: Song, service: StreamingService) -> some View {
        HStack(spacing: 12) {
            AsyncImage(url: song.artworkURL) { phase in
                if case .success(let image) = phase {
                    image.resizable().aspectRatio(contentMode: .fill)
                } else {
                    RoundedRectangle(cornerRadius: 6).fill(Color.secondary.opacity(0.2))
                }
            }
            .frame(width: 40, height: 40)
            .clipShape(RoundedRectangle(cornerRadius: 6))

            VStack(alignment: .leading, spacing: 2) {
                Text(song.title)
                    .font(.subheadline.bold())
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Image(systemName: service.systemImage)
                        .foregroundColor(service.brandColor)
                        .font(.caption)
                    Text(l10n.t("Sincronizado con \(service.rawValue)", "Synced with \(service.rawValue)"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            if syncManager.supportsNativeRemoteControls {
                HStack(spacing: 14) {
                    Button {
                        syncManager.previousTrackInNativeApp()
                    } label: {
                        Image(systemName: "backward.fill")
                    }
                    .buttonStyle(.plain)
                    .help(l10n.t("Anterior en \(service.rawValue)", "Previous in \(service.rawValue)"))

                    Button {
                        syncManager.togglePlayPauseInNativeApp()
                    } label: {
                        Image(systemName: "playpause.fill")
                            .font(.title3)
                    }
                    .buttonStyle(.plain)
                    .help(l10n.t("Reproducir / Pausar en \(service.rawValue)", "Play / Pause in \(service.rawValue)"))

                    Button {
                        syncManager.nextTrackInNativeApp()
                    } label: {
                        Image(systemName: "forward.fill")
                    }
                    .buttonStyle(.plain)
                    .help(l10n.t("Siguiente en \(service.rawValue)", "Next in \(service.rawValue)"))
                }
                .padding(.trailing, 8)
            }

            Button {
                syncManager.playInService(service, song: song)
            } label: {
                Text(l10n.t("Ir a \(service.rawValue)", "Go to \(service.rawValue)"))
                    .font(.caption.bold())
            }
            .buttonStyle(.bordered)
            .controlSize(.small)

            Button {
                syncManager.syncedSong = nil
                syncManager.syncedService = nil
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.regularMaterial)
    }
}
