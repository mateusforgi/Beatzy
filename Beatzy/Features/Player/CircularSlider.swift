//
//  CircularSlider.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 28/04/2026.
//

import SwiftUI

struct CircularSlider: View {
    @Binding var value: Double
    let onEditingChanged: (Bool) -> Void

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.3))
                    .frame(height: 8)

                Capsule()
                    .fill(Color.white)
                    .frame(width: geometry.size.width * value, height: 8)

                Circle()
                    .fill(Color.white)
                    .frame(width: 24, height: 24)
                    .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                    .offset(x: geometry.size.width * value - 8)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { dragValue in
                                let percentage = min(max(0, dragValue.location.x / geometry.size.width), 1)
                                onEditingChanged(true)
                                value = percentage
                            }
                            .onEnded { _ in
                                onEditingChanged(false)
                            }
                    )
            }
        }
        .frame(height: 20)
    }
}
