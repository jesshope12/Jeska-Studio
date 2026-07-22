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
        HStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.xxs) {
                Button("Import Image", action: onImportImage)
                    .buttonStyle(.studioToolbar)
                    .help("Import a PNG or JPG into the Artwork Library")

                Button("Generate Artwork", action: onGenerateArtwork)
                    .buttonStyle(.studioToolbar)
                    .help("Open the generator for the selected artwork")
            }
            .font(Typography.toolbarButton())

            Spacer(minLength: Theme.Spacing.md)

            TextField("Search artwork", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: Theme.Layout.searchFieldMaxWidth)
                .font(Typography.body)
                .help("Filter artwork by name")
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
