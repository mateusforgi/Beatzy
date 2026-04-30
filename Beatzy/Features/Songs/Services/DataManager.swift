//
//  DataManager.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 26/04/2026.
//

import Foundation
import SwiftData

@MainActor
final class DataManager: DataManagerProtocol {
    
    let container: ModelContainer
    
    private let modelContext: ModelContext

    init() {
        container = try! ModelContainer(
            for: RecentlyPlayed.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: false)
        )
        self.modelContext = container.mainContext
    }

    // MARK: - Recently Played

    func addRecentlyPlayed(_ song: Song) {
        // Check if song already exists
        let descriptor = FetchDescriptor<RecentlyPlayed>(
            predicate: #Predicate { $0.trackId == song.trackId }
        )

        if let existing = try? modelContext.fetch(descriptor).first {
            // Update playedAt timestamp
            existing.playedAt = Date()
        } else {
            // Insert new
            let recentlyPlayed = RecentlyPlayed.from(song)
            modelContext.insert(recentlyPlayed)
        }

        try? modelContext.save()

        // Keep only last 20 recently played songs
        trimRecentlyPlayed(limit: 20)
    }

    func getRecentlyPlayed(limit: Int = 10) -> [Song] {
        let descriptor = FetchDescriptor<RecentlyPlayed>(
            sortBy: [SortDescriptor(\.playedAt, order: .reverse)]
        )

        guard let recentlyPlayed = try? modelContext.fetch(descriptor) else {
            return []
        }

        return recentlyPlayed.prefix(limit).map { $0.toSong() }
    }

    private func trimRecentlyPlayed(limit: Int) {
        let descriptor = FetchDescriptor<RecentlyPlayed>(
            sortBy: [SortDescriptor(\.playedAt, order: .reverse)]
        )

        guard let allPlayed = try? modelContext.fetch(descriptor) else { return }

        // Delete items beyond the limit
        for item in allPlayed.dropFirst(limit) {
            modelContext.delete(item)
        }

        try? modelContext.save()
    }
}
