//
//  RecentlyPlayed.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 26/04/2026.
//

import Foundation
import SwiftData

@Model
final class RecentlyPlayed {
    @Attribute(.unique) var trackId: Int
    var trackName: String
    var artistName: String
    var collectionName: String?
    var artworkUrl100: String
    var previewUrl: String?
    var trackTimeMillis: Int?
    var releaseDate: String
    var primaryGenreName: String
    var playedAt: Date

    init(
        trackId: Int,
        trackName: String,
        artistName: String,
        collectionName: String?,
        artworkUrl100: String,
        previewUrl: String?,
        trackTimeMillis: Int?,
        releaseDate: String,
        primaryGenreName: String,
        playedAt: Date = Date()
    ) {
        self.trackId = trackId
        self.trackName = trackName
        self.artistName = artistName
        self.collectionName = collectionName
        self.artworkUrl100 = artworkUrl100
        self.previewUrl = previewUrl
        self.trackTimeMillis = trackTimeMillis
        self.releaseDate = releaseDate
        self.primaryGenreName = primaryGenreName
        self.playedAt = playedAt
    }

    func toSong() -> Song {
        Song(
            trackId: trackId,
            trackName: trackName,
            artistName: artistName,
            collectionName: collectionName,
            artworkUrl100: artworkUrl100,
            previewUrl: previewUrl,
            trackTimeMillis: trackTimeMillis,
            releaseDate: releaseDate,
            primaryGenreName: primaryGenreName
        )
    }

    static func from(_ song: Song) -> RecentlyPlayed {
        RecentlyPlayed(
            trackId: song.trackId,
            trackName: song.trackName,
            artistName: song.artistName,
            collectionName: song.collectionName,
            artworkUrl100: song.artworkUrl100,
            previewUrl: song.previewUrl,
            trackTimeMillis: song.trackTimeMillis,
            releaseDate: song.releaseDate,
            primaryGenreName: song.primaryGenreName
        )
    }
}
