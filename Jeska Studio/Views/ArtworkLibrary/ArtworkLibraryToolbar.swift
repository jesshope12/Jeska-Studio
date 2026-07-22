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
    var isSearchFocused: FocusState<Bool>.Binding
    let onImportImage: () -> Void
    let onGenerateArtwork: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.xxs) {
                Button("Import Image", action: onImportImage)
                    .buttonStyle(.studioToolbar)
                    .help("Import artwork into the Studio")

                Button("Generate Artwork", action: onGenerateArtwork)
                    .buttonStyle(.studioToolbar)
                    .help("Generate paint-by-number artwork from the selection")
            }
            .font(Typography.toolbarButton())

            Spacer(minLength: Theme.Spacing.md)

            TextField("Search artwork", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: Theme.Layout.searchFieldMaxWidth)
                .font(Typography.body)
                .focused(isSearchFocused)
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
