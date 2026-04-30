//
//  SongRowView.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 25/04/2026.
//

import SwiftUI

struct SongRowView: View {
    @Environment(\.theme) private var theme
    let song: Song

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: song.artworkUrl) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(theme.primaryText.opacity(0.2))
                    .overlay {
                        Image(systemName: "music.note")
                            .foregroundColor(theme.tertiaryText)
                    }
            }
            .frame(width: 60, height: 60)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(song.trackName)
                    .font(.headline)
                    .foregroundColor(theme.primaryText)
                    .lineLimit(1)

                Text(song.artistName)
                    .font(.subheadline)
                    .foregroundColor(theme.secondaryText)
                    .lineLimit(1)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(theme.tertiaryText)
                .accessibilityHidden(true)
        }
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(song.trackName) by \(song.artistName)")
        .accessibilityHint("Double tap to play")
    }
}

#Preview {
    let theme = DefaultTheme()
    return SongRowView(song: MockiTunesService.createMockSongs()[0])
        .padding()
        .background(theme.backgroundColor.ignoresSafeArea())
        .theme(theme)
}
