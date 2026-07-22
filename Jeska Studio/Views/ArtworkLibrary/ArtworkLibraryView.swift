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
    @State private var sidebarSelection: StudioSidebarItem? = .artworkLibrary

    private let columns = [
        GridItem(.adaptive(minimum: 180, maximum: 260), spacing: Theme.Spacing.md)
    ]

    init(viewModel: ArtworkLibraryViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? ArtworkLibraryViewModel())
    }

    var body: some View {
        NavigationSplitView {
            sidebar
        } content: {
            libraryContent
        } detail: {
            ArtworkInspectorView(selectedArtworkID: viewModel.selectedArtwork?.id)
        }
        .navigationSplitViewStyle(.balanced)
        .background(Theme.Colors.workspaceBackground)
        .task {
            viewModel.loadArtworks()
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
                    viewModel.importImage()
                },
                onGenerateArtwork: {
                    viewModel.generateArtwork()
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
private struct PreviewArtworkRepository: ArtworkRepository {
    let artworks: [Artwork]

    func fetchAll() throws -> [Artwork] {
        artworks.sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }

    func fetch(id: UUID) throws -> Artwork? {
        artworks.first { $0.id == id }
    }

    func create(_ artwork: Artwork) throws {}

    func update(_ artwork: Artwork) throws {}

    func delete(id: UUID) throws {}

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
