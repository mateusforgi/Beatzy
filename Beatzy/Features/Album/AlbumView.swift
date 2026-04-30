//
//  AlbumView.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 26/04/2026.
//

import SwiftUI

struct AlbumView: View {
    @Environment(\.theme) private var theme

    let album: AlbumData
    let onSongTap: (Song) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                albumHeader

                if album.isLoading {
                    loadingView
                } else if let errorMessage = album.errorMessage {
                    errorView(message: errorMessage)
                } else if album.songs.isEmpty {
                    emptyView
                } else {
                    songsList
                }
            }
            .padding()
        }
        .frame(maxWidth: .infinity)
        .background(theme.backgroundColor.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(album.albumName)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private var albumHeader: some View {
        VStack(spacing: 16) {
            AsyncImage(url: album.artworkUrl) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(theme.primaryText.opacity(0.2))
                    .overlay {
                        ProgressView()
                            .tint(theme.primaryText)
                    }
            }
            .frame(width: 120, height: 120)
            .cornerRadius(24)
            .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
            .accessibilityLabel("Album artwork for \(album.albumName)")

            VStack(spacing: 8) {
                Text(album.albumName)
                    .font(.title2.bold())
                    .foregroundColor(theme.primaryText)
                    .multilineTextAlignment(.center)

                Text(album.artistName)
                    .font(.title3)
                    .foregroundColor(theme.secondaryText)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Album: \(album.albumName) by \(album.artistName)")
        }
    }

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .tint(theme.primaryText)
                .scaleEffect(1.5)
            Text("Loading songs...")
                .foregroundColor(theme.primaryText)
                .font(.headline)
        }
        .padding(.top, 40)
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(theme.primaryText)
            Text("Error")
                .font(.title3.bold())
                .foregroundColor(theme.primaryText)
            Text(message)
                .foregroundColor(theme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 40)
    }

    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "music.note.list")
                .font(.system(size: 50))
                .foregroundColor(theme.primaryText)
            Text("No songs found")
                .font(.title3.bold())
                .foregroundColor(theme.primaryText)
        }
        .padding(.top, 40)
    }

    private var songsList: some View {
        LazyVStack(spacing: 12) {
            ForEach(album.songs) { song in
                Button {
                    onSongTap(song)
                } label: {
                    SongRowView(song: song)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    let mockSong = MockiTunesService.createMockSongs()[0]
    return NavigationStack {
        AlbumView(
            album: AlbumData(
                albumName: mockSong.collectionName ?? "Album",
                artistName: mockSong.artistName,
                artworkUrl: mockSong.highResArtworkUrl,
                songs: MockiTunesService.createMockSongs(),
                isLoading: false,
                errorMessage: nil
            ),
            onSongTap: { _ in }
        )
    }
    .theme(DefaultTheme())
}
