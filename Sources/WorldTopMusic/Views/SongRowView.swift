import SwiftUI

struct SongRowView: View {
    let song: Song
    let preferredService: StreamingService
    let language: AppLanguage
    @ObservedObject var audioPlayer: AudioPreviewPlayer
    @ObservedObject var syncManager: StreamingSyncManager
    let onOpenStreamingOptions: () -> Void

    private var l10n: L10n { L10n(lang: language) }

    private var isCurrentSong: Bool {
        audioPlayer.currentSong?.id == song.id || syncManager.syncedSong?.id == song.id
    }

    var body: some View {
        HStack(spacing: 14) {
            Text("\(song.rank)")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(song.rank <= 3 ? .accentColor : .secondary)
                .frame(width: 30, alignment: .center)

            ZStack {
                AsyncImage(url: song.artworkURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure:
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.secondary.opacity(0.2))
                            .overlay(Image(systemName: "music.note").foregroundColor(.secondary))
                    default:
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.secondary.opacity(0.15))
                    }
                }
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                if song.previewURL != nil {
                    Button {
                        audioPlayer.togglePlay(for: song)
                    } label: {
                        Image(systemName: (audioPlayer.currentSong?.id == song.id && audioPlayer.isPlaying) ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 26))
                            .foregroundStyle(.white, Color.black.opacity(0.65))
                            .shadow(radius: 2)
                    }
                    .buttonStyle(.plain)
                    .help(
                        (audioPlayer.currentSong?.id == song.id && audioPlayer.isPlaying)
                            ? l10n.t("Pausar vista previa", "Pause preview")
                            : l10n.t("Escuchar vista previa gratis (30s)", "Play free 30s preview")
                    )
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(song.title)
                    .font(.headline)
                    .lineLimit(1)

                Text(song.artist)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(song.genre)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.secondary.opacity(0.15))
                        .clipShape(Capsule())

                    if !song.album.isEmpty {
                        Text(song.album)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
            }

            Spacer()

            HStack(spacing: 8) {
                Button {
                    audioPlayer.stop()
                    syncManager.playInService(preferredService, song: song)
                } label: {
                    Label(
                        l10n.t("Reproducir en \(preferredService.rawValue)", "Play in \(preferredService.rawValue)"),
                        systemImage: preferredService.systemImage
                    )
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(preferredService.brandColor.opacity(0.16))
                    .foregroundColor(preferredService.brandColor)
                    .clipShape(RoundedRectangle(cornerRadius: 7))
                }
                .buttonStyle(.plain)
                .help(l10n.t(
                    "Sincronizar y reproducir en \(preferredService.rawValue) (\(preferredService.badgeText(in: language)))",
                    "Sync and play in \(preferredService.rawValue) (\(preferredService.badgeText(in: language)))"
                ))

                Button {
                    onOpenStreamingOptions()
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 18))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .help(l10n.t("Elegir servicio de streaming (Gratis o Pago)", "Choose streaming service (Free or Paid)"))
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(isCurrentSong ? Color.accentColor.opacity(0.08) : Color.clear)
        )
    }
}
