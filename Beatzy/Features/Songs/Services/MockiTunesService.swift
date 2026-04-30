//
//  MockiTunesService.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 25/04/2026.
//

import Foundation

actor MockiTunesService: MusicServiceProtocol {
    var shouldFail: Bool = false
    var mockSongs: [Song] = []

    init(shouldFail: Bool = false) {
        self.shouldFail = shouldFail
        self.mockSongs = Self.createMockSongs()
    }

    func searchSongs(query: String, offset: Int = 0, limit: Int = 50) async throws -> [Song] {
        // Simulate network delay
        try? await Task.sleep(for: .seconds(0.5))

        if shouldFail {
            throw MusicServiceError.networkError(NSError(domain: "Mock", code: -1))
        }

        // Simulate pagination by returning slices of mock data
        let startIndex = min(offset, mockSongs.count)
        let endIndex = min(startIndex + limit, mockSongs.count)

        guard startIndex < mockSongs.count else {
            return []
        }

        return Array(mockSongs[startIndex..<endIndex])
    }

    static func createMockSongs() -> [Song] {
        [
            Song(
                trackId: 1,
                trackName: "Bohemian Rhapsody",
                artistName: "Queen",
                collectionName: "A Night at the Opera",
                artworkUrl100: "https://via.placeholder.com/100",
                previewUrl: "https://example.com/preview1.m4a",
                trackTimeMillis: 354000,
                releaseDate: "1975-10-31",
                primaryGenreName: "Rock"
            ),
            Song(
                trackId: 2,
                trackName: "Imagine",
                artistName: "John Lennon",
                collectionName: "Imagine",
                artworkUrl100: "https://via.placeholder.com/100",
                previewUrl: "https://example.com/preview2.m4a",
                trackTimeMillis: 183000,
                releaseDate: "1971-09-09",
                primaryGenreName: "Pop"
            ),
            Song(
                trackId: 3,
                trackName: "Hotel California",
                artistName: "Eagles",
                collectionName: "Hotel California",
                artworkUrl100: "https://via.placeholder.com/100",
                previewUrl: "https://example.com/preview3.m4a",
                trackTimeMillis: 391000,
                releaseDate: "1976-12-08",
                primaryGenreName: "Rock"
            ),
            Song(
                trackId: 4,
                trackName: "Billie Jean",
                artistName: "Michael Jackson",
                collectionName: "Thriller",
                artworkUrl100: "https://via.placeholder.com/100",
                previewUrl: "https://example.com/preview4.m4a",
                trackTimeMillis: 294000,
                releaseDate: "1982-11-30",
                primaryGenreName: "Pop"
            ),
            Song(
                trackId: 5,
                trackName: "Smells Like Teen Spirit",
                artistName: "Nirvana",
                collectionName: "Nevermind",
                artworkUrl100: "https://via.placeholder.com/100",
                previewUrl: "https://example.com/preview5.m4a",
                trackTimeMillis: 301000,
                releaseDate: "1991-09-24",
                primaryGenreName: "Rock"
            )
        ]
    }
}
