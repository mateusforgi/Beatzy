//
//  SongsView.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 25/04/2026.
//

import SwiftUI
import SwiftData

struct SongsView: View {
    @Environment(\.theme) private var theme
    @State private var viewModel: SongsViewModel
    @State private var navigationPath = NavigationPath()
    @Environment(\.audioService) private var audioService
    
    init(viewModel: SongsViewModel) {
        _viewModel = State(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ZStack {
                gradientBackground

                contentView
            }
            .navigationTitle("Songs")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .searchable(
                text: $viewModel.searchQuery,
                placement: .navigationBarDrawer(displayMode: .automatic),
                prompt: "Search"
            )
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .song(let song):
                    PlayerView(viewModel: .init(song: song,
                                                audioService: audioService))
                }
            }
            .task {
                viewModel.loadRecentlyPlayed()
            }
            .onChange(of: viewModel.searchQuery) { oldValue, newValue in
                if newValue.isEmpty {
                    viewModel.loadRecentlyPlayed()
                }
            }
            .safeAreaInset(edge: .bottom) {
                if let song = audioService.currentSong, audioService.errorMessage == nil {
                    MiniPlayerView(song: song) {
                        navigationPath.append(Route.song(song))
                    }
                    .padding(.horizontal, 32)
                }
            }
        }
    }

    @ViewBuilder
    private var contentView: some View {
        switch viewModel.state {
        case .idle:
            if viewModel.recentlyPlayed.isEmpty {
                emptyStateView
            } else {
                recentlyPlayedView
            }
        case .loading:
            loadingView
        case .success(let songs):
            songsList(songs: songs)
        case .noResults:
            noResultsView
        case .error(let message):
            errorView(message: message)
        }
    }

    private var gradientBackground: some View {
        theme.backgroundColor
            .ignoresSafeArea()
    }

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .tint(theme.primaryText)
                .scaleEffect(1.5)
            Text("Searching...")
                .font(.headline)
        }
        .foregroundColor(theme.primaryText)
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 60))
                .foregroundColor(theme.primaryText)
            Text("Error")
                .font(.title2.bold())
                .foregroundColor(theme.primaryText)
            Text(message)
                .foregroundColor(theme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }

    private var noResultsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(theme.primaryText)
            Text("No Results")
                .font(.title2.bold())
                .foregroundColor(theme.primaryText)
            Text("Try searching for something else")
                .foregroundColor(theme.secondaryText)
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "music.note.list")
                .font(.system(size: 60))
                .foregroundColor(theme.primaryText)
            Text("Search for Songs")
                .font(.title2.bold())
                .foregroundColor(theme.primaryText)
            Text("Enter a song name, artist, or album to search")
                .foregroundColor(theme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }

    private var recentlyPlayedView: some View {
        List(viewModel.recentlyPlayed) { song in
            Button {
                navigationPath.append(Route.song(song))
            } label: {
                SongRowView(song: song)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    @ViewBuilder
    private func songsList(songs: [Song]) -> some View {
        VStack {
            List(songs) { song in
                Button {
                    navigationPath.append(Route.song(song))
                } label: {
                    SongRowView(song: song)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .onAppear {
                    if song == songs.last {
                        viewModel.loadMore()
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                HStack {
                    Spacer()
                    ProgressView()
                        .tint(theme.primaryText)
                        .padding()
                    Spacer()
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .opacity(viewModel.isLoadingMore ? 1 : 0)
                .animation(.easeIn, value: viewModel.isLoadingMore)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .refreshable {
            viewModel.refresh()
        }
    }
}

#Preview("With Mock Data") {
    SongsView(viewModel: SongsViewModel())
        .theme(DefaultTheme())
}

#Preview("Loading State") {
    let viewModel = SongsViewModel()
    viewModel.state = .loading
    return SongsView(viewModel: viewModel)
        .theme(DefaultTheme())
}

#Preview("Empty State") {
    SongsView(viewModel: SongsViewModel())
        .theme(DefaultTheme())
}

#Preview("Error State") {
    let viewModel = SongsViewModel()
    viewModel.searchQuery = "test"
    return SongsView(viewModel: viewModel)
        .theme(DefaultTheme())
}
