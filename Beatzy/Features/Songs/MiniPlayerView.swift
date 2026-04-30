//
//  MiniPlayerView.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 27/04/2026.
//

import SwiftUI

struct MiniPlayerView: View {
    @Environment(\.theme) private var theme
    @Environment(\.audioService) private var audioService
    let song: Song
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                AsyncImage(url: song.artworkUrl) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(theme.primaryText.opacity(0.2))
                }
                .frame(width: 48, height: 48)
                .cornerRadius(8)
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(song.trackName)
                        .font(.subheadline.bold())
                        .foregroundColor(theme.primaryText)
                        .lineLimit(1)

                    Text(song.artistName)
                        .font(.caption)
                        .foregroundColor(theme.tertiaryText)
                        .lineLimit(1)
                }

                Spacer()

                Button {
                    if audioService.isPlaying {
                        audioService.pause()
                    } else {
                        audioService.play()
                    }
                } label: {
                    Image(systemName: audioService.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title2)
                        .foregroundColor(theme.primaryText)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(audioService.isPlaying ? "Pause" : "Play")
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 24)
            .background(theme.primaryText.opacity(0.5))
            .clipShape(.capsule)
            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: -5)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Now playing: \(song.trackName) by \(song.artistName)")
        .accessibilityHint("Double tap to open player")
    }
}
