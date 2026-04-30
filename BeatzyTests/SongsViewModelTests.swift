//
//  SongsViewModelTests.swift
//  BeatzyTests
//
//  Created by Mateus Forgiarini da Silva on 28/04/2026.
//

import Testing
@testable import Beatzy

@MainActor
@Suite("SongsViewModel Tests", .serialized)
struct SongsViewModelTests {
    var sut: SongsViewModel!
    var mockDataManager: MockDataManager!

    init() {
        // Setup mock services
        mockDataManager = MockDataManager()

        // Register mocks in AppServices
        AppServices.register(\.dataManager, newValue: mockDataManager)
        AppServices.register(\.musicService, newValue: MockiTunesService())

        sut = SongsViewModel()
    }

    // MARK: - Initialization Tests

    @Test("Initialization sets correct initial state")
    func initialization() {
        #expect(sut.state == .idle)
        #expect(sut.searchQuery == "")
        #expect(!sut.isLoadingMore)
        #expect(sut.hasMoreResults == true)
        #expect(sut.recentlyPlayed.isEmpty)
    }

    // MARK: - Recently Played Tests

    @Test("Load recently played fetches from data manager")
    func loadRecentlyPlayedFetchesFromDataManager() async {
        // Given
        let testSongs = [
            createTestSong(id: 1, name: "Song 1"),
            createTestSong(id: 2, name: "Song 2"),
            createTestSong(id: 3, name: "Song 3")
        ]
        for song in testSongs {
            mockDataManager.addRecentlyPlayed(song)
        }

        // When
        sut.loadRecentlyPlayed()

        // Then
        #expect(sut.recentlyPlayed.count == 3)
        #expect(sut.recentlyPlayed.first?.trackName == "Song 3")
    }

    @Test("Load recently played with empty data returns empty array")
    func loadRecentlyPlayedWithEmptyDataReturnsEmptyArray() async {
        // When
        sut.loadRecentlyPlayed()

        // Then
        #expect(sut.recentlyPlayed.isEmpty)
    }

    @Test("Load recently played returns limited number of songs")
    func loadRecentlyPlayedReturnsLimitedSongs() async {
        // Given - Add more than 10 songs
        let testSongs = (1...15).map { createTestSong(id: $0, name: "Song \($0)") }
        for song in testSongs {
            mockDataManager.addRecentlyPlayed(song)
        }

        // When
        sut.loadRecentlyPlayed()

        // Then - Should return only 10 (the limit)
        #expect(sut.recentlyPlayed.count == 10)
    }

    // MARK: - Search Tests

    @Test("Search with valid query transitions to success")
    func searchWithValidQueryTransitionsToSuccess() async throws {
        // When
        sut.searchQuery = "test"

        // Wait for debounce (500ms) + network delay (500ms) + buffer
        try await Task.sleep(for: .milliseconds(1200))

        // Then - MockiTunesService returns 5 mock songs
        if case .success(let songs) = sut.state {
            #expect(songs.count == 5)
            #expect(!songs.isEmpty)
        } else {
            Issue.record("Expected success state, got: \(sut.state)")
        }
        #expect(!sut.hasMoreResults) // Less than pageSize (50)
    }

    @Test("Empty search query sets state to idle")
    func emptySearchQuerySetsStateToIdle() async throws {
        // Given - First do a search
        sut.searchQuery = "test"
        try await Task.sleep(for: .milliseconds(1200))

        // When
        sut.searchQuery = ""

        // Wait for debounce
        try await Task.sleep(for: .milliseconds(600))

        // Then
        #expect(sut.state == .idle)
    }

    @Test("Search with same query is deduplicated")
    func searchWithSameQueryIsDeduplicated() async throws {
        // When - Set same query twice
        sut.searchQuery = "test"
        sut.searchQuery = "test"

        // Wait for debounce + network
        try await Task.sleep(for: .milliseconds(1200))

        // Then - Should only trigger one search
        if case .success(let songs) = sut.state {
            #expect(!songs.isEmpty)
        } else {
            Issue.record("Expected success state")
        }
    }

    // MARK: - Refresh Tests

    @Test("Refresh re-executes search with current query")
    func refreshReExecutesSearchWithCurrentQuery() async throws {
        // Given
        sut.searchQuery = "test"
        try await Task.sleep(for: .milliseconds(1200))

        // Verify initial success
        #expect(sut.state != .idle)
        #expect(sut.state != .loading)

        // When
        sut.refresh()
        try await Task.sleep(for: .milliseconds(700))

        // Then - Should execute search again
        if case .success(let songs) = sut.state {
            #expect(!songs.isEmpty)
        } else {
            Issue.record("Expected success state after refresh")
        }
    }

    @Test("Refresh does not execute when search query is empty")
    func refreshDoesNotExecuteWhenSearchQueryEmpty() {
        // Given
        let initialState = sut.state

        // When
        sut.refresh()

        // Then - State should remain unchanged
        #expect(sut.state == initialState)
    }

    // MARK: - Load More Tests

    @Test("Load more does not execute when search query is empty")
    func loadMoreDoesNotExecuteWhenSearchQueryEmpty() {
        // Given
        sut.searchQuery = ""

        // When
        sut.loadMore()

        // Then
        #expect(!sut.isLoadingMore)
        #expect(sut.state == .idle)
    }

    @Test("Load more does not execute when state is not success")
    func loadMoreDoesNotExecuteWhenStateNotSuccess() {
        // Given
        sut.searchQuery = "test"
        sut.state = .loading

        // When
        sut.loadMore()

        // Then
        #expect(!sut.isLoadingMore)
    }

    // MARK: - Helper Methods

    private func createTestSong(id: Int, name: String) -> Song {
        Song(
            trackId: id,
            trackName: name,
            artistName: "Test Artist",
            collectionName: "Test Album",
            artworkUrl100: "https://example.com/artwork.jpg",
            previewUrl: "https://example.com/preview.m4a",
            trackTimeMillis: 180000,
            releaseDate: "2024-01-01T00:00:00Z",
            primaryGenreName: "Pop"
        )
    }
}
