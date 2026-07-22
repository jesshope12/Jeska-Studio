//
//  CollectionInspectorView.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Read-only inspector for the selected collection.
struct CollectionInspectorView: View {
    let collection: Collection?
    let coverArtwork: Artwork?
    let publishingStatus: String
    let artworkCount: Int

    var body: some View {
        Group {
            if let collection {
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                        metadataSection(collection)
                        coverSection
                        countSection
                        publishingSection
                        versionSection(collection)
                    }
                    .padding(Theme.Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .id(collection.id)
                }
                .transition(.opacity)
            } else {
                ContentUnavailableView {
                    Label("No Collection Selected", systemImage: "sidebar.right")
                } description: {
                    Text("Select a collection to inspect its details.")
                }
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.workspaceBackground)
        .navigationTitle("Inspector")
        .animation(Theme.Animation.content, value: collection?.id)
    }

    private func metadataSection(_ collection: Collection) -> some View {
        ArtworkInspectorSection("Metadata") {
            ArtworkInspectorInfoRow(label: "Title", value: collection.title)
            ArtworkInspectorInfoRow(
                label: "Subtitle",
                value: collection.subtitle?.nilIfEmpty ?? "—"
            )
            ArtworkInspectorInfoRow(
                label: "Theme",
                value: collection.metadata.theme?.nilIfEmpty ?? "—"
            )
            ArtworkInspectorInfoRow(
                label: "Difficulty",
                value: collection.metadata.difficulty?.rawValue.capitalized ?? "—"
            )
            ArtworkInspectorInfoRow(
                label: "Modified",
                value: Self.dateFormatter.string(from: collection.modifiedDate)
            )
        }
    }

    private var coverSection: some View {
        ArtworkInspectorSection("Cover") {
            if let coverArtwork {
                HStack(spacing: Theme.Spacing.sm) {
                    ArtworkThumbnailView(
                        artworkID: coverArtwork.id,
                        cornerRadius: Theme.CornerRadius.sm,
                        placeholderSymbolSize: 16
                    )
                    .frame(width: 56, height: 42)

                    Text(coverArtwork.name)
                        .font(Typography.body)
                        .lineLimit(2)
                }
            } else {
                Text("No cover selected")
                    .font(Typography.body)
                    .foregroundStyle(Theme.Colors.subtleText)
            }
        }
    }

    private var countSection: some View {
        ArtworkInspectorSection("Artwork") {
            ArtworkInspectorInfoRow(
                label: "Count",
                value: "\(artworkCount) of \(Collection.completeArtworkCount)"
            )
        }
    }

    private var publishingSection: some View {
        ArtworkInspectorSection("Publishing") {
            ArtworkInspectorInfoRow(label: "Status", value: publishingStatus)
        }
    }

    private func versionSection(_ collection: Collection) -> some View {
        ArtworkInspectorSection("Version") {
            ArtworkInspectorInfoRow(
                label: "Version",
                value: collection.metadata.version
            )
        }
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}

private extension String {
    var nilIfEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
