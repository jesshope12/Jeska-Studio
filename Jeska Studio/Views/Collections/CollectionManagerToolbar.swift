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
            Button("New Collection", action: onNewCollection)
                .font(Typography.toolbarButton())

            Button("Rename", action: onRename)
                .font(Typography.toolbarButton())
                .disabled(!hasSelection)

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
            .font(Typography.toolbarButton())
            .disabled(!canChooseCover)

            Spacer(minLength: Theme.Spacing.md)

            Button("Publish", action: onPublish)
                .font(Typography.toolbarButton(.semibold))
                .buttonStyle(.borderedProminent)
                .disabled(!canPublish)
                .help(
                    canPublish
                        ? "Publish this collection as a .jeska package"
                        : "Requires 4 generated artworks"
                )

            TextField("Search", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: 220)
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
