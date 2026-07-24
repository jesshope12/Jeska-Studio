//
//  CollectionPublishSheet.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Confirmation sheet before publishing a collection as a `.jeska` package.
struct CollectionPublishSheet: View {
    let collectionTitle: String
    let artworkCount: Int
    var coverArtworkID: UUID? = nil
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                HStack(alignment: .top, spacing: Theme.Spacing.md) {
                    ArtworkThumbnailView(
                        artworkID: coverArtworkID,
                        cornerRadius: Theme.CornerRadius.md,
                        placeholderSymbolSize: 22
                    )
                    .frame(width: 88, height: 66)

                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(collectionTitle)
                            .font(Typography.sectionTitle)
                            .foregroundStyle(.primary)

                        Text("Choose a destination, then publish as a Jeska package.")
                            .font(Typography.callout)
                            .foregroundStyle(Theme.Colors.subtleText)
                    }
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Label(
                        "\(artworkCount) of \(Collection.completeArtworkCount) artworks",
                        systemImage: "checkmark.circle.fill"
                    )
                    Label("All artworks are ready", systemImage: "checkmark.circle.fill")
                    Label("Creates a shareable .jeska package", systemImage: "shippingbox.fill")
                }
                .font(Typography.body)
                .foregroundStyle(Theme.Colors.subtleText)
                .symbolRenderingMode(.hierarchical)

                Spacer(minLength: 0)
            }
            .padding(Theme.Spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .navigationTitle("Publish Collection")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Publish", action: onConfirm)
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
        .frame(minWidth: 440, minHeight: 280)
    }
}
