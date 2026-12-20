import AVFoundation
import Foundation

@MainActor
final class AudioPreviewPlayer: ObservableObject {
    @Published var currentSong: Song?
    @Published var isPlaying = false

    private var player: AVPlayer?
    private var endObserver: NSObjectProtocol?

    func togglePlay(for song: Song) {
        if currentSong?.id == song.id {
            if isPlaying {
                player?.pause()
                isPlaying = false
            } else {
                player?.play()
                isPlaying = true
            }
            return
        }

        play(song: song)
    }

    func play(song: Song) {
        guard let url = song.previewURL else { return }

        stop()

        let playerItem = AVPlayerItem(url: url)
        let newPlayer = AVPlayer(playerItem: playerItem)
        self.player = newPlayer
        self.currentSong = song
        self.isPlaying = true

        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: playerItem,
            queue: .main
        ) { [weak self] _ in
            guard let strongSelf = self else { return }
            Task { @MainActor in
                strongSelf.isPlaying = false
                strongSelf.player?.seek(to: .zero)
            }
        }

        newPlayer.play()
    }

    func stop() {
        player?.pause()
        if let observer = endObserver {
            NotificationCenter.default.removeObserver(observer)
            endObserver = nil
        }
        player = nil
        isPlaying = false
        currentSong = nil
    }
}
