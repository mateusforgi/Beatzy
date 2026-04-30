//
//  DataManagerProtocol.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 27/04/2026.
//

import Foundation

@MainActor
protocol DataManagerProtocol {
    func addRecentlyPlayed(_ song: Song)
    func getRecentlyPlayed(limit: Int) -> [Song]
}
