//
//  Theme.swift
//  Beatzy
//
//  Created by Mateus Forgiarini da Silva on 25/04/2026.
//

import SwiftUI

// MARK: - Theme Protocol
protocol Theme {
    var gradientStart: Color { get }
    var gradientEnd: Color { get }
    var primaryText: Color { get }
    var secondaryText: Color { get }
    var tertiaryText: Color { get }
    var backgroundColor: Color { get }
    var secondaryBackground: Color { get }
    var backgroundGradient: LinearGradient { get }
}

// MARK: - Default Theme
final class DefaultTheme: Theme {
    let gradientStart: Color = .black
    let gradientEnd: Color = Color(red: 0.0, green: 0.525, blue: 0.627, opacity: 1.0)
    let primaryText: Color = .white
    let secondaryText: Color = .white.opacity(0.8)
    let tertiaryText: Color = .white.opacity(0.6)
    let backgroundColor: Color = .black
    let secondaryBackground: Color = Color(red: 38/255, green: 38/255, blue: 38/255, opacity: 0.8)

    var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [gradientStart, gradientEnd],
            startPoint: .bottomLeading,
            endPoint: .topTrailing
        )
    }

    init() {}
}

// MARK: - Environment Key
private struct ThemeKey: EnvironmentKey {
    static let defaultValue: Theme = DefaultTheme()
}

extension EnvironmentValues {
    var theme: Theme {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}

// MARK: - View Extensions
extension View {
    func theme(_ theme: Theme) -> some View {
        self.environment(\.theme, theme)
    }

    func backgroundGradient() -> some View {
        BackgroundGradientView {
            self
        }
    }
}

// MARK: - Helper View
private struct BackgroundGradientView<Content: View>: View {
    @Environment(\.theme) private var theme
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .background {
                theme.backgroundGradient
                    .ignoresSafeArea()
            }
    }
}
