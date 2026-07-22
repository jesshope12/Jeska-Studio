//
//  ArtworkInspectorView.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Detail workspace for viewing and managing a selected artwork.
struct ArtworkInspectorView: View {
    let selectedArtworkID: UUID?

    @State private var viewModel: ArtworkInspectorViewModel

    init(
        selectedArtworkID: UUID?,
        viewModel: ArtworkInspectorViewModel? = nil
    ) {
        self.selectedArtworkID = selectedArtworkID
        _viewModel = State(initialValue: viewModel ?? ArtworkInspectorViewModel())
    }

    var body: some View {
        Group {
            if viewModel.hasSelection {
                inspectorContent
            } else if let loadErrorMessage = viewModel.loadErrorMessage {
                ContentUnavailableView(
                    "Unable to Load Artwork",
                    systemImage: "exclamationmark.triangle",
                    description: Text(loadErrorMessage)
                )
            } else {
                emptyState
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.workspaceBackground)
        .navigationTitle("Inspector")
        .onAppear {
            viewModel.updateSelection(artworkID: selectedArtworkID)
        }
        .onChange(of: selectedArtworkID) { _, newValue in
            viewModel.updateSelection(artworkID: newValue)
        }
    }

    // MARK: - Content

    private var inspectorContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                previewSection
                metadataSection
                generationSection
                collectionsSection
                actionsSection
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var previewSection: some View {
        ArtworkInspectorSection("Preview") {
            ZStack {
                RoundedRectangle(cornerRadius: Theme.CornerRadius.md)
                    .fill(Theme.Colors.placeholderFill)

                Image(systemName: "photo")
                    .font(.system(size: 40, weight: .light))
                    .foregroundStyle(Theme.Colors.subtleText)
            }
            .aspectRatio(4 / 3, contentMode: .fit)
            .accessibilityHidden(true)

            Text(viewModel.title)
                .font(Typography.sectionTitle)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var metadataSection: some View {
        ArtworkInspectorSection("Metadata") {
            ArtworkInspectorInfoRow(label: "Title", value: viewModel.title)
            ArtworkInspectorInfoRow(label: "UUID", value: viewModel.uuidString)
            ArtworkInspectorInfoRow(label: "Status", value: viewModel.statusLabel)
            ArtworkInspectorInfoRow(label: "Created", value: viewModel.createdDateLabel)
            ArtworkInspectorInfoRow(label: "Modified", value: viewModel.modifiedDateLabel)
        }
    }

    private var generationSection: some View {
        ArtworkInspectorSection("Generation") {
            ArtworkInspectorInfoRow(label: "Difficulty", value: viewModel.difficultyLabel)
            ArtworkInspectorInfoRow(label: "Palette size", value: viewModel.paletteSizeLabel)
            ArtworkInspectorInfoRow(label: "Region count", value: viewModel.regionCountLabel)
        }
    }

    private var collectionsSection: some View {
        ArtworkInspectorSection("Collections") {
            Text(viewModel.collectionMembershipLabel)
                .font(Typography.body)
                .foregroundStyle(
                    viewModel.collectionTitles.isEmpty
                        ? Theme.Colors.subtleText
                        : .primary
                )
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var actionsSection: some View {
        ArtworkInspectorSection("Actions") {
            VStack(spacing: Theme.Spacing.xs) {
                actionButton("Regenerate", systemImage: "arrow.clockwise") {
                    viewModel.regenerate()
                }
                actionButton("Duplicate", systemImage: "plus.square.on.square") {
                    viewModel.duplicate()
                }
                actionButton("Delete", systemImage: "trash", role: .destructive) {
                    viewModel.delete()
                }
                actionButton("Add to Collection", systemImage: "rectangle.stack.badge.plus") {
                    viewModel.addToCollection()
                }
            }
        }
    }

    private func actionButton(
        _ title: String,
        systemImage: String,
        role: ButtonRole? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(role: role, action: action) {
            Label(title, systemImage: systemImage)
                .font(Typography.toolbarButton())
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Artwork Selected", systemImage: "sidebar.right")
        } description: {
            Text("Select an artwork to view its details.")
        }
    }
}

#if DEBUG
#Preview("Empty") {
    ArtworkInspectorView(selectedArtworkID: nil)
        .frame(width: Theme.Layout.inspectorWidth + 40, height: 720)
}

#Preview("Selected") {
    let artwork = Artwork(
        name: "Harbour Morning",
        modifiedDate: Date().addingTimeInterval(-86_400),
        status: .generated
    )
    let artworkRepository = PreviewInspectorArtworkRepository(artworks: [artwork])
    let collectionRepository = PreviewInspectorCollectionRepository(
        collections: [
            Collection(
                title: "Coastal Series",
                artworkReferences: [
                    ArtworkReference(artworkID: artwork.id, displayName: artwork.name, sortOrder: 0)
                ]
            )
        ]
    )

    return ArtworkInspectorView(
        selectedArtworkID: artwork.id,
        viewModel: ArtworkInspectorViewModel(
            artworkRepository: artworkRepository,
            collectionRepository: collectionRepository
        )
    )
    .frame(width: Theme.Layout.inspectorWidth + 40, height: 720)
}

private struct PreviewInspectorArtworkRepository: ArtworkRepository {
    let artworks: [Artwork]

    func fetchAll() throws -> [Artwork] { artworks }
    func fetch(id: UUID) throws -> Artwork? { artworks.first { $0.id == id } }
    func create(_ artwork: Artwork) throws {}
    func update(_ artwork: Artwork) throws {}
    func delete(id: UUID) throws {}
}

private struct PreviewInspectorCollectionRepository: CollectionRepository {
    let collections: [Collection]

    func fetchAll() throws -> [Collection] { collections }
    func fetch(id: UUID) throws -> Collection? { collections.first { $0.id == id } }
    func create(_ collection: Collection) throws {}
    func update(_ collection: Collection) throws {}
    func delete(id: UUID) throws {}
}
#endif
