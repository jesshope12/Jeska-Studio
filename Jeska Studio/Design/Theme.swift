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
        static let lg: CGFloat = 14
        static let panel: CGFloat = 12
    }

    // MARK: - Layout

    enum Layout {
        static let panelBorderWidth: CGFloat = 1
        static let toolbarHeight: CGFloat = 52
        static let inspectorWidth: CGFloat = 280
    }

    // MARK: - Colors

    enum Colors {
        static let panelBackground = Color(nsColor: .controlBackgroundColor)
        static let workspaceBackground = Color(nsColor: .windowBackgroundColor)
        static let panelBorder = Color.primary.opacity(0.08)
        static let subtleText = Color.secondary
        static let placeholderFill = Color.primary.opacity(0.04)
        /// Subtle accent for highlighting the longest stage in diagnostics.
        static let diagnosticsAccent = Color.orange.opacity(0.85)
    }
}
