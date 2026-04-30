//
//  AudioPlayerService.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 26/04/2026.
//

import Foundation
import SwiftUI
import UIKit
import Combine

@MainActor
protocol AudioPlayerService: AnyObject {
    var isPlaying: Bool { get }
    var isLoading: Bool { get }
    var currentTime: TimeInterval { get }
    var errorMessage: String? { get }
    var currentSong: Song? { get }
    var songEndedPublisher: AnyPublisher<Void, Never> { get }

    func load(url: URL, song: Song) async throws
    func play()
    func pause()
    func stop()
    func seek(to time: TimeInterval) async
    func getDuration() -> TimeInterval
    func setupNowPlaying(title: String, artist: String, artwork: UIImage?)
}

enum AudioPlayerError: LocalizedError {
    case invalidURL
    case loadFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid audio URL"
        case .loadFailed:
            return "Failed to load audio"
        }
    }
}

// MARK: - Environment Key
private struct AudioPlayerServiceKey: EnvironmentKey {
    static let defaultValue: AudioPlayerService = MockAudioPlayerService()
}

extension EnvironmentValues {
    var audioService: AudioPlayerService {
        get { self[AudioPlayerServiceKey.self] }
        set { self[AudioPlayerServiceKey.self] = newValue }
    }
}

extension View {
    func audioService(_ service: AudioPlayerService) -> some View {
        self.environment(\.audioService, service)
    }
}
