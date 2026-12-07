import AVFoundation
import AVKit
import Foundation
import Observation

@Observable
final class VideoPlayerManager {
    var player: AVPlayer?
    var errorMessage: String?
    var isBuffering = false
    var isPiPSupported: Bool {
        AVPictureInPictureController.isPictureInPictureSupported()
    }

    private var currentItem: MediaItem?
    private var progressStore: ProgressStore?
    private var timeObserverToken: Any?
    private var statusObservation: NSKeyValueObservation?

    func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .moviePlayback, options: [.allowAirPlay])
            try session.setActive(true)
        } catch {
            errorMessage = "Could not configure audio playback: \(error.localizedDescription)"
        }
    }

    func load(item: MediaItem, progressStore: ProgressStore) {
        cleanup()
        self.currentItem = item
        self.progressStore = progressStore
        self.errorMessage = nil

        guard let streamURL = item.streamURL, streamURL.scheme?.lowercased() == "https" else {
            self.errorMessage = "This title does not have a valid HTTPS stream URL."
            return
        }

        configureAudioSession()

        let asset = AVURLAsset(url: streamURL)
        let playerItem = AVPlayerItem(asset: asset)
        let avPlayer = AVPlayer(playerItem: playerItem)
        avPlayer.allowsExternalPlayback = true

        statusObservation = playerItem.observe(\.status, options: [.new, .initial]) { [weak self] observedItem, _ in
            Task { @MainActor in
                guard let self else { return }
                switch observedItem.status {
                case .failed:
                    self.isBuffering = false
                    self.errorMessage = observedItem.error?.localizedDescription ?? "Stream playback failed."
                case .readyToPlay:
                    self.isBuffering = false
                    if let saved = progressStore.progress(for: item.id),
                       !saved.isCompleted,
                       saved.positionSeconds > 5 {
                        let target = CMTime(seconds: saved.positionSeconds, preferredTimescale: 600)
                        avPlayer.seek(to: target, toleranceBefore: .seconds(2), toleranceAfter: .seconds(2))
                    }
                    avPlayer.play()
                default:
                    self.isBuffering = true
                }
            }
        }

        let interval = CMTime(seconds: 10, preferredTimescale: 600)
        timeObserverToken = avPlayer.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self,
                  let media = self.currentItem,
                  let store = self.progressStore,
                  let duration = avPlayer.currentItem?.duration.seconds,
                  duration.isFinite, duration > 0 else { return }
            let currentSec = max(0, time.seconds)
            if currentSec.isFinite {
                store.recordProgress(mediaId: media.id, position: currentSec, duration: duration)
            }
        }

        self.player = avPlayer
    }

    func cleanup() {
        if let token = timeObserverToken, let player {
            player.removeTimeObserver(token)
        }
        timeObserverToken = nil
        statusObservation?.invalidate()
        statusObservation = nil

        if let media = currentItem,
           let store = progressStore,
           let player,
           let duration = player.currentItem?.duration.seconds,
           duration.isFinite, duration > 0 {
            let currentSec = max(0, player.currentTime().seconds)
            if currentSec.isFinite && currentSec > 2 {
                store.recordProgress(mediaId: media.id, position: currentSec, duration: duration)
            }
        }

        player?.pause()
        player = nil
        isBuffering = false
    }
}
