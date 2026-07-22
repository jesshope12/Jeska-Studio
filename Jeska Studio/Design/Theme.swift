//
//  Theme.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import SwiftUI

/// Central design tokens for Jeska Studio's calm, premium macOS interface.
enum Theme {

    // MARK: - Window

    enum Window {
        static let defaultWidth: CGFloat = 1280
        static let defaultHeight: CGFloat = 800
        static let minimumWidth: CGFloat = 960
        static let minimumHeight: CGFloat = 640
    }

    // MARK: - Spacing

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: - Corner Radius

    enum CornerRadius {
        static let sm: CGFloat = 6
        static let md: CGFloat = 10
        /// Cards, inspector panels, and primary chrome.
        static let panel: CGFloat = 12
        static let lg: CGFloat = 14
    }

    // MARK: - Layout

    enum Layout {
        static let panelBorderWidth: CGFloat = 1
        static let selectionBorderWidth: CGFloat = 2
        static let toolbarHeight: CGFloat = 52
        static let inspectorWidth: CGFloat = 280
        static let searchFieldMaxWidth: CGFloat = 240

        static let sidebarMinWidth: CGFloat = 180
        static let sidebarIdealWidth: CGFloat = 220
        static let sidebarMaxWidth: CGFloat = 280
    }

    // MARK: - Elevation

    /// Very soft card lift — barely perceptible at rest, slightly stronger on hover.
    enum Elevation {
        static let cardShadowRadius: CGFloat = 4
        static let cardShadowY: CGFloat = 1
        static let cardShadowOpacity: Double = 0.05

        static let cardHoverShadowRadius: CGFloat = 7
        static let cardHoverShadowY: CGFloat = 2
        static let cardHoverShadowOpacity: Double = 0.08
    }

    // MARK: - Motion

    enum Animation {
        static let selection = SwiftUI.Animation.easeInOut(duration: 0.15)
        static let hover = SwiftUI.Animation.easeInOut(duration: 0.12)
        static let content = SwiftUI.Animation.easeInOut(duration: 0.18)
    }

    // MARK: - Colors

    enum Colors {
        static let panelBackground = Color(nsColor: .controlBackgroundColor)
        static let workspaceBackground = Color(nsColor: .windowBackgroundColor)
        static let panelBorder = Color.primary.opacity(0.08)
        static let subtleText = Color.secondary
        static let placeholderFill = Color.primary.opacity(0.04)

        /// Soft accent stroke for selected cards and slots.
        static let selectionStroke = Color.accentColor.opacity(0.75)
        /// Quiet fill so selection reads without a loud border alone.
        static let selectionFill = Color.accentColor.opacity(0.05)
        /// Subtle hover wash over panel chrome.
        static let hoverFill = Color.primary.opacity(0.035)
        /// Slightly stronger border on hover when not selected.
        static let hoverBorder = Color.primary.opacity(0.14)
        /// Drop destination highlight for collection slot reorder.
        static let dropTargetFill = Color.accentColor.opacity(0.12)
        static let dropTargetStroke = Color.accentColor.opacity(0.55)

        /// Subtle accent for highlighting the longest stage in diagnostics.
        static let diagnosticsAccent = Color.orange.opacity(0.85)
    }
}
