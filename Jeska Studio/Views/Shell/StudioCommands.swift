//
//  StudioCommandActions.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Actions published by the active Studio workspace for menu commands and shortcuts.
struct StudioCommandActions {
    var canNewCollection = false
    var canImportImage = false
    var canGenerateArtwork = false
    var canDeleteSelected = false
    var canRenameSelected = false
    var canFocusSearch = true

    var newCollection: () -> Void = {}
    var importImage: () -> Void = {}
    var generateArtwork: () -> Void = {}
    var focusSearch: () -> Void = {}
    var deleteSelected: () -> Void = {}
    var renameSelected: () -> Void = {}
}

private struct StudioCommandActionsKey: FocusedValueKey {
    typealias Value = StudioCommandActions
}

extension FocusedValues {
    var studioCommandActions: StudioCommandActions? {
        get { self[StudioCommandActionsKey.self] }
        set { self[StudioCommandActionsKey.self] = newValue }
    }
}

/// Standard macOS menu commands for Studio productivity shortcuts.
struct StudioCommands: Commands {
    @FocusedValue(\.studioCommandActions) private var actions

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Collection") {
                actions?.newCollection()
            }
            .keyboardShortcut("n")
            .disabled(!(actions?.canNewCollection ?? false))
        }

        CommandGroup(after: .newItem) {
            Button("Import Image") {
                actions?.importImage()
            }
            .keyboardShortcut("i")
            .disabled(!(actions?.canImportImage ?? false))

            Button("Generate Artwork") {
                actions?.generateArtwork()
            }
            .keyboardShortcut("g")
            .disabled(!(actions?.canGenerateArtwork ?? false))
        }

        CommandGroup(after: .textEditing) {
            Button("Find…") {
                actions?.focusSearch()
            }
            .keyboardShortcut("f")
            .disabled(!(actions?.canFocusSearch ?? false))

            Button("Rename") {
                actions?.renameSelected()
            }
            .keyboardShortcut(.return, modifiers: [])
            .disabled(!(actions?.canRenameSelected ?? false))

            Button("Delete") {
                actions?.deleteSelected()
            }
            .keyboardShortcut(.delete)
            .disabled(!(actions?.canDeleteSelected ?? false))
        }
    }
}
