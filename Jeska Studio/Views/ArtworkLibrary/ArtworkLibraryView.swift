//
//  ArtworkLibraryView.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Primary Studio workspace: Artwork Library with sidebar and inspector.
struct ArtworkLibraryView: View {
    @State private var viewModel: ArtworkLibraryViewModel
    @State private var inspectorViewModel: ArtworkInspectorViewModel
    @State private var sidebarSelection: StudioSidebarItem? = .artworkLibrary
    @State private var didConfigureInspector = false

    private let columns = [
        GridItem(.adaptive(minimum: 180, maximum: 260), spacing: Theme.Spacing.md)
    ]

    init(viewModel: ArtworkLibraryViewModel? = nil) {
        let artworkRepository = StudioRepositories.makeArtworkRepository()
        let collectionRepository = StudioRepositories.makeCollectionRepository()
        let libraryViewModel = viewModel ?? ArtworkLibraryViewModel(repository: artworkRepository)

        _viewModel = State(initialValue: libraryViewModel)
        _inspectorViewModel = State(
            initialValue: ArtworkInspectorViewModel(
                artworkRepository: artworkRepository,
                collectionRepository: collectionRepository
            )
        )
    }

    var body: some View {
        NavigationSplitView {
            sidebar
        } content: {
            libraryContent
        } detail: {
            ArtworkInspectorView(
                selectedArtworkID: viewModel.selectedArtwork?.id,
                viewModel: inspectorViewModel
            )
        }
        .navigationSplitViewStyle(.balanced)
        .background(Theme.Colors.workspaceBackground)
        .task {
            configureInspectorIfNeeded()
            viewModel.loadArtworks()
        }
        .fileImporter(
            isPresented: $viewModel.isShowingImporter,
            allowedContentTypes: ImageImportService.supportedContentTypes,
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                viewModel.importImage(from: url)
                inspectorViewModel.updateSelection(artworkID: viewModel.selectedArtwork?.id)
            }
        }
        .sheet(item: $viewModel.generatorSession) { session in
            GeneratorWorkspace(
                session: session,
                onSaveAndClose: { artwork in
                    viewModel.completeGeneration(with: artwork)
                    inspectorViewModel.updateSelection(artworkID: artwork.id)
                },
                onCancel: {
                    viewModel.dismissGenerator()
                }
            )
            .frame(
                minWidth: Theme.Window.minimumWidth,
                minHeight: Theme.Window.minimumHeight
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

    // MARK: - Sidebar

    private var sidebar: some View {
        List(selection: $sidebarSelection) {
            Label("Artwork Library", systemImage: "square.grid.2x2")
                .tag(StudioSidebarItem.artworkLibrary)
        }
        .listStyle(.sidebar)
        .navigationTitle("Jeska Studio")
        .navigationSplitViewColumnWidth(min: 160, ideal: 200, max: 260)
    }

    // MARK: - Library (middle column)

    private var libraryContent: some View {
        VStack(spacing: 0) {
            ArtworkLibraryToolbar(
                searchText: $viewModel.searchText,
                onImportImage: {
                    viewModel.beginImportImage()
                },
                onGenerateArtwork: {
                    viewModel.generateSelectedArtwork()
                }
            )

            Group {
                if viewModel.isLoading && viewModel.artworks.isEmpty {
                    ProgressView("Loading artwork…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let loadErrorMessage = viewModel.loadErrorMessage {
                    ContentUnavailableView(
                        "Unable to Load Artwork",
                        systemImage: "exclamationmark.triangle",
                        description: Text(loadErrorMessage)
                    )
                } else if viewModel.filteredArtworks.isEmpty {
                    emptyState
                } else {
                    artworkGrid
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Theme.Colors.workspaceBackground)
        .navigationTitle("Artwork Library")
        .navigationSplitViewColumnWidth(min: 420, ideal: 640)
    }

    private var artworkGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.md) {
                ForEach(viewModel.filteredArtworks) { artwork in
                    ArtworkCardView(
                        artwork: artwork,
                        isSelected: viewModel.selectedArtwork?.id == artwork.id
                    )
                    .onTapGesture {
                        viewModel.selectArtwork(artwork)
                    }
                }
            }
            .padding(Theme.Spacing.lg)
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Artwork Yet", systemImage: "photo.on.rectangle.angled")
        } description: {
            Text(
                viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? "Import an image or generate artwork to get started."
                    : "No artwork matches your search."
            )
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

    private func configureInspectorIfNeeded() {
        guard !didConfigureInspector else { return }
        didConfigureInspector = true

        inspectorViewModel.configure(
            onArtworksDidChange: { selectID in
                viewModel.loadArtworks()
                if let selectID {
                    viewModel.selectedArtwork = viewModel.artworks.first { $0.id == selectID }
                    inspectorViewModel.updateSelection(artworkID: selectID)
                } else {
                    inspectorViewModel.updateSelection(artworkID: viewModel.selectedArtwork?.id)
                }
            },
            onRequestGenerate: { artworkID in
                viewModel.openGenerator(for: artworkID)
            }
        )
    }
}

/// Sidebar destinations for the Studio shell.
///
/// Kept minimal — only Artwork Library is available.
private enum StudioSidebarItem: String, Hashable, Identifiable {
    case artworkLibrary

    var id: String { rawValue }
}

#if DEBUG
#Preview("Empty") {
    ArtworkLibraryView(
        viewModel: ArtworkLibraryViewModel(
            repository: PreviewArtworkRepository(artworks: [])
        )
    )
    .frame(width: Theme.Window.defaultWidth, height: Theme.Window.defaultHeight)
}

#Preview("Populated") {
    ArtworkLibraryView(
        viewModel: ArtworkLibraryViewModel(
            repository: PreviewArtworkRepository(artworks: PreviewArtworkRepository.sampleArtworks)
        )
    )
    .frame(width: Theme.Window.defaultWidth, height: Theme.Window.defaultHeight)
}

/// In-memory repository for SwiftUI previews only.
private final class PreviewArtworkRepository: ArtworkRepository {
    var artworks: [Artwork]

    init(artworks: [Artwork]) {
        self.artworks = artworks
    }

    func fetchAll() throws -> [Artwork] {
        artworks.sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }

    func fetch(id: UUID) throws -> Artwork? {
        artworks.first { $0.id == id }
    }

    func create(_ artwork: Artwork) throws {
        artworks.append(artwork)
    }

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

    static let sampleArtworks: [Artwork] = [
        Artwork(
            name: "Harbour Morning",
            modifiedDate: Date().addingTimeInterval(-86_400),
            status: .generated
        ),
        Artwork(
            name: "Quiet Meadow",
            modifiedDate: Date().addingTimeInterval(-172_800),
            status: .draft
        ),
        Artwork(
            name: "Coastal Path",
            modifiedDate: Date().addingTimeInterval(-604_800),
            status: .published
        ),
    ]
}
#endif
