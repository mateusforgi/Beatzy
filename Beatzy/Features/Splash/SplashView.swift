//
//  SplashView.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 25/04/2026.
//

import SwiftUI

struct SplashView: View {
    @Binding var isPresented: Bool

    @State private var iconScale: CGFloat = 0.8

    var body: some View {
        VStack {
            Image(.musicalNote)
                .frame(width: 100, height: 100)
                .scaleEffect(iconScale)
                .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: iconScale)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .backgroundGradient()
        .onAppear {
            startAnimation()
        }
    }

    private func startAnimation() {
        iconScale = 1.0
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isPresented = false
        }
    }
}

#Preview {
    SplashView(isPresented: .constant(true))
}
