//
//  MusicServiceProtocol.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 25/04/2026.
//

import Foundation

protocol MusicServiceProtocol: Actor {
    func searchSongs(query: String, offset: Int, limit: Int) async throws -> [Song]
}

enum MusicServiceError: LocalizedError {
    case invalidURL
    case invalidResponse
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid search URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
