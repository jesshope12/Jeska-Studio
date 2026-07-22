//
//  StudioShellView.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Top-level Studio shell that switches between Artwork Library and Collections.
struct StudioShellView: View {
    @State private var destination: StudioDestination = .artworkLibrary

    var body: some View {
        Group {
            switch destination {
            case .artworkLibrary:
                ArtworkLibraryView(destination: $destination)
            case .collections:
                CollectionManagerView(destination: $destination)
            }
        }
    }
}

#Preview {
    StudioShellView()
        .frame(width: Theme.Window.defaultWidth, height: Theme.Window.defaultHeight)
}
