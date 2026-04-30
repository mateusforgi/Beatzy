//
//  PlayerViewModel.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 26/04/2026.
//

import Foundation
import UIKit
import Observation
import Combine

@MainActor
@Observable
final class PlayerViewModel {
    @ObservationIgnored
    @AppService(\.dataManager) var dataManager: DataManagerProtocol
    @ObservationIgnored
    @AppService(\.musicService) var musicService: MusicServiceProtocol

    // MARK: - Properties
    var song: Song
    let audioService: AudioPlayerService
    var albumSongs: [Song] = []
    var isRepeatEnabled: Bool = false
    var isLoadingAlbum: Bool = false
    var albumLoadError: String?

    // MARK: - Private Properties (State)
    private var userIsDragging: Bool = false
    private var hasTrackedPlay: Bool = false
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    var isPlaying: Bool {
        audioService.isPlaying
    }

    var currentTime: TimeInterval {
        userIsDragging ? dragTime : audioService.currentTime
    }

    var isLoading: Bool {
        audioService.isLoading
    }

    var errorMessage: String? {
        audioService.errorMessage
    }

    private var dragTime: TimeInterval = 0

    // MARK: - Computed Properties
    var duration: TimeInterval {
        AppConstants.previewDuration
    }

    var fullTrackDuration: String {
        song.duration
    }

    var progress: Double {
        guard duration > 0 else { return 0 }
        return currentTime / duration
    }

    var currentTimeFormatted: String {
        formatTime(currentTime)
    }

    var durationFormatted: String {
        formatTime(duration)
    }

    var canGoPrevious: Bool {
        guard !albumSongs.isEmpty,
              let currentIndex = albumSongs.firstIndex(where: { $0.trackId == song.trackId }) else {
            return false
        }
        return currentIndex > 0
    }

    var canGoNext: Bool {
        guard !albumSongs.isEmpty,
              let currentIndex = albumSongs.firstIndex(where: { $0.trackId == song.trackId }) else {
            return false
        }
        return currentIndex < albumSongs.count - 1
    }

    var albumData: AlbumData {
        AlbumData(
            albumName: song.collectionName ?? "",
            artistName: song.artistName,
            artworkUrl: song.highResArtworkUrl,
            songs: albumSongs,
            isLoading: isLoadingAlbum,
            errorMessage: albumLoadError
        )
    }

    // MARK: - Initialization
    init(song: Song, audioService: AudioPlayerService) {
        self.song = song
        self.audioService = audioService
        setupSubscriptions()
    }

    private func setupSubscriptions() {
        audioService.songEndedPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                Task { @MainActor in
                    guard let self = self else { return }

                    if self.isRepeatEnabled {
                        await self.audioService.seek(to: 0)
                        self.audioService.play()
                    } else if self.canGoNext {
                        await self.nextSong()
                    }
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Public Methods
    func loadAudio() async {
        guard let previewURL = song.previewURL else {
            return
        }

        try? await audioService.load(url: previewURL, song: song)

        // Load artwork for Now Playing
        if let artworkURL = song.highResArtworkUrl {
            let artwork = await loadArtwork(from: artworkURL)
            audioService.setupNowPlaying(
                title: song.trackName,
                artist: song.artistName,
                artwork: artwork
            )
        }
    }

    private func loadArtwork(from url: URL) async -> UIImage? {
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let image = UIImage(data: data) else {
            return nil
        }
        return image
    }

    func togglePlayPause() {
        if audioService.isPlaying {
            audioService.pause()
        } else {
            audioService.play()

            // Track as recently played on first play
            if !hasTrackedPlay {
                dataManager.addRecentlyPlayed(song)
                hasTrackedPlay = true
            }
        }
    }

    func updateSeekPosition(to progress: Double) {
        userIsDragging = true
        dragTime = progress * duration
    }

    func commitSeek() {
        let time = dragTime
        Task {
            await audioService.seek(to: time)
            userIsDragging = false
        }
    }

    func switchToSong(_ newSong: Song) async {
        audioService.stop()
        song = newSong
        hasTrackedPlay = false

        await loadAudio()
        togglePlayPause()
    }

    func previousSong() async {
        guard let currentIndex = albumSongs.firstIndex(where: { $0.trackId == song.trackId }),
              currentIndex > 0 else {
            return
        }

        let previousSong = albumSongs[currentIndex - 1]
        await switchToSong(previousSong)
    }

    func nextSong() async {
        guard let currentIndex = albumSongs.firstIndex(where: { $0.trackId == song.trackId }),
              currentIndex < albumSongs.count - 1 else {
            return
        }

        let nextSong = albumSongs[currentIndex + 1]
        await switchToSong(nextSong)
    }

    func toggleRepeat() {
        isRepeatEnabled.toggle()
    }

    func loadAlbumIfNeeded() async {
        guard albumSongs.isEmpty,
              let collectionName = song.collectionName else {
            return
        }

        isLoadingAlbum = true
        albumLoadError = nil

        defer {
            isLoadingAlbum = false
        }

        do {
            let query = "\(song.artistName) \(collectionName)"
            let results = try await musicService.searchSongs(query: query, offset: 0, limit: 200)
            albumSongs = results.filter { $0.collectionName == collectionName }
                .sorted { $0.trackId < $1.trackId }
        } catch {
            albumSongs = []
            albumLoadError = error.localizedDescription
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
