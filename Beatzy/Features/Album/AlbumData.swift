//
//  AlbumData.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 29/04/2026.
//

import Foundation

struct AlbumData {
    let albumName: String
    let artistName: String
    let artworkUrl: URL?
    let songs: [Song]
    let isLoading: Bool
    let errorMessage: String?
}
