//
//  CollectionArtworkSlotView.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI
import UniformTypeIdentifiers

/// One cell in the collection’s fixed 2×2 artwork grid.
struct CollectionArtworkSlotView: View {
    let slot: CollectionArtworkSlot
    let isSelected: Bool
    let isCover: Bool
    let onSelect: () -> Void
    let onAdd: () -> Void
    let onDropArtwork: (UUID) -> Void

    var body: some View {
        Group {
            if slot.isEmpty {
                emptySlot
            } else {
                filledSlot
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
        .onTapGesture {
            if slot.isEmpty {
                onAdd()
            } else {
                onSelect()
            }
        }
        .onDrag {
            guard let artworkID = slot.artworkID else {
                return NSItemProvider()
            }
            return NSItemProvider(object: artworkID.uuidString as NSString)
        }
        .onDrop(of: [.plainText, .text], isTargeted: nil) { providers in
            guard let provider = providers.first else { return false }
            _ = provider.loadObject(ofClass: NSString.self) { object, _ in
                guard let value = object as? String,
                      let artworkID = UUID(uuidString: value)
                else {
                    return
                }
                Task { @MainActor in
                    onDropArtwork(artworkID)
                }
            }
            return true
        }
    }

    private var emptySlot: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "plus")
                .font(.system(size: 28, weight: .light))
            Text("+ Add Artwork")
                .font(Typography.sectionTitle)
        }
        .foregroundStyle(Theme.Colors.subtleText)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .background(
            RoundedRectangle(cornerRadius: Theme.CornerRadius.panel)
                .strokeBorder(
                    style: StrokeStyle(lineWidth: 1.5, dash: [6, 4])
                )
                .foregroundStyle(Theme.Colors.panelBorder)
        )
        .background(Theme.Colors.placeholderFill)
        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
        .overlay(alignment: .topLeading) {
            positionBadge
                .padding(Theme.Spacing.xs)
        }
    }

    private var filledSlot: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ZStack {
                RoundedRectangle(cornerRadius: Theme.CornerRadius.md)
                    .fill(Theme.Colors.placeholderFill)

                Image(systemName: "photo")
                    .font(.system(size: 28, weight: .light))
                    .foregroundStyle(Theme.Colors.subtleText)
            }
            .aspectRatio(4 / 3, contentMode: .fit)
            .overlay(alignment: .topLeading) {
                positionBadge
                    .padding(Theme.Spacing.xs)
            }
            .overlay(alignment: .topTrailing) {
                if isCover {
                    Text("Cover")
                        .font(Typography.captionMedium)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, 2)
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.sm))
                        .padding(Theme.Spacing.xs)
                }
            }

            Text(slot.artwork?.name ?? slot.reference?.displayName ?? "Artwork")
                .font(Typography.sectionTitle)
                .lineLimit(1)

            Text(statusLabel)
                .font(Typography.captionMedium)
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
    }

    private var positionBadge: some View {
        Text("\(slot.position)")
            .font(Typography.captionMedium)
            .foregroundStyle(.primary)
            .frame(width: 22, height: 22)
            .background(Theme.Colors.panelBackground.opacity(0.95))
            .clipShape(Circle())
            .overlay {
                Circle()
                    .strokeBorder(Theme.Colors.panelBorder, lineWidth: 1)
            }
    }

    private var statusLabel: String {
        guard let status = slot.artwork?.status else { return "Unknown" }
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
