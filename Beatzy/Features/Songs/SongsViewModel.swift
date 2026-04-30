//
//  SongsViewModel.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 25/04/2026.
//

import Foundation
import Observation
import Combine
import SwiftData

enum ViewState: Equatable {
    case idle
    case loading
    case success([Song])
    case noResults
    case error(String)
}

@MainActor
@Observable
final class SongsViewModel {
    @ObservationIgnored
    @AppService(\.musicService) var service: MusicServiceProtocol
    @ObservationIgnored
    @AppService(\.dataManager) var dataManager: DataManagerProtocol
    
    // MARK: - Properties
    var state: ViewState = .idle
    var searchQuery: String = "" {
        didSet {
            searchQuerySubject.send(searchQuery)
        }
    }
    var isLoadingMore: Bool = false
    var hasMoreResults: Bool = true
    var recentlyPlayed: [Song] = []

    // MARK: - Private Properties
    private let searchQuerySubject = PassthroughSubject<String, Never>()
    private var cancellables = Set<AnyCancellable>()
    private var searchTask: Task<Void, Never>?
    private var loadMoreTask: Task<Void, Never>?
    private var currentOffset: Int = 0
    private let pageSize: Int = 50
  

    // MARK: - Initialization
    init() {
        setupSearchDebounce()
    }

    // MARK: - Private Methods
    private func setupSearchDebounce() {
        searchQuerySubject
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] query in
                guard let self = self else { return }
                if query.isEmpty {
                    self.state = .idle
                } else {
                    Task {
                        await self.performSearch(query: query)
                    }
                }
            }
            .store(in: &cancellables)
    }

    private func performSearch(query: String) async {
        searchTask?.cancel()
        loadMoreTask?.cancel()

        searchTask = Task {
            currentOffset = 0
            hasMoreResults = true
            state = .loading

            do {
                let results = try await service.searchSongs(query: query, offset: 0, limit: pageSize)

                if !Task.isCancelled {
                    if results.isEmpty {
                        state = .noResults
                        hasMoreResults = false
                    } else {
                        state = .success(results)
                        currentOffset = results.count
                        hasMoreResults = results.count == pageSize
                    }
                }
            } catch {
                if !Task.isCancelled {
                    state = .error(error.localizedDescription)
                }
            }
        }
    }

    // MARK: - Public Methods
    func loadRecentlyPlayed() {
        recentlyPlayed = dataManager.getRecentlyPlayed(limit: 10)
    }

    func refresh() {
        guard !searchQuery.isEmpty else { return }
        Task {
            await performSearch(query: searchQuery)
        }
    }

    func loadMore() {
        guard !isLoadingMore,
              hasMoreResults,
              !searchQuery.isEmpty,
              case .success(let currentSongs) = state else {
            return
        }

        loadMoreTask?.cancel()

        loadMoreTask = Task {
            isLoadingMore = true

            do {
                let results = try await service.searchSongs(
                    query: searchQuery,
                    offset: currentOffset,
                    limit: pageSize
                )

                if !Task.isCancelled {
                    if results.isEmpty {
                        hasMoreResults = false
                    } else {
                        let updatedSongs = currentSongs + results
                        state = .success(updatedSongs)
                        currentOffset += results.count
                        hasMoreResults = results.count == pageSize
                    }
                    isLoadingMore = false
                }
            } catch {
                if !Task.isCancelled {
                    isLoadingMore = false
                }
            }
        }
    }
}
