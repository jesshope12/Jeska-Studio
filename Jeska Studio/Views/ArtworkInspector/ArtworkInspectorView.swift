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
                    .transition(.opacity)
            } else if let loadErrorMessage = viewModel.loadErrorMessage {
                ContentUnavailableView(
                    "Unable to Load Artwork",
                    systemImage: "exclamationmark.triangle",
                    description: Text(loadErrorMessage)
                )
            } else {
                emptyState
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.workspaceBackground)
        .navigationTitle("Inspector")
        .animation(Theme.Animation.content, value: selectedArtworkID)
        .onAppear {
            viewModel.updateSelection(artworkID: selectedArtworkID)
        }
        .onChange(of: selectedArtworkID) { _, newValue in
            withAnimation(Theme.Animation.content) {
                viewModel.updateSelection(artworkID: newValue)
            }
        }
        .confirmationDialog(
            "Delete Artwork?",
            isPresented: $viewModel.isShowingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                viewModel.confirmDelete()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("“\(viewModel.title)” will be permanently deleted. This cannot be undone.")
        }
        .sheet(isPresented: $viewModel.isShowingAddToCollectionSheet) {
            AddToCollectionSheet(
                collections: viewModel.availableCollections,
                onSelect: { collection in
                    viewModel.addToCollection(collection)
                },
                onCancel: {
                    viewModel.isShowingAddToCollectionSheet = false
                }
            )
        }
        .alert(
            "Unable to Complete Action",
            isPresented: actionErrorIsPresented
        ) {
            Button("OK", role: .cancel) {
                viewModel.dismissActionError()
            }
        } message: {
            Text(viewModel.actionErrorMessage ?? "")
        }
    }

    // MARK: - Content

    private var inspectorContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                previewSection
                metadataSection
                generationSection
                collectionsSection
                actionsSection
            }
            .padding(Theme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .id(selectedArtworkID)
        }
    }

    private var previewSection: some View {
        ArtworkInspectorSection("Preview") {
            ArtworkThumbnailView(
                artworkID: viewModel.artwork?.id,
                maxPixelSize: .detail,
                contentMode: .fit,
                placeholderSymbolSize: 40
            )
            .aspectRatio(4 / 3, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)

            TextField("Title", text: $viewModel.editingTitle)
                .textFieldStyle(.roundedBorder)
                .font(Typography.sectionTitle)
                .help("Artwork title")
                .onSubmit {
                    viewModel.commitRename()
                }
                .onExitCommand {
                    viewModel.editingTitle = viewModel.title
                }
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
                .help("Open the generator for this artwork")

                actionButton("Duplicate", systemImage: "plus.square.on.square") {
                    viewModel.duplicate()
                }
                .help("Duplicate this artwork")

                actionButton("Add to Collection", systemImage: "rectangle.stack.badge.plus") {
                    viewModel.beginAddToCollection()
                }
                .help("Add this artwork to a collection")

                Divider()
                    .padding(.vertical, Theme.Spacing.xxs)

                actionButton("Delete", systemImage: "trash", role: .destructive) {
                    viewModel.requestDelete()
                }
                .help("Delete this artwork permanently")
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
            Text("Select an artwork in the library to inspect it.")
        }
    }

    private var actionErrorIsPresented: Binding<Bool> {
        Binding(
            get: { viewModel.actionErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissActionError()
                }
            }
        )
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

private final class PreviewInspectorArtworkRepository: ArtworkRepository {
    var artworks: [Artwork]

    init(artworks: [Artwork]) {
        self.artworks = artworks
    }

    func fetchAll() throws -> [Artwork] { artworks }
    func fetch(id: UUID) throws -> Artwork? { artworks.first { $0.id == id } }
    func create(_ artwork: Artwork) throws { artworks.append(artwork) }
    func create(_ artwork: Artwork, copyingSourceImageFrom sourceURL: URL) throws {
        artworks.append(artwork)
    }
    func update(_ artwork: Artwork) throws {
        guard let index = artworks.firstIndex(where: { $0.id == artwork.id }) else { return }
        artworks[index] = artwork
    }
    func delete(id: UUID) throws {
        artworks.removeAll { $0.id == id }
    }
    func duplicate(id: UUID) throws -> Artwork {
        guard let original = artworks.first(where: { $0.id == id }) else {
            throw ArtworkPersistenceError.packageNotFound(URL(fileURLWithPath: "/"))
        }
        let copy = Artwork(
            id: UUID(),
            name: original.name.hasSuffix(" (Copy)") ? original.name : "\(original.name) (Copy)",
            asset: original.asset,
            metadata: original.metadata,
            status: original.status == .draft ? .draft : .generated
        )
        artworks.append(copy)
        return copy
    }
    func sourceImageURL(for id: UUID) throws -> URL? { nil }

    func saveRuntimeAssets(_ assets: ArtworkRuntimeAssets, for id: UUID) throws {}

    func loadRuntimeAssets(for id: UUID) throws -> ArtworkRuntimeAssets? { nil }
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
