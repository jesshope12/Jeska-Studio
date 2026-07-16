//
//  Typography.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import SwiftUI

/// Semantic typography styles using the system font for a native macOS feel.
enum Typography {

    static let windowTitle = Font.system(size: 15, weight: .semibold)
    static let sectionTitle = Font.system(size: 13, weight: .semibold)
    static let panelLabel = Font.system(size: 12, weight: .medium)
    static let body = Font.system(size: 13, weight: .regular)
    static let callout = Font.system(size: 12, weight: .regular)
    static let caption = Font.system(size: 11, weight: .regular)
    static let captionMedium = Font.system(size: 11, weight: .medium)

    static func toolbarButton(_ weight: Font.Weight = .medium) -> Font {
        Font.system(size: 13, weight: weight)
    }

    static let heroTitle = Font.system(size: 28, weight: .semibold)
    static let heroSubtitle = Font.system(size: 15, weight: .regular)
}
