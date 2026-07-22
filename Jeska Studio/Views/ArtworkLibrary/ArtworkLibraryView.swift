//
//  ArtworkLibraryView.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Primary Studio workspace: Artwork Library with sidebar and inspector.
struct ArtworkLibraryView: View {
    @Binding var destination: StudioDestination
    @State private var viewModel: ArtworkLibraryViewModel
    @State private var inspectorViewModel: ArtworkInspectorViewModel
    @State private var didConfigureInspector = false
    @State private var renamingArtworkID: UUID?
    @State private var renamingText = ""
    @FocusState private var isSearchFocused: Bool

    private let columns = [
        GridItem(.adaptive(minimum: 180, maximum: 260), spacing: Theme.Spacing.md)
    ]

    init(
        destination: Binding<StudioDestination> = .constant(.artworkLibrary),
        viewModel: ArtworkLibraryViewModel? = nil
    ) {
        _destination = destination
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
            .navigationSplitViewColumnWidth(
                min: 260,
                ideal: Theme.Layout.inspectorWidth + 40,
                max: 360
            )
        }
        .navigationSplitViewStyle(.balanced)
        .background(Theme.Colors.workspaceBackground)
        .focusedValue(\.studioCommandActions, commandActions)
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
                onGenerationCompleted: { artwork in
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
            "Generation Complete",
            isPresented: successMessageIsPresented
        ) {
            Button("OK", role: .cancel) {
                viewModel.dismissSuccessMessage()
            }
        } message: {
            Text(viewModel.successMessage ?? "")
        }
        .alert(
            "Unable to Complete Action",
            isPresented: actionErrorIsPresented
        ) {
            Button("OK", role: .cancel) {
                viewModel.dismissActionError()
                inspectorViewModel.dismissActionError()
            }
        } message: {
            Text(viewModel.actionErrorMessage ?? inspectorViewModel.actionErrorMessage ?? "")
        }
    }

    // MARK: - Sidebar

    private var sidebar: some View {
        List(selection: $destination) {
            Section("Studio") {
                ForEach(StudioDestination.allCases) { item in
                    Label(item.title, systemImage: item.systemImage)
                        .tag(item)
                }
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("Jeska Studio")
        .navigationSplitViewColumnWidth(
            min: Theme.Layout.sidebarMinWidth,
            ideal: Theme.Layout.sidebarIdealWidth,
            max: Theme.Layout.sidebarMaxWidth
        )
    }

    // MARK: - Library (middle column)

    private var libraryContent: some View {
        VStack(spacing: 0) {
            ArtworkLibraryToolbar(
                searchText: $viewModel.searchText,
                isSearchFocused: $isSearchFocused,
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
                        isSelected: viewModel.selectedArtwork?.id == artwork.id,
                        isRenaming: renamingArtworkID == artwork.id,
                        renamingText: $renamingText,
                        onCommitRename: { commitInlineRename() },
                        onCancelRename: { cancelInlineRename() }
                    )
                    .onTapGesture(count: 2) {
                        openArtwork(artwork)
                    }
                    .onTapGesture {
                        withAnimation(Theme.Animation.selection) {
                            selectArtwork(artwork)
                        }
                    }
                    .contextMenu {
                        artworkContextMenu(for: artwork)
                    }
                }
            }
            .padding(Theme.Spacing.lg)
        }
    }

    @ViewBuilder
    private func artworkContextMenu(for artwork: Artwork) -> some View {
        Button("Open") {
            openArtwork(artwork)
        }
        Button("Regenerate") {
            selectArtwork(artwork)
            viewModel.openGenerator(for: artwork.id)
        }
        Divider()
        Button("Duplicate") {
            selectArtwork(artwork)
            inspectorViewModel.duplicate()
        }
        Button("Rename") {
            beginInlineRename(for: artwork)
        }
        Button("Add to Collection") {
            selectArtwork(artwork)
            inspectorViewModel.beginAddToCollection()
        }
        Divider()
        Button("Delete", role: .destructive) {
            selectArtwork(artwork)
            inspectorViewModel.requestDelete()
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label(
                viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? "No Artwork Yet"
                    : "No Results",
                systemImage: viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? "photo.on.rectangle.angled"
                    : "magnifyingglass"
            )
        } description: {
            Text(
                viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? "Import an image to begin, or generate artwork from a selection."
                    : "Try a different search."
            )
        } actions: {
            if viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Button("Import Image") {
                    viewModel.beginImportImage()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    // MARK: - Selection / rename

    private func selectArtwork(_ artwork: Artwork) {
        if renamingArtworkID != nil, renamingArtworkID != artwork.id {
            cancelInlineRename()
        }
        viewModel.selectArtwork(artwork)
        inspectorViewModel.updateSelection(artworkID: artwork.id)
    }

    private func openArtwork(_ artwork: Artwork) {
        selectArtwork(artwork)
        viewModel.openGenerator(for: artwork.id)
    }

    private func beginInlineRename(for artwork: Artwork) {
        selectArtwork(artwork)
        renamingText = artwork.name
        renamingArtworkID = artwork.id
    }

    private func beginInlineRenameForSelection() {
        guard let artwork = viewModel.selectedArtwork else { return }
        beginInlineRename(for: artwork)
    }

    private func commitInlineRename() {
        guard renamingArtworkID != nil else { return }
        inspectorViewModel.editingTitle = renamingText
        inspectorViewModel.commitRename()
        renamingArtworkID = nil
        viewModel.loadArtworks()
        if let id = viewModel.selectedArtwork?.id {
            viewModel.selectedArtwork = viewModel.artworks.first { $0.id == id }
            inspectorViewModel.updateSelection(artworkID: id)
        }
    }

    private func cancelInlineRename() {
        renamingArtworkID = nil
        renamingText = viewModel.selectedArtwork?.name ?? ""
    }

    private var commandActions: StudioCommandActions {
        StudioCommandActions(
            canNewCollection: false,
            canImportImage: true,
            canGenerateArtwork: viewModel.canGenerateSelectedArtwork,
            canDeleteSelected: viewModel.selectedArtwork != nil,
            canRenameSelected: viewModel.selectedArtwork != nil && renamingArtworkID == nil,
            canFocusSearch: true,
            newCollection: {},
            importImage: { viewModel.beginImportImage() },
            generateArtwork: { viewModel.generateSelectedArtwork() },
            focusSearch: { isSearchFocused = true },
            deleteSelected: {
                guard viewModel.selectedArtwork != nil else { return }
                inspectorViewModel.requestDelete()
            },
            renameSelected: { beginInlineRenameForSelection() }
        )
    }

    private var actionErrorIsPresented: Binding<Bool> {
        Binding(
            get: {
                viewModel.actionErrorMessage != nil || inspectorViewModel.actionErrorMessage != nil
            },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissActionError()
                    inspectorViewModel.dismissActionError()
                }
            }
        )
    }

    private var successMessageIsPresented: Binding<Bool> {
        Binding(
            get: { viewModel.successMessage != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissSuccessMessage()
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
                    viewModel.selectedArtwork = nil
                    inspectorViewModel.updateSelection(artworkID: nil)
                }
            },
            onRequestGenerate: { artworkID in
                viewModel.openGenerator(for: artworkID)
            }
        )
    }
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

    func saveRuntimeAssets(_ assets: ArtworkRuntimeAssets, for id: UUID) throws {}

    func loadRuntimeAssets(for id: UUID) throws -> ArtworkRuntimeAssets? { nil }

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
