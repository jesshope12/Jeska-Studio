//
//  StudioCardChrome.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Shared panel chrome for Artwork / Collection cards and filled slots.
///
/// Provides consistent corner radius, border, subtle shadow, hover wash,
/// and selected appearance. Motion stays fast and understated.
struct StudioCardChrome: ViewModifier {
    let isSelected: Bool
    var showsHover: Bool = true
    var cornerRadius: CGFloat = Theme.CornerRadius.panel
    var contentPadding: CGFloat = Theme.Spacing.md

    @State private var isHovered = false

    func body(content: Content) -> some View {
        content
            .padding(contentPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(Theme.Colors.panelBackground)

                    if isSelected {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(Theme.Colors.selectionFill)
                    } else if isHovered && showsHover {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(Theme.Colors.hoverFill)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(borderColor, lineWidth: borderWidth)
            }
            .shadow(
                color: .black.opacity(shadowOpacity),
                radius: shadowRadius,
                x: 0,
                y: shadowY
            )
            .contentShape(RoundedRectangle(cornerRadius: cornerRadius))
            .onHover { hovering in
                guard showsHover else { return }
                isHovered = hovering
            }
            .animation(Theme.Animation.selection, value: isSelected)
            .animation(Theme.Animation.hover, value: isHovered)
    }

    private var borderColor: Color {
        if isSelected {
            return Theme.Colors.selectionStroke
        }
        if isHovered && showsHover {
            return Theme.Colors.hoverBorder
        }
        return Theme.Colors.panelBorder
    }

    private var borderWidth: CGFloat {
        isSelected ? Theme.Layout.selectionBorderWidth : Theme.Layout.panelBorderWidth
    }

    private var shadowOpacity: Double {
        if isHovered && showsHover && !isSelected {
            return Theme.Elevation.cardHoverShadowOpacity
        }
        return Theme.Elevation.cardShadowOpacity
    }

    private var shadowRadius: CGFloat {
        if isHovered && showsHover && !isSelected {
            return Theme.Elevation.cardHoverShadowRadius
        }
        return Theme.Elevation.cardShadowRadius
    }

    private var shadowY: CGFloat {
        if isHovered && showsHover && !isSelected {
            return Theme.Elevation.cardHoverShadowY
        }
        return Theme.Elevation.cardShadowY
    }
}

extension View {
    /// Applies Studio card chrome with selection and optional hover.
    func studioCardChrome(
        isSelected: Bool = false,
        showsHover: Bool = true,
        cornerRadius: CGFloat = Theme.CornerRadius.panel,
        contentPadding: CGFloat = Theme.Spacing.md
    ) -> some View {
        modifier(
            StudioCardChrome(
                isSelected: isSelected,
                showsHover: showsHover,
                cornerRadius: cornerRadius,
                contentPadding: contentPadding
            )
        )
    }
}
