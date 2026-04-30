//
//  BeatzyApp.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 25/04/2026.
//

import SwiftUI
import SwiftData

@main
struct BeatzyApp: App {
    init() {
        AppServices.start()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

struct RootView: View {
    private let theme: Theme = DefaultTheme()
    private let audioService: AudioPlayerService = AVAudioPlayerService()
    @State private var showingSplash: Bool = true

    var body: some View {
        Group {
            if showingSplash {
                SplashView(isPresented: $showingSplash)
            } else {
                SongsView(viewModel: .init())
            }
        }
        .animation(.easeInOut(duration: 0.5), value: showingSplash)
        .theme(theme)
        .audioService(audioService)
    }
}
