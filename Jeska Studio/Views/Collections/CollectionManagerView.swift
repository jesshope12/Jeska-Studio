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
        }
        .sheet(isPresented: $viewModel.isShowingRenameSheet) {
            titlePromptSheet(
                title: "Rename Collection",
                text: $viewModel.renameCollectionTitle,
                confirmTitle: "Rename",
                onConfirm: { viewModel.commitRename() },
                onCancel: { viewModel.isShowingRenameSheet = false }
            )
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
        }
        .sheet(isPresented: $viewModel.isShowingPublishSheet) {
            CollectionPublishSheet(
                collectionTitle: viewModel.selectedCollection?.title ?? "",
                artworkCount: viewModel.selectedCollection?.artworkCount ?? 0,
                onConfirm: { viewModel.confirmPublish() },
                onCancel: { viewModel.isShowingPublishSheet = false }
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
        List(selection: sidebarSelection) {
            Section("Studio") {
                ForEach(StudioDestination.allCases) { item in
                    Label(item.title, systemImage: item.systemImage)
                        .tag(SidebarSelection.destination(item))
                }
            }

            Section("Collections") {
                ForEach(CollectionSidebarFilter.allCases) { filter in
                    Text(filter.title)
                        .tag(SidebarSelection.filter(filter))
                }

                Label("Smart Collections", systemImage: "sparkles")
                    .foregroundStyle(Theme.Colors.subtleText)
                    .opacity(0.6)
                    // TODO: Smart Collections
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("Jeska Studio")
        .navigationSplitViewColumnWidth(min: 180, ideal: 220, max: 280)
    }

    // MARK: - Main

    private var mainContent: some View {
        VStack(spacing: 0) {
            CollectionManagerToolbar(
                searchText: $viewModel.searchText,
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
                        VStack(spacing: Theme.Spacing.md) {
                            Text("Select a collection or create a new one.")
                                .font(Typography.body)
                                .foregroundStyle(Theme.Colors.subtleText)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, Theme.Spacing.lg)
                                .padding(.top, Theme.Spacing.lg)

                            collectionPickerList
                        }
                    }
                } else {
                    collectionDetail
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Theme.Colors.workspaceBackground)
        .navigationTitle(viewModel.selectedCollection?.title ?? "Collections")
        .navigationSplitViewColumnWidth(min: 480, ideal: 680)
    }

    private var emptySelectionState: some View {
        ContentUnavailableView {
            Label("No Collections", systemImage: "rectangle.stack")
        } description: {
            Text("Select a collection or create a new one.")
        } actions: {
            Button("New Collection") {
                viewModel.beginNewCollection()
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var collectionPickerList: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.adaptive(minimum: 200, maximum: 280), spacing: Theme.Spacing.md)
                ],
                spacing: Theme.Spacing.md
            ) {
                ForEach(viewModel.filteredCollections) { collection in
                    Button {
                        viewModel.selectCollection(collection)
                    } label: {
                        collectionBrowserCard(collection)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(Theme.Spacing.lg)
        }
    }

    private func collectionBrowserCard(_ collection: Collection) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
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
                            .font(.system(size: 28, weight: .light))
                            .foregroundStyle(Theme.Colors.subtleText)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
                }
            }
            .aspectRatio(4 / 3, contentMode: .fit)

            Text(collection.title)
                .font(Typography.sectionTitle)
                .lineLimit(1)

            Text("\(collection.artworkCount) of \(Collection.completeArtworkCount)")
                .font(Typography.caption)
                .foregroundStyle(Theme.Colors.subtleText)
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.Colors.panelBackground)
        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.CornerRadius.panel)
                .strokeBorder(Theme.Colors.panelBorder, lineWidth: Theme.Layout.panelBorderWidth)
        }
    }

    private var collectionDetail: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                overviewHeader

                LazyVGrid(columns: gridColumns, spacing: Theme.Spacing.md) {
                    ForEach(viewModel.slots) { slot in
                        CollectionArtworkSlotView(
                            slot: slot,
                            isSelected: viewModel.selectedSlotPosition == slot.position,
                            isCover: slot.artworkID != nil
                                && slot.artworkID == viewModel.selectedCollection?.coverArtworkID,
                            onSelect: { viewModel.selectSlot(slot) },
                            onAdd: { viewModel.beginAddArtwork(at: slot.position) },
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

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(viewModel.selectedCollection?.title ?? "")
                    .font(Typography.heroTitle)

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
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.panelBackground)
        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.CornerRadius.panel)
                .strokeBorder(Theme.Colors.panelBorder, lineWidth: Theme.Layout.panelBorderWidth)
        }
    }

    private var coverOptions: [(id: UUID, title: String)] {
        viewModel.slots.compactMap { slot in
            guard let id = slot.artworkID else { return nil }
            let title = slot.artwork?.name ?? slot.reference?.displayName ?? "Artwork"
            return (id, title)
        }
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
