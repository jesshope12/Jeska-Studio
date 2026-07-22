//
//  CollectionPublishSheet.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Confirmation sheet before invoking CollectionPublisher.
struct CollectionPublishSheet: View {
    let collectionTitle: String
    let artworkCount: Int
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Publish “\(collectionTitle)” as a Jeska package?")
                    .font(Typography.sectionTitle)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Label(
                        "\(artworkCount) of \(Collection.completeArtworkCount) artworks",
                        systemImage: "checkmark.circle"
                    )
                    Label("All artworks are ready", systemImage: "checkmark.circle")
                    Label("Package will be written via CollectionPublisher", systemImage: "shippingbox")
                }
                .font(Typography.body)
                .foregroundStyle(Theme.Colors.subtleText)

                Spacer()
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
        .frame(minWidth: 420, minHeight: 260)
    }
}
