//
//  MockDataManager.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 27/04/2026.
//

import Foundation

@MainActor
final class MockDataManager: DataManagerProtocol {
    private var recentlyPlayedSongs: [Song] = []
    
    nonisolated init() {}

    func addRecentlyPlayed(_ song: Song) {
        // Remove if already exists
        recentlyPlayedSongs.removeAll { $0.trackId == song.trackId }

        // Add to beginning
        recentlyPlayedSongs.insert(song, at: 0)

        // Keep only last 20
        if recentlyPlayedSongs.count > 20 {
            recentlyPlayedSongs = Array(recentlyPlayedSongs.prefix(20))
        }
    }

    func getRecentlyPlayed(limit: Int = 10) -> [Song] {
        return Array(recentlyPlayedSongs.prefix(limit))
    }
}
