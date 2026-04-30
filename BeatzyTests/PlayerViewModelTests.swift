//
//  PlayerViewModelTests.swift
//  BeatzyTests
//
//  Created by Mateus Forgiarini da Silva on 27/04/2026.
//

import Testing
@testable import Beatzy

@MainActor
@Suite("PlayerViewModel Tests", .serialized)
struct PlayerViewModelTests {

    // Helper to create test song
    func createTestSong() -> Song {
        Song(
            trackId: 1,
            trackName: "Test Song",
            artistName: "Test Artist",
            collectionName: "Test Album",
            artworkUrl100: "https://example.com/artwork.jpg",
            previewUrl: "https://example.com/preview.m4a",
            trackTimeMillis: 180000,
            releaseDate: "2024-01-01T00:00:00Z",
            primaryGenreName: "Pop"
        )
    }

    // Helper to setup test environment
    func setupTest() -> (sut: PlayerViewModel, audioService: MockAudioPlayerService, dataManager: MockDataManager) {
        let mockAudioService = MockAudioPlayerService()
        let mockDataManager = MockDataManager()

        // Register mocks in AppServices
        AppServices.register(\.dataManager, newValue: mockDataManager)
        AppServices.register(\.musicService, newValue: MockiTunesService())

        let testSong = createTestSong()
        let sut = PlayerViewModel(
            song: testSong,
            audioService: mockAudioService
        )

        return (sut, mockAudioService, mockDataManager)
    }

    // MARK: - Initialization Tests

    @Test("Initialization sets correct song and initial state")
    func initialization() {
        let (sut, _, _) = setupTest()
        let testSong = createTestSong()

        #expect(sut.song.trackId == testSong.trackId)
        #expect(sut.song.trackName == testSong.trackName)
        #expect(!sut.isPlaying)
        #expect(!sut.isLoading)
    }

    // MARK: - Load Audio Tests

    @Test("Load audio sets current song on audio service")
    func loadAudioSetsCurrentSongOnAudioService() async {
        let (sut, mockAudioService, _) = setupTest()
        let testSong = createTestSong()

        // When
        await sut.loadAudio()

        // Then
        #expect(mockAudioService.currentSong?.trackId == testSong.trackId)
    }

    @Test("Load audio with nil preview URL does not load audio")
    func loadAudioWithNilPreviewURLDoesNotLoadAudio() async {
        let (_, _, _) = setupTest()
        let mockAudioService = MockAudioPlayerService()

        // Given
        let songWithoutPreview = Song(
            trackId: 2,
            trackName: "No Preview",
            artistName: "Test Artist",
            collectionName: nil,
            artworkUrl100: "https://example.com/artwork.jpg",
            previewUrl: nil,
            trackTimeMillis: nil,
            releaseDate: "2024-01-01T00:00:00Z",
            primaryGenreName: "Pop"
        )
        let sutWithoutPreview = PlayerViewModel(
            song: songWithoutPreview,
            audioService: mockAudioService
        )

        // When
        await sutWithoutPreview.loadAudio()

        // Then
        #expect(mockAudioService.currentSong == nil)
    }

    // MARK: - Play/Pause Tests

    @Test("Toggle play/pause when not playing starts playback")
    func togglePlayPauseWhenNotPlayingStartsPlayback() async {
        let (sut, mockAudioService, _) = setupTest()

        // Given
        #expect(!mockAudioService.isPlaying)

        // When
        sut.togglePlayPause()

        // Then
        #expect(mockAudioService.isPlaying)
    }

    @Test("Toggle play/pause when playing pauses playback")
    func togglePlayPauseWhenPlayingPausesPlayback() async {
        let (sut, mockAudioService, _) = setupTest()

        // Given
        mockAudioService.play()
        #expect(mockAudioService.isPlaying)

        // When
        sut.togglePlayPause()

        // Then
        #expect(!mockAudioService.isPlaying)
    }

    @Test("Toggle play/pause on first play tracks recently played")
    func togglePlayPauseFirstPlayTracksRecentlyPlayed() async {
        let (sut, _, mockDataManager) = setupTest()
        let testSong = createTestSong()

        // Given
        let initialCount = mockDataManager.getRecentlyPlayed().count
        #expect(initialCount == 0)

        // When
        sut.togglePlayPause()

        // Then
        let recentlyPlayed = mockDataManager.getRecentlyPlayed()
        #expect(recentlyPlayed.count == 1)
        #expect(recentlyPlayed.first?.trackId == testSong.trackId)
    }

    @Test("Toggle play/pause subsequent plays does not track again")
    func togglePlayPauseSubsequentPlaysDoesNotTrackAgain() async {
        let (sut, _, mockDataManager) = setupTest()

        // Given
        sut.togglePlayPause() // First play
        sut.togglePlayPause() // Pause

        let countAfterFirstPlay = mockDataManager.getRecentlyPlayed().count
        #expect(countAfterFirstPlay == 1)

        // When
        sut.togglePlayPause() // Play again

        // Then
        let finalCount = mockDataManager.getRecentlyPlayed().count
        #expect(finalCount == 1)
    }

    // MARK: - Computed Properties Tests

    @Test("isPlaying reflects audio service state")
    func isPlayingReflectsAudioServiceState() {
        let (sut, mockAudioService, _) = setupTest()

        // Given
        #expect(!sut.isPlaying)

        // When
        mockAudioService.play()

        // Then
        #expect(sut.isPlaying)
    }

    @Test("isLoading reflects audio service state")
    func isLoadingReflectsAudioServiceState() {
        let (sut, mockAudioService, _) = setupTest()

        // Given
        #expect(!sut.isLoading)

        // When
        mockAudioService.isLoading = true

        // Then
        #expect(sut.isLoading)
    }

    @Test("currentTime reflects audio service time")
    func currentTimeReflectsAudioServiceTime() {
        let (sut, mockAudioService, _) = setupTest()

        // Given
        #expect(sut.currentTime == 0)

        // When
        mockAudioService.currentTime = 15.5

        // Then
        #expect(sut.currentTime == 15.5)
    }

    @Test("Duration returns 30 seconds for audio previews")
    func durationReturns30Seconds() {
        let (sut, _, _) = setupTest()

        #expect(sut.duration == 30.0)
    }

    @Test("Full track duration formats correctly")
    func fullTrackDurationFormatsCorrectly() {
        let (sut, _, _) = setupTest()

        // Given: testSong has 180000ms = 3 minutes
        #expect(sut.fullTrackDuration == "3:00")
    }

    @Test("Progress calculates correctly")
    func progressCalculatesCorrectly() {
        let (sut, mockAudioService, _) = setupTest()

        // Given
        mockAudioService.currentTime = 15.0

        // When
        let progress = sut.progress

        // Then: 15/30 = 0.5
        #expect(abs(progress - 0.5) < 0.01)
    }

    @Test("Progress with non-zero current time returns positive value")
    func progressWithNonZeroCurrentTimeReturnsPositiveValue() {
        let (sut, mockAudioService, _) = setupTest()

        // Given
        mockAudioService.currentTime = 10.0

        // Then
        #expect(sut.progress > 0)
    }

    @Test("Current time formatted formats correctly")
    func currentTimeFormattedFormatsCorrectly() {
        let (sut, mockAudioService, _) = setupTest()

        // Given
        mockAudioService.currentTime = 65.0 // 1:05

        // Then
        #expect(sut.currentTimeFormatted == "1:05")
    }

    @Test("Duration formatted formats correctly")
    func durationFormattedFormatsCorrectly() {
        let (sut, _, _) = setupTest()

        #expect(sut.durationFormatted == "0:30")
    }

    // MARK: - Seeking Tests

    @Test("Update seek position updates drag time")
    func updateSeekPositionUpdatesDragTime() {
        let (sut, _, _) = setupTest()

        // Given
        let targetProgress = 0.5

        // When
        sut.updateSeekPosition(to: targetProgress)

        // Then: 0.5 * 30 = 15
        #expect(sut.currentTime == 15.0)
    }

    @Test("Commit seek seeks audio service")
    func commitSeekSeeksAudioService() async {
        let (sut, mockAudioService, _) = setupTest()

        // Given
        sut.updateSeekPosition(to: 0.5) // Drag to 50%

        // When
        sut.commitSeek()

        // Give async operation time to complete
        try? await Task.sleep(for: .milliseconds(100))

        // Then
        #expect(abs(mockAudioService.currentTime - 15.0) < 0.1)
    }

    @Test("Seek to beginning")
    func seekToBeginning() async {
        let (sut, mockAudioService, _) = setupTest()

        // Given
        mockAudioService.currentTime = 20.0

        // When
        sut.updateSeekPosition(to: 0.0)
        sut.commitSeek()
        try? await Task.sleep(for: .milliseconds(100))

        // Then
        #expect(abs(mockAudioService.currentTime - 0.0) < 0.1)
    }

    @Test("Seek to end")
    func seekToEnd() async {
        let (sut, mockAudioService, _) = setupTest()

        // When
        sut.updateSeekPosition(to: 1.0)
        sut.commitSeek()
        try? await Task.sleep(for: .milliseconds(100))

        // Then
        #expect(abs(mockAudioService.currentTime - 30.0) < 0.1)
    }
}
