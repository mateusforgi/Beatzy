//
//  MoreOptionsSheet.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 26/04/2026.
//

import SwiftUI

struct MoreOptionsSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let song: Song
    let onViewAlbum: () -> Void

    @State private var contentHeight: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            // Handle
            RoundedRectangle(cornerRadius: 3)
                .fill(theme.primaryText.opacity(0.3))
                .frame(width: 40, height: 6)
                .padding(.top, 12)
                .padding(.bottom, 20)
                .accessibilityHidden(true)

            // Song Info
            VStack(alignment: .center, spacing: 4) {
                Text(song.trackName)
                    .font(.headline)
                    .foregroundColor(theme.primaryText)
                    .lineLimit(1)

                Text(song.artistName)
                    .font(.subheadline)
                    .foregroundColor(theme.secondaryText)
                    .lineLimit(1)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Options for \(song.trackName) by \(song.artistName)")

            if song.collectionName != nil {
                OptionButton(
                    icon: .musicNoteIcon,
                    title: "View Album"
                ) {
                    dismiss()
                    onViewAlbum()
                }
                .background(.ultraThinMaterial)
                .cornerRadius(12)
                .padding(.horizontal, 20)
            }

            Spacer()
        }
        .background(
            GeometryReader { contentGeometry in
                Color.clear.onAppear {
                    contentHeight = contentGeometry.size.height
                }
            }
        )
        .onGeometryChange(for: CGFloat.self, of: {$0.size.height }, action: { newValue in
            contentHeight = newValue
        })
        .background(theme.secondaryBackground.ignoresSafeArea())
        .presentationDetents([.height(contentHeight)])
        .presentationDragIndicator(.hidden)
    }
}

struct OptionButton: View {
    @Environment(\.theme) private var theme
    let icon: ImageResource
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(icon)
                    .font(.title3)
                    .frame(width: 24)
                    .foregroundColor(theme.primaryText)

                Text(title)
                    .font(.body)
                    .foregroundColor(theme.primaryText)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(theme.tertiaryText)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
}

#Preview {
    MoreOptionsSheet(
        song: MockiTunesService.createMockSongs()[0],
        onViewAlbum: {}
    )
    .theme(DefaultTheme())
}
