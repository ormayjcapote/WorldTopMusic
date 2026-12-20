import SwiftUI

struct StreamingSheetView: View {
    let song: Song
    let language: AppLanguage
    @ObservedObject var audioPlayer: AudioPreviewPlayer
    @ObservedObject var syncManager: StreamingSyncManager
    @Environment(\.dismiss) private var dismiss

    private var l10n: L10n { L10n(lang: language) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                AsyncImage(url: song.artworkURL) { phase in
                    if case .success(let image) = phase {
                        image.resizable().aspectRatio(contentMode: .fill)
                    } else {
                        RoundedRectangle(cornerRadius: 8).fill(Color.secondary.opacity(0.2))
                    }
                }
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 2) {
                    Text(song.title)
                        .font(.headline)
                        .lineLimit(1)
                    Text(song.artist)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Button(l10n.t("Cerrar", "Close")) {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
            }

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Label(
                            l10n.t(
                                "Escuchar Gratis (\(StreamingService.freeServices.count + (song.previewURL != nil ? 1 : 0)))",
                                "Listen for Free (\(StreamingService.freeServices.count + (song.previewURL != nil ? 1 : 0)))"
                            ),
                            systemImage: "gift.fill"
                        )
                        .font(.subheadline.bold())
                        .foregroundColor(.green)

                        if song.previewURL != nil {
                            Button {
                                audioPlayer.togglePlay(for: song)
                            } label: {
                                HStack {
                                    Image(systemName: (audioPlayer.currentSong?.id == song.id && audioPlayer.isPlaying) ? "pause.fill" : "play.fill")
                                        .frame(width: 24)
                                    Text(l10n.t("Vista previa integrada (30 seg)", "Built-in preview (30 sec)"))
                                        .fontWeight(.medium)
                                    Spacer()
                                    Text(l10n.t("En la app", "In-app"))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding(10)
                                .background(Color.green.opacity(0.12))
                                .foregroundColor(.primary)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }

                        ForEach(StreamingService.freeServices) { service in
                            serviceButton(service)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Label(
                            l10n.t(
                                "Servicios de Pago / Suscripción (\(StreamingService.paidServices.count))",
                                "Paid / Subscription Services (\(StreamingService.paidServices.count))"
                            ),
                            systemImage: "crown.fill"
                        )
                        .font(.subheadline.bold())
                        .foregroundColor(.orange)

                        ForEach(StreamingService.paidServices) { service in
                            serviceButton(service)
                        }
                    }
                }
                .padding(.trailing, 4)
            }
        }
        .padding(20)
        .frame(width: 440, height: 540)
    }

    private func serviceButton(_ service: StreamingService) -> some View {
        Button {
            audioPlayer.stop()
            syncManager.playInService(service, song: song)
            dismiss()
        } label: {
            HStack {
                Image(systemName: service.systemImage)
                    .foregroundColor(service.brandColor)
                    .frame(width: 24)

                Text(service.rawValue)
                    .fontWeight(.medium)

                Spacer()

                Text(service.badgeText(in: language))
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(service.brandColor.opacity(0.14))
                    .foregroundColor(service.brandColor)
                    .clipShape(Capsule())

                Image(systemName: "arrow.up.right.square")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(Color.secondary.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }
}
