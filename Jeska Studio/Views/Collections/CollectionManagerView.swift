//
//  CollectionManagerView.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Primary workspace for assembling publishable Jeska collections.
struct CollectionManagerView: View {
    @Binding var destination: StudioDestination
    @State private var viewModel: CollectionManagerViewModel
    @FocusState private var isSearchFocused: Bool
    @FocusState private var isRenameFocused: Bool

    private let gridColumns = [
        GridItem(.flexible(), spacing: Theme.Spacing.md),
        GridItem(.flexible(), spacing: Theme.Spacing.md),
    ]

    init(
        destination: Binding<StudioDestination>,
        viewModel: CollectionManagerViewModel? = nil
    ) {
        _destination = destination
        _viewModel = State(initialValue: viewModel ?? CollectionManagerViewModel())
    }

    var body: some View {
        NavigationSplitView {
            sidebar
        } content: {
            mainContent
        } detail: {
            CollectionInspectorView(
                collection: viewModel.selectedCollection,
                coverArtwork: viewModel.coverArtwork,
                publishingStatus: viewModel.publishingStatusLabel,
                artworkCount: viewModel.selectedCollection?.artworkCount ?? 0
            )
            .navigationSplitViewColumnWidth(min: 260, ideal: Theme.Layout.inspectorWidth + 40, max: 360)
        }
        .navigationSplitViewStyle(.balanced)
        .background(Theme.Colors.workspaceBackground)
        .focusedValue(\.studioCommandActions, commandActions)
        .task {
            viewModel.loadCollections()
        }
        .sheet(isPresented: $viewModel.isShowingNewCollectionSheet) {
            titlePromptSheet(
                title: "New Collection",
                text: $viewModel.newCollectionTitle,
                confirmTitle: "Create",
                onConfirm: { viewModel.createCollection() },
                onCancel: { viewModel.isShowingNewCollectionSheet = false }
            )
            .onExitCommand {
                viewModel.isShowingNewCollectionSheet = false
            }
        }
        .sheet(isPresented: $viewModel.isShowingAddArtworkSheet) {
            AddArtworkPickerSheet(
                artworks: viewModel.eligibleArtworksForAdd,
                onSelect: { artwork in
                    viewModel.addArtwork(artwork)
                },
                onCancel: {
                    viewModel.isShowingAddArtworkSheet = false
                }
            )
            .onExitCommand {
                viewModel.isShowingAddArtworkSheet = false
            }
        }
        .sheet(isPresented: $viewModel.isShowingPublishSheet) {
            CollectionPublishSheet(
                collectionTitle: viewModel.selectedCollection?.title ?? "",
                artworkCount: viewModel.selectedCollection?.artworkCount ?? 0,
                coverArtworkID: viewModel.coverArtwork?.id,
                onConfirm: { viewModel.confirmPublish() },
                onCancel: { viewModel.isShowingPublishSheet = false }
            )
            .onExitCommand {
                viewModel.isShowingPublishSheet = false
            }
        }
        .sheet(item: $viewModel.generatorSession) { session in
            GeneratorWorkspace(
                session: session,
                onGenerationCompleted: { artwork in
                    viewModel.completeArtworkWorkspace(with: artwork)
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
        .confirmationDialog(
            "Delete Collection?",
            isPresented: $viewModel.isShowingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                viewModel.confirmDelete()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("“\(viewModel.selectedCollection?.title ?? "This collection")” will be permanently deleted. Artwork packages are not deleted.")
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
        .alert(
            "✓ Collection published successfully",
            isPresented: $viewModel.isShowingPublishSuccess
        ) {
            Button("Reveal in Finder") {
                viewModel.revealLastPublishedPackageInFinder()
                viewModel.dismissPublishSuccess()
            }
            Button("Done", role: .cancel) {
                viewModel.dismissPublishSuccess()
            }
        } message: {
            Text(publishSuccessMessage)
        }
        .onChange(of: viewModel.isRenamingInline) { _, isRenaming in
            if isRenaming {
                isRenameFocused = true
            }
        }
    }

    private var publishSuccessMessage: String {
        let location = viewModel.publishSuccessLocationLabel ?? "Unknown location"
        return "Location:\n\(location)"
    }

    // MARK: - Sidebar

    private var sidebar: some View {
        List(selection: sidebarSelection) {
            Section("Studio") {
                ForEach(StudioDestination.allCases) { item in
                    Label(item.title, systemImage: item.systemImage)
                        .tag(SidebarSelection.destination(item))
                }
            }

            Section("Collections") {
                ForEach(CollectionSidebarFilter.allCases) { filter in
                    Label(filter.title, systemImage: filter.systemImage)
                        .tag(SidebarSelection.filter(filter))
                }

                Label("Smart Collections", systemImage: "sparkles")
                    .foregroundStyle(Theme.Colors.subtleText)
                    .opacity(0.45)
                    .disabled(true)
                    // TODO: Smart Collections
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

    // MARK: - Main

    private var mainContent: some View {
        VStack(spacing: 0) {
            CollectionManagerToolbar(
                searchText: $viewModel.searchText,
                isSearchFocused: $isSearchFocused,
                hasSelection: viewModel.selectedCollection != nil,
                canChooseCover: !(viewModel.selectedCollection?.artworkReferences.isEmpty ?? true),
                canPublish: viewModel.canPublish,
                coverOptions: coverOptions,
                onNewCollection: { viewModel.beginNewCollection() },
                onRename: { viewModel.beginRename() },
                onChooseCover: { viewModel.setCover(artworkID: $0) },
                onPublish: { viewModel.beginPublish() }
            )

            Group {
                if viewModel.isLoading && viewModel.collections.isEmpty {
                    ProgressView("Loading collections…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let loadErrorMessage = viewModel.loadErrorMessage {
                    ContentUnavailableView(
                        "Unable to Load Collections",
                        systemImage: "exclamationmark.triangle",
                        description: Text(loadErrorMessage)
                    )
                } else if viewModel.selectedCollection == nil {
                    if viewModel.filteredCollections.isEmpty {
                        emptySelectionState
                    } else {
                        collectionPickerList
                    }
                } else {
                    collectionDetail
                        .transition(.opacity)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(Theme.Animation.content, value: viewModel.selectedCollection?.id)
        }
        .background(Theme.Colors.workspaceBackground)
        .navigationTitle(viewModel.selectedCollection?.title ?? "Collections")
        .navigationSplitViewColumnWidth(min: 480, ideal: 680)
    }

    private var emptySelectionState: some View {
        ContentUnavailableView {
            Label(
                viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? "No Collections"
                    : "No Results",
                systemImage: viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? "rectangle.stack"
                    : "magnifyingglass"
            )
        } description: {
            Text(
                viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? "Create a collection to assemble artwork for publishing."
                    : "Try a different search."
            )
        } actions: {
            if viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Button("New Collection") {
                    viewModel.beginNewCollection()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    private var collectionPickerList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Choose a collection")
                    .font(Typography.callout)
                    .foregroundStyle(Theme.Colors.subtleText)
                    .frame(maxWidth: .infinity, alignment: .leading)

                LazyVGrid(
                    columns: [
                        GridItem(.adaptive(minimum: 200, maximum: 280), spacing: Theme.Spacing.md)
                    ],
                    spacing: Theme.Spacing.md
                ) {
                    ForEach(viewModel.filteredCollections) { collection in
                        collectionBrowserCard(collection)
                            .onTapGesture(count: 2) {
                                withAnimation(Theme.Animation.content) {
                                    viewModel.selectCollection(collection)
                                }
                            }
                            .onTapGesture {
                                withAnimation(Theme.Animation.content) {
                                    viewModel.selectCollection(collection)
                                }
                            }
                            .contextMenu {
                                collectionContextMenu(for: collection)
                            }
                    }
                }
            }
            .padding(Theme.Spacing.lg)
        }
    }

    private func collectionBrowserCard(_ collection: Collection) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Group {
                if let artworkID = collection.coverArtworkID
                    ?? collection.artworkReferences.first?.artworkID
                {
                    ArtworkThumbnailView(artworkID: artworkID)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: Theme.CornerRadius.md)
                            .fill(Theme.Colors.placeholderFill)
                        Image(systemName: "rectangle.stack")
                            .font(.system(size: 24, weight: .light))
                            .foregroundStyle(Theme.Colors.subtleText)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
                }
            }
            .aspectRatio(4 / 3, contentMode: .fit)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(collection.title)
                    .font(Typography.sectionTitle)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text("\(collection.artworkCount) of \(Collection.completeArtworkCount)")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
            }
        }
        .studioCardChrome(isSelected: false)
        .accessibilityLabel("\(collection.title), \(collection.artworkCount) of \(Collection.completeArtworkCount) artworks")
        .accessibilityHint("Double-click to open")
    }

    @ViewBuilder
    private func collectionContextMenu(for collection: Collection) -> some View {
        Button("Rename") {
            viewModel.selectCollection(collection)
            viewModel.beginRename()
        }
        Menu("Choose Cover") {
            let options = collection.artworkReferences
            if options.isEmpty {
                Text("Add artwork first")
            } else {
                ForEach(options, id: \.artworkID) { reference in
                    Button(reference.displayName) {
                        viewModel.selectCollection(collection)
                        viewModel.setCover(artworkID: reference.artworkID)
                    }
                }
            }
        }
        .disabled(collection.artworkReferences.isEmpty)

        Button("Publish") {
            viewModel.selectCollection(collection)
            viewModel.beginPublish()
        }
        .disabled(!canPublish(collection))

        Divider()

        Button("Delete", role: .destructive) {
            viewModel.selectCollection(collection)
            viewModel.requestDelete()
        }
    }

    private var collectionDetail: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                overviewHeader
                    .contextMenu {
                        if let collection = viewModel.selectedCollection {
                            collectionContextMenu(for: collection)
                        }
                    }

                LazyVGrid(columns: gridColumns, spacing: Theme.Spacing.md) {
                    ForEach(viewModel.slots) { slot in
                        CollectionArtworkSlotView(
                            slot: slot,
                            isSelected: viewModel.selectedSlotPosition == slot.position,
                            isCover: slot.artworkID != nil
                                && slot.artworkID == viewModel.selectedCollection?.coverArtworkID,
                            onSelect: { viewModel.selectSlot(slot) },
                            onAdd: { viewModel.beginAddArtwork(at: slot.position) },
                            onOpen: {
                                guard let artworkID = slot.artworkID else { return }
                                viewModel.openArtworkWorkspace(for: artworkID)
                            },
                            onMakeCover: {
                                guard let artworkID = slot.artworkID else { return }
                                viewModel.setCover(artworkID: artworkID)
                            },
                            onRemove: {
                                guard let artworkID = slot.artworkID else { return }
                                withAnimation(Theme.Animation.content) {
                                    viewModel.removeArtwork(artworkID: artworkID)
                                }
                            },
                            onDropArtwork: { artworkID in
                                viewModel.reorderArtwork(
                                    draggingArtworkID: artworkID,
                                    ontoPosition: slot.position
                                )
                            }
                        )
                    }
                }
            }
            .padding(Theme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .animation(Theme.Animation.content, value: viewModel.slots.map(\.artworkID))
        }
    }

    private var overviewHeader: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            ArtworkThumbnailView(
                artworkID: viewModel.coverArtwork?.id,
                maxPixelSize: .compact,
                placeholderSymbolSize: 28
            )
            .frame(width: 120, height: 90)
            .shadow(
                color: .black.opacity(Theme.Elevation.cardShadowOpacity),
                radius: Theme.Elevation.cardShadowRadius,
                x: 0,
                y: Theme.Elevation.cardShadowY
            )

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                if viewModel.isRenamingInline {
                    TextField("Title", text: $viewModel.renameCollectionTitle)
                        .textFieldStyle(.roundedBorder)
                        .font(Typography.heroTitle)
                        .focused($isRenameFocused)
                        .onSubmit { viewModel.commitRename() }
                        .onExitCommand { viewModel.cancelRename() }
                } else {
                    Text(viewModel.selectedCollection?.title ?? "")
                        .font(Typography.heroTitle)
                }

                Text(viewModel.progressLabel)
                    .font(Typography.body)
                    .foregroundStyle(Theme.Colors.subtleText)

                ProgressView(
                    value: Double(viewModel.selectedCollection?.artworkCount ?? 0),
                    total: Double(Collection.completeArtworkCount)
                )
                .progressViewStyle(.linear)
                .frame(maxWidth: 240)

                if let modified = viewModel.selectedCollection?.modifiedDate {
                    Text("Modified \(Self.dateFormatter.string(from: modified))")
                        .font(Typography.caption)
                        .foregroundStyle(Theme.Colors.subtleText)
                }

                Text(viewModel.publishingStatusLabel)
                    .font(Typography.captionMedium)
                    .foregroundStyle(Theme.Colors.subtleText)
            }

            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.Colors.panelBackground)
        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.CornerRadius.panel)
                .strokeBorder(Theme.Colors.panelBorder, lineWidth: Theme.Layout.panelBorderWidth)
        }
        .shadow(
            color: .black.opacity(Theme.Elevation.cardShadowOpacity),
            radius: Theme.Elevation.cardShadowRadius,
            x: 0,
            y: Theme.Elevation.cardShadowY
        )
    }

    private var coverOptions: [(id: UUID, title: String)] {
        viewModel.slots.compactMap { slot in
            guard let id = slot.artworkID else { return nil }
            let title = slot.artwork?.name ?? slot.reference?.displayName ?? "Artwork"
            return (id, title)
        }
    }

    private var commandActions: StudioCommandActions {
        StudioCommandActions(
            canNewCollection: true,
            canImportImage: false,
            canGenerateArtwork: false,
            canDeleteSelected: viewModel.selectedCollection != nil,
            canRenameSelected: viewModel.selectedCollection != nil && !viewModel.isRenamingInline,
            canFocusSearch: true,
            newCollection: { viewModel.beginNewCollection() },
            importImage: {},
            generateArtwork: {},
            focusSearch: { isSearchFocused = true },
            deleteSelected: { viewModel.requestDelete() },
            renameSelected: { viewModel.beginRename() }
        )
    }

    private func canPublish(_ collection: Collection) -> Bool {
        guard collection.artworkCount == Collection.completeArtworkCount else { return false }
        // Use live selection check when this is the selected collection.
        if collection.id == viewModel.selectedCollectionID {
            return viewModel.canPublish
        }
        return collection.isComplete
    }

    // MARK: - Sheets

    private func titlePromptSheet(
        title: String,
        text: Binding<String>,
        confirmTitle: String,
        onConfirm: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) -> some View {
        NavigationStack {
            Form {
                TextField("Title", text: text)
            }
            .padding(Theme.Spacing.md)
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(confirmTitle, action: onConfirm)
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
        .frame(minWidth: 360, minHeight: 160)
    }

    // MARK: - Selection bridging

    private enum SidebarSelection: Hashable {
        case destination(StudioDestination)
        case filter(CollectionSidebarFilter)
    }

    private var sidebarSelection: Binding<SidebarSelection?> {
        Binding(
            get: {
                if destination != .collections {
                    return .destination(destination)
                }
                return .filter(viewModel.sidebarFilter)
            },
            set: { newValue in
                guard let newValue else { return }
                switch newValue {
                case .destination(let value):
                    destination = value
                case .filter(let filter):
                    destination = .collections
                    viewModel.sidebarFilter = filter
                    if let selected = viewModel.selectedCollection,
                       !viewModel.filteredCollections.contains(where: { $0.id == selected.id }) {
                        viewModel.selectCollection(nil)
                    }
                }
            }
        )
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

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
}

#Preview {
    CollectionManagerView(destination: .constant(.collections))
        .frame(width: Theme.Window.defaultWidth, height: Theme.Window.defaultHeight)
}
