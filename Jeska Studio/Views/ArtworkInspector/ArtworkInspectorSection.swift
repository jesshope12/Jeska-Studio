//
//  ArtworkInspectorSection.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Labeled section container used by the Artwork Inspector.
struct ArtworkInspectorSection<Content: View>: View {
    let title: String
    @ViewBuilder private let content: () -> Content

    init(_ title: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Typography.panelLabel)
                .foregroundStyle(Theme.Colors.subtleText)
                .textCase(.uppercase)
                .tracking(0.4)

            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                content()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.Spacing.md)
            .background(Theme.Colors.panelBackground)
            .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.CornerRadius.panel)
                    .strokeBorder(Theme.Colors.panelBorder, lineWidth: Theme.Layout.panelBorderWidth)
            }
        }
    }
}

/// Simple label / value row for inspector metadata.
struct ArtworkInspectorInfoRow: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(label)
                .font(Typography.caption)
                .foregroundStyle(Theme.Colors.subtleText)

            Text(value)
                .font(Typography.body)
                .foregroundStyle(.primary)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    ArtworkInspectorSection("Metadata") {
        ArtworkInspectorInfoRow(label: "Title", value: "Harbour Morning")
        ArtworkInspectorInfoRow(label: "Status", value: "Generated")
    }
    .padding()
    .frame(width: Theme.Layout.inspectorWidth)
}
