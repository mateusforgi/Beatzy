//
//  Song.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 25/04/2026.
//

import Foundation

struct Song: Identifiable, Codable, Equatable, Sendable, Hashable {
    let trackId: Int
    let trackName: String
    let artistName: String
    let collectionName: String?
    let artworkUrl100: String
    let previewUrl: String?
    let trackTimeMillis: Int?
    let releaseDate: String
    let primaryGenreName: String

    var id: Int { trackId }

    var artworkUrl: URL? {
        URL(string: artworkUrl100)
    }

    var highResArtworkUrl: URL? {
        let highResUrlString = artworkUrl100.replacingOccurrences(of: "100x100", with: "600x600")
        return URL(string: highResUrlString)
    }

    var previewURL: URL? {
        guard let previewUrl = previewUrl else { return nil }
        return URL(string: previewUrl)
    }

    var duration: String {
        guard let millis = trackTimeMillis else { return "0:00" }
        let seconds = millis / 1000
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }

    var releaseYear: String {
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: releaseDate) else {
            return ""
        }
        return date.formatted(.dateTime.year())
    }
}

nonisolated
struct iTunesSearchResponse: Codable, Sendable {
    let resultCount: Int
    let results: [Song]
}
