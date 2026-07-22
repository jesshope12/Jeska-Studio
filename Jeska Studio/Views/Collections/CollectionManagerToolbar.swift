//
//  CollectionManagerToolbar.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Toolbar for the Collection Manager.
struct CollectionManagerToolbar: View {
    @Binding var searchText: String
    var isSearchFocused: FocusState<Bool>.Binding
    let hasSelection: Bool
    let canChooseCover: Bool
    let canPublish: Bool
    let coverOptions: [(id: UUID, title: String)]
    let onNewCollection: () -> Void
    let onRename: () -> Void
    let onChooseCover: (UUID) -> Void
    let onPublish: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.xxs) {
                Button("New Collection", action: onNewCollection)
                    .buttonStyle(.studioToolbar)
                    .help("Create a new collection")

                Button("Rename", action: onRename)
                    .buttonStyle(.studioToolbar)
                    .disabled(!hasSelection)
                    .help(hasSelection ? "Rename the selected collection" : "Select a collection to rename")

                Menu("Choose Cover") {
                    if coverOptions.isEmpty {
                        Text("Add artwork first")
                    } else {
                        ForEach(coverOptions, id: \.id) { option in
                            Button(option.title) {
                                onChooseCover(option.id)
                            }
                        }
                    }
                }
                .disabled(!canChooseCover)
                .help(
                    canChooseCover
                        ? "Choose which artwork appears as the collection cover"
                        : "Add artwork before choosing a cover"
                )
            }
            .font(Typography.toolbarButton())

            Spacer(minLength: Theme.Spacing.md)

            Button("Publish", action: onPublish)
                .font(Typography.toolbarButton(.semibold))
                .buttonStyle(.borderedProminent)
                .controlSize(.regular)
                .disabled(!canPublish)
                .help(
                    canPublish
                        ? "Publish this collection as a Jeska package"
                        : "Requires 4 generated artworks"
                )

            TextField("Search collections", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: Theme.Layout.searchFieldMaxWidth)
                .font(Typography.body)
                .focused(isSearchFocused)
                .help("Filter collections by title")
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
