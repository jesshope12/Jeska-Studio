//
//  StudioToolbarButtonStyle.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Quiet hover treatment for in-content Studio toolbar controls.
struct StudioToolbarButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        StudioToolbarButtonLabel(configuration: configuration)
    }
}

private struct StudioToolbarButtonLabel: View {
    let configuration: ButtonStyleConfiguration
    @State private var isHovered = false

    var body: some View {
        configuration.label
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, Theme.Spacing.xxs)
            .background {
                RoundedRectangle(cornerRadius: Theme.CornerRadius.sm)
                    .fill(fillColor)
            }
            .onHover { isHovered = $0 }
            .animation(Theme.Animation.hover, value: isHovered)
            .animation(Theme.Animation.hover, value: configuration.isPressed)
    }

    private var fillColor: Color {
        if configuration.isPressed {
            return Color.primary.opacity(0.08)
        }
        if isHovered {
            return Theme.Colors.hoverFill
        }
        return .clear
    }
}

extension ButtonStyle where Self == StudioToolbarButtonStyle {
    static var studioToolbar: StudioToolbarButtonStyle { StudioToolbarButtonStyle() }
}
