//
//  AddArtworkPickerSheet.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Sheet for adding an Artwork Library item into the current collection.
struct AddArtworkPickerSheet: View {
    let artworks: [Artwork]
    let onSelect: (Artwork) -> Void
    let onCancel: () -> Void

    var body: some View {
        NavigationStack {
            Group {
                if artworks.isEmpty {
                    ContentUnavailableView(
                        "No Artwork Available to Add",
                        systemImage: "photo.on.rectangle.angled",
                        description: Text("Import or generate artwork in the Artwork Library first.")
                    )
                } else {
                    List(artworks) { artwork in
                        Button {
                            onSelect(artwork)
                        } label: {
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(artwork.name)
                                    .font(Typography.sectionTitle)
                                    .foregroundStyle(.primary)

                                Text(statusLabel(for: artwork.status))
                                    .font(Typography.caption)
                                    .foregroundStyle(Theme.Colors.subtleText)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("Add Artwork")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                }
            }
        }
        .frame(minWidth: 380, minHeight: 360)
    }

    private func statusLabel(for status: ArtworkStatus) -> String {
        switch status {
        case .draft:
            return "Draft"
        case .generated:
            return "Generated"
        case .assignedToCollection:
            return "In Collection"
        case .published:
            return "Published"
        }
    }
}
