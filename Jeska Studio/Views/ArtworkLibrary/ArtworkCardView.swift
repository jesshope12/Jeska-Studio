//
//  ArtworkCardView.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Compact artwork summary card for the library grid.
struct ArtworkCardView: View {
    let artwork: Artwork
    let isSelected: Bool
    var isRenaming: Bool = false
    @Binding var renamingText: String
    var onCommitRename: () -> Void = {}
    var onCancelRename: () -> Void = {}

    @FocusState private var isRenameFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            ArtworkThumbnailView(artworkID: artwork.id)
                .aspectRatio(4 / 3, contentMode: .fit)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                if isRenaming {
                    TextField("Title", text: $renamingText)
                        .textFieldStyle(.plain)
                        .font(Typography.sectionTitle)
                        .focused($isRenameFocused)
                        .onSubmit(onCommitRename)
                        .onExitCommand(perform: onCancelRename)
                        .onAppear { isRenameFocused = true }
                } else {
                    Text(artwork.name)
                        .font(Typography.sectionTitle)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }

                Text(statusLabel)
                    .font(Typography.captionMedium)
                    .foregroundStyle(Theme.Colors.subtleText)

                Text(modifiedLabel)
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
            }
        }
        .studioCardChrome(isSelected: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityLabel("\(artwork.name), \(statusLabel)")
    }

    private var statusLabel: String {
        switch artwork.status {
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

    private var modifiedLabel: String {
        "Modified \(Self.modifiedDateFormatter.string(from: artwork.modifiedDate))"
    }

    private static let modifiedDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
}

#Preview {
    ArtworkCardView(
        artwork: Artwork(
            name: "Harbour Morning",
            modifiedDate: Date().addingTimeInterval(-86_400),
            status: .generated
        ),
        isSelected: true,
        renamingText: .constant("Harbour Morning")
    )
    .frame(width: 220)
    .padding()
}
