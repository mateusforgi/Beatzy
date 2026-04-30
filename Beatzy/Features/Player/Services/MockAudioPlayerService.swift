//
//  MockAudioPlayerService.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 26/04/2026.
//

import Foundation
import Observation
import UIKit
import Combine

@MainActor
@Observable
final class MockAudioPlayerService: AudioPlayerService {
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
    private var timer: Timer?

    nonisolated init(duration: TimeInterval = AppConstants.previewDuration) {
        self.duration = duration
    }

    func load(url: URL, song: Song) async throws {
        isLoading = true
        errorMessage = nil
        currentSong = song
        try? await Task.sleep(for: .seconds(0.5))
        isLoading = false
    }

    func play() {
        isPlaying = true
        startTimer()
    }

    func pause() {
        isPlaying = false
        stopTimer()
    }

    func seek(to time: TimeInterval) async {
        currentTime = time
    }

    func getDuration() -> TimeInterval {
        duration
    }

    func setupNowPlaying(title: String, artist: String, artwork: UIImage?) {
        // Mock implementation
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            Task { @MainActor in
                self.currentTime += 0.1
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    func stop() {
        pause()
        currentTime = 0
        currentSong = nil
        errorMessage = nil
    }
}
