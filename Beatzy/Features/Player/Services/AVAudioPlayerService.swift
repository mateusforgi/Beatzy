//
//  AVAudioPlayerService.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 26/04/2026.
//

import Foundation
import AVFoundation
import MediaPlayer
import Observation
import Combine

@MainActor
@Observable
final class AVAudioPlayerService: AudioPlayerService {
    private var player: AVPlayer?
    private var timeObserver: Any?
    private var endObserver: NSObjectProtocol?

    private var isSeeking = false
    private var seekChase = CMTime.zero

    var isPlaying: Bool = false
    var isLoading: Bool = false
    var currentTime: TimeInterval = 0
    var errorMessage: String?
    var currentSong: Song?

    private let songEndedSubject = PassthroughSubject<Void, Never>()
    var songEndedPublisher: AnyPublisher<Void, Never> {
        songEndedSubject.eraseToAnyPublisher()
    }

    private let duration: TimeInterval

    init(duration: TimeInterval = AppConstants.previewDuration) {
        self.duration = duration
        setupAudioSession()
    }

    func load(url: URL, song: Song) async throws {
        self.stop()
        isLoading = true
        errorMessage = nil
        currentSong = song
        let playerItem = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: playerItem)

        setupTimeObserver()
        setupEndObserver(for: playerItem)

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            var observer: NSKeyValueObservation?
            observer = playerItem.observe(\.status, options: [.new]) { item, _ in
                Task { @MainActor in
                    switch item.status {
                    case .readyToPlay:
                        self.isLoading = false
                        self.errorMessage = nil
                        observer?.invalidate()
                        continuation.resume()
                    case .failed:
                        self.stop()
                        self.isLoading = false
                        self.errorMessage = AudioPlayerError.loadFailed.localizedDescription
                        observer?.invalidate()
                        continuation.resume(throwing: AudioPlayerError.loadFailed)
                    case .unknown:
                        break
                    @unknown default:
                        break
                    }
                }
            }
        }
    }

    func play() {
        player?.play()
        isPlaying = true
        updateNowPlayingInfo()
    }

    func pause() {
        player?.pause()
        isPlaying = false
        updateNowPlayingInfo()
    }

    func stop() {
        pause()

        if let timeObserver = timeObserver {
            player?.removeTimeObserver(timeObserver)
            self.timeObserver = nil
        }

        if let endObserver = endObserver {
            NotificationCenter.default.removeObserver(endObserver)
            self.endObserver = nil
        }

        player?.replaceCurrentItem(with: nil)
        player = nil
        currentTime = 0
        isSeeking = false
        seekChase = .zero
        errorMessage = nil
        currentSong = nil

        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    func setupNowPlaying(title: String, artist: String, artwork: UIImage?) {
        var nowPlayingInfo = [String: Any]()
        nowPlayingInfo[MPMediaItemPropertyTitle] = title
        nowPlayingInfo[MPMediaItemPropertyArtist] = artist
        nowPlayingInfo[MPMediaItemPropertyPlaybackDuration] = duration

        if let artwork = artwork {
            nowPlayingInfo[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(
                boundsSize: artwork.size,
                requestHandler: { _ in artwork }
            )
        }

        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
    }

    func seek(to time: TimeInterval) async {
        currentTime = time
        let targetTime = CMTime(seconds: time, preferredTimescale: 600)

        if CMTimeCompare(targetTime, seekChase) != 0 {
            seekChase = targetTime
            if !isSeeking {
                isSeeking = true
                await seekToChase()
            }
        }
    }

    func getDuration() -> TimeInterval {
        player?.currentItem?.duration.seconds ?? 0
    }

    private func seekToChase() async {
        guard let player = player else { return }

        let seekTimeInProgress = seekChase
        await player.seek(to: seekTimeInProgress, toleranceBefore: .zero, toleranceAfter: .zero)

        if CMTimeCompare(seekTimeInProgress, seekChase) == 0 {
            isSeeking = false
            currentTime = seekChase.seconds
        } else {
            await seekToChase()
        }
    }

    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }

    private func setupTimeObserver() {
        let interval = CMTime(seconds: 0.1, preferredTimescale: 600)
        timeObserver = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { time in
            Task { @MainActor  [weak self]  in
                guard let self, !self.isSeeking else { return }
                self.currentTime = time.seconds
                self.updateNowPlayingInfo()
            }
        }
    }

    private func setupEndObserver(for item: AVPlayerItem) {
        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { notification in
            Task { @MainActor [weak self] in
                guard let self,
                      let currentItem = self.player?.currentItem,
                      currentItem == item
                else { return }

                self.pause()
                await self.seek(to: 0)
                self.songEndedSubject.send()
            }
        }
    }

    private func updateNowPlayingInfo() {
        guard var info = MPNowPlayingInfoCenter.default().nowPlayingInfo else { return }
        info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = currentTime
        info[MPMediaItemPropertyPlaybackDuration] = duration
        info[MPNowPlayingInfoPropertyPlaybackRate] = isPlaying ? 1.0 : 0.0
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }
}
