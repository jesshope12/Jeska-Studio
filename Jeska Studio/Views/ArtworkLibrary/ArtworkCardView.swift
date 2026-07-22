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

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            previewPlaceholder

            Text(artwork.name)
                .font(Typography.sectionTitle)
                .foregroundStyle(.primary)
                .lineLimit(1)
                .truncationMode(.tail)

            Text(statusLabel)
                .font(Typography.captionMedium)
                .foregroundStyle(Theme.Colors.subtleText)

            Text(modifiedLabel)
                .font(Typography.caption)
                .foregroundStyle(Theme.Colors.subtleText)
        }
        .padding(Theme.Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.Colors.panelBackground)
        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.CornerRadius.panel)
                .strokeBorder(
                    isSelected ? Color.accentColor.opacity(0.85) : Theme.Colors.panelBorder,
                    lineWidth: isSelected ? 2 : Theme.Layout.panelBorderWidth
                )
        }
        .contentShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
    }

    private var previewPlaceholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.CornerRadius.md)
                .fill(Theme.Colors.placeholderFill)

            Image(systemName: "photo")
                .font(.system(size: 28, weight: .light))
                .foregroundStyle(Theme.Colors.subtleText)
        }
        .aspectRatio(4 / 3, contentMode: .fit)
        .accessibilityHidden(true)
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
        isSelected: true
    )
    .frame(width: 220)
    .padding()
}
