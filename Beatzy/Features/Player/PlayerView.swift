//
//  PlayerView.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 25/04/2026.
//

import SwiftUI
import SwiftData

struct PlayerView: View {
    @Environment(\.theme) private var theme
    @State private var showMoreOptions = false
    @State private var showAlbum = false
    @State private var viewModel: PlayerViewModel

    init(viewModel: PlayerViewModel) {
        _viewModel = .init(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            albumArtwork
                .padding(.top, 64)
            
            Spacer()

            VStack {
                songInfoWithRepeat

                if let errorMessage = viewModel.errorMessage {
                    errorView(message: errorMessage)
                        .frame(maxWidth: .infinity)
                } else {
                    progressBar
                    playbackControls
                }
            }
        }
        .padding()
        .background(theme.backgroundColor.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Now Playing")
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showMoreOptions = true
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.title3)
                        .foregroundColor(theme.secondaryText)
                }
                .accessibilityLabel("More options")
            }
        }
        .sheet(isPresented: $showMoreOptions) {
            MoreOptionsSheet(
                song: viewModel.song,
                onViewAlbum: {
                    showMoreOptions = false
                    showAlbum = true
                }
            )
        }
        .navigationDestination(isPresented: $showAlbum) {
            AlbumView(
                album: viewModel.albumData,
                onSongTap: { selectedSong in
                    showAlbum = false
                    Task {
                        await viewModel.switchToSong(selectedSong)
                    }
                }
            )
        }
        .task {
            await viewModel.loadAudio()
            await viewModel.loadAlbumIfNeeded()
        }
    }

    @ViewBuilder
    private var songInfoWithRepeat: some View {
        HStack(alignment: .bottom) {
            songInfo

            Button {
                viewModel.toggleRepeat()
            } label: {
                Image(systemName: "repeat")
                    .font(.system(size: 24))
                    .foregroundStyle(viewModel.isRepeatEnabled ? theme.primaryText : theme.tertiaryText)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Repeat")
            .accessibilityValue(viewModel.isRepeatEnabled ? "On" : "Off")
            .accessibilityHint("Double tap to toggle repeat")
        }
    }

    private var albumArtwork: some View {
        AsyncImage(url: viewModel.song.highResArtworkUrl) { image in
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
        } placeholder: {
            Rectangle()
                .fill(theme.primaryText.opacity(0.2))
                .overlay {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(theme.primaryText)
                            .scaleEffect(2)
                            .accessibilityLabel("Loading audio")
                    } else {
                        Image(systemName: "music.note")
                            .font(.system(size: 80))
                            .foregroundColor(theme.tertiaryText)
                    }
                }
        }
        .aspectRatio(contentMode: .fit)
        .cornerRadius(32)
        .padding(.horizontal, 50)
        .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
        .accessibilityLabel("Album artwork for \(viewModel.song.collectionName ?? viewModel.song.trackName)")
        .accessibilityHidden(viewModel.isLoading)
    }

    private var songInfo: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.song.trackName)
                .font(.title.bold())
                .foregroundColor(theme.primaryText)
                .lineLimit(2)

            Text(viewModel.song.artistName)
                .font(.title3)
                .foregroundColor(theme.secondaryText)
            
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .multilineTextAlignment(.leading)
    }

    private var progressBar: some View {
        VStack(spacing: 8) {
            CircularSlider(
                value: Binding(
                    get: { viewModel.progress },
                    set: { viewModel.updateSeekPosition(to: $0) }
                ),
                onEditingChanged: { editing in
                    if !editing {
                        viewModel.commitSeek()
                    }
                }
            )
            .accessibilityLabel("Playback position")
            .accessibilityValue("\(viewModel.currentTimeFormatted) of \(viewModel.durationFormatted)")
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment:
                    let newProgress = min(viewModel.progress + 0.05, 1.0)
                    viewModel.updateSeekPosition(to: newProgress)
                    viewModel.commitSeek()
                case .decrement:
                    let newProgress = max(viewModel.progress - 0.05, 0.0)
                    viewModel.updateSeekPosition(to: newProgress)
                    viewModel.commitSeek()
                @unknown default:
                    break
                }
            }

            HStack {
                Text(viewModel.currentTimeFormatted)
                Spacer()
                Text(viewModel.durationFormatted)
            }
            .font(.caption)
            .foregroundColor(theme.tertiaryText)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Time: \(viewModel.currentTimeFormatted) of \(viewModel.durationFormatted)")
        }
    }

    private var playbackControls: some View {
        HStack(spacing: 26) {
            Button {
                Task {
                    await viewModel.previousSong()
                }
            } label: {
                Image(systemName: "backward.end.alt.fill")
                    .font(.system(size: 32))
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            .disabled(viewModel.isLoading || !viewModel.canGoPrevious)
            .accessibilityLabel("Previous song")
            .accessibilityHint(viewModel.canGoPrevious ? "Double tap to play previous song in album" : "No previous song available")
            .symbolEffect(.bounce, value: viewModel.song.trackId)

            Button {
                viewModel.togglePlayPause()
            } label: {
                Image(systemName: viewModel.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 32))
                    .frame(width: 72, height: 72)
                    .background(.ultraThinMaterial)
                    .clipShape(.circle)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            .disabled(viewModel.isLoading)
            .accessibilityLabel(viewModel.isPlaying ? "Pause" : "Play")
            .accessibilityHint("Double tap to \(viewModel.isPlaying ? "pause" : "play") \(viewModel.song.trackName)")

            Button {
                Task {
                    await viewModel.nextSong()
                }
            } label: {
                Image(systemName: "forward.end.alt.fill")
                    .font(.system(size: 32))
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            .disabled(viewModel.isLoading || !viewModel.canGoNext)
            .accessibilityLabel("Next song")
            .accessibilityHint(viewModel.canGoNext ? "Double tap to play next song in album" : "No next song available")
            .symbolEffect(.bounce, value: viewModel.song.trackId)
        }
        .foregroundStyle(theme.primaryText)
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(theme.secondaryText)

            Text("Unable to Load Audio")
                .font(.headline)
                .foregroundColor(theme.primaryText)

            Text(message)
                .font(.subheadline)
                .foregroundColor(theme.tertiaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button {
                Task {
                    await viewModel.loadAudio()
                }
            } label: {
                Text("Retry")
                    .font(.headline)
                    .foregroundColor(theme.primaryText)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(theme.primaryText.opacity(0.2))
                    .cornerRadius(12)
            }
        }
        .padding()
    }
}

#Preview {
    NavigationStack {
        PlayerView(viewModel: .init(song: MockiTunesService.createMockSongs()[0],
                                    audioService: MockAudioPlayerService()))
    }
    .theme(DefaultTheme())
    .audioService(MockAudioPlayerService())
}
