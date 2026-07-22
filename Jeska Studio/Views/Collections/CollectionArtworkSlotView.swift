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
    let onOpen: () -> Void
    let onMakeCover: () -> Void
    let onRemove: () -> Void
    let onDropArtwork: (UUID) -> Void

    @State private var isHovered = false
    @State private var isDropTargeted = false

    var body: some View {
        Group {
            if slot.isEmpty {
                emptySlot
            } else {
                filledSlot
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
        .overlay {
            if isDropTargeted {
                RoundedRectangle(cornerRadius: Theme.CornerRadius.panel)
                    .strokeBorder(
                        Theme.Colors.dropTargetStroke,
                        lineWidth: Theme.Layout.selectionBorderWidth
                    )
                    .background(
                        RoundedRectangle(cornerRadius: Theme.CornerRadius.panel)
                            .fill(Theme.Colors.dropTargetFill)
                    )
                    .allowsHitTesting(false)
            }
        }
        .onTapGesture(count: 2) {
            guard !slot.isEmpty else { return }
            onOpen()
        }
        .onTapGesture {
            if slot.isEmpty {
                onAdd()
            } else {
                withAnimation(Theme.Animation.selection) {
                    onSelect()
                }
            }
        }
        .onHover { isHovered = $0 }
        .animation(Theme.Animation.hover, value: isHovered)
        .animation(Theme.Animation.selection, value: isDropTargeted)
        .contextMenu {
            if !slot.isEmpty {
                Button("Make Cover", action: onMakeCover)
                    .disabled(isCover)
                Divider()
                Button("Remove from Collection", role: .destructive, action: onRemove)
            }
        }
        .onDrag {
            guard let artworkID = slot.artworkID else {
                return NSItemProvider()
            }
            return NSItemProvider(object: artworkID.uuidString as NSString)
        }
        .onDrop(of: [.plainText, .text], isTargeted: $isDropTargeted) { providers in
            guard let provider = providers.first else { return false }
            _ = provider.loadObject(ofClass: NSString.self) { object, _ in
                guard let value = object as? String,
                      let artworkID = UUID(uuidString: value)
                else {
                    return
                }
                Task { @MainActor in
                    withAnimation(Theme.Animation.content) {
                        onDropArtwork(artworkID)
                    }
                }
            }
            return true
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var emptySlot: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .light))
            Text("Add Artwork")
                .font(Typography.sectionTitle)
        }
        .foregroundStyle(Theme.Colors.subtleText)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .background {
            RoundedRectangle(cornerRadius: Theme.CornerRadius.panel)
                .fill(isHovered ? Theme.Colors.hoverFill : Theme.Colors.placeholderFill)
        }
        .overlay {
            RoundedRectangle(cornerRadius: Theme.CornerRadius.panel)
                .strokeBorder(
                    isHovered ? Theme.Colors.hoverBorder : Theme.Colors.panelBorder,
                    style: StrokeStyle(lineWidth: Theme.Layout.panelBorderWidth, dash: [5, 5])
                )
        }
        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
        .overlay(alignment: .topLeading) {
            positionBadge
                .padding(Theme.Spacing.xs)
        }
        .accessibilityLabel("Empty slot \(slot.position). Add artwork.")
    }

    private var filledSlot: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            ArtworkThumbnailView(artworkID: slot.artworkID)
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

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(slot.artwork?.name ?? slot.reference?.displayName ?? "Artwork")
                    .font(Typography.sectionTitle)
                    .lineLimit(1)

                Text(statusLabel)
                    .font(Typography.captionMedium)
                    .foregroundStyle(Theme.Colors.subtleText)
            }
        }
        .studioCardChrome(isSelected: isSelected)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint("Double-click to open artwork")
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
            .accessibilityHidden(true)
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

    private var accessibilityLabel: String {
        let name = slot.artwork?.name ?? slot.reference?.displayName ?? "Artwork"
        let cover = isCover ? ", Cover" : ""
        return "\(name), \(statusLabel), slot \(slot.position)\(cover)"
    }
}
