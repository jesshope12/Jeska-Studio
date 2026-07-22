//
//  AddToCollectionSheet.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Sheet for assigning the selected artwork to an existing collection.
struct AddToCollectionSheet: View {
    let collections: [Collection]
    let onSelect: (Collection) -> Void
    let onCancel: () -> Void

    var body: some View {
        NavigationStack {
            Group {
                if collections.isEmpty {
                    ContentUnavailableView(
                        "No Collections",
                        systemImage: "rectangle.stack",
                        description: Text("Create a collection before assigning artwork.")
                    )
                } else {
                    List(collections) { collection in
                        Button {
                            onSelect(collection)
                        } label: {
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(collection.title)
                                    .font(Typography.sectionTitle)
                                    .foregroundStyle(.primary)

                                Text("\(collection.artworkCount) of \(Collection.completeArtworkCount) artworks")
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
            .navigationTitle("Add to Collection")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                }
            }
        }
        .frame(minWidth: 360, minHeight: 320)
    }
}
