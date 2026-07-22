//
//  ArtworkLibraryToolbar.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Toolbar for the Artwork Library: import, generate, and search.
struct ArtworkLibraryToolbar: View {
    @Binding var searchText: String
    let onImportImage: () -> Void
    let onGenerateArtwork: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button("Import Image", action: onImportImage)
                .font(Typography.toolbarButton())

            Button("Generate Artwork", action: onGenerateArtwork)
                .font(Typography.toolbarButton())

            Spacer(minLength: Theme.Spacing.md)

            TextField("Search", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: 260)
                .font(Typography.body)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(maxWidth: .infinity)
        .frame(minHeight: Theme.Layout.toolbarHeight)
        .background(Theme.Colors.panelBackground)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Theme.Colors.panelBorder)
                .frame(height: Theme.Layout.panelBorderWidth)
        }
    }
}

#Preview {
    ArtworkLibraryToolbar(
        searchText: .constant(""),
        onImportImage: {},
        onGenerateArtwork: {}
    )
}
