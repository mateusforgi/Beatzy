//
//  iTunesService.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 25/04/2026.
//

import Foundation

actor iTunesService: MusicServiceProtocol {
    private let baseURL = "https://itunes.apple.com/search"
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func searchSongs(query: String, offset: Int = 0, limit: Int = 50) async throws -> [Song] {
        guard var components = URLComponents(string: baseURL) else {
            throw MusicServiceError.invalidURL
        }

        components.queryItems = [
            URLQueryItem(name: "term", value: query),
            URLQueryItem(name: "media", value: "music"),
            URLQueryItem(name: "entity", value: "song"),
            URLQueryItem(name: "limit", value: "\(limit)"),
            URLQueryItem(name: "offset", value: "\(offset)")
        ]

        guard let url = components.url else {
            throw MusicServiceError.invalidURL
        }

        do {
            let (data, response) = try await session.data(from: url)

            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                throw MusicServiceError.invalidResponse
            }

            let decoder = JSONDecoder()
            let searchResponse = try decoder.decode(iTunesSearchResponse.self, from: data)
            return searchResponse.results

        } catch let error as MusicServiceError {
            throw error
        } catch {
            throw MusicServiceError.networkError(error)
        }
    }
}
