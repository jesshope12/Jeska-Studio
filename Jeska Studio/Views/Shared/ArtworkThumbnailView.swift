//
//  ArtworkThumbnailView.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import SwiftUI

/// Async artwork thumbnail with placeholder fallback.
///
/// Loads via `ThumbnailProvider` (cached, downsampled). While loading or when
/// no image exists, shows the Studio placeholder treatment.
struct ArtworkThumbnailView: View {
    let artworkID: UUID?
    var maxPixelSize: ThumbnailPixelSize = .compact
    var cornerRadius: CGFloat = Theme.CornerRadius.md
    var contentMode: ContentMode = .fill
    var placeholderSymbolSize: CGFloat = 28

    @State private var image: NSImage?
    @State private var didFinishLoading = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Theme.Colors.placeholderFill)

            if let image {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                    .clipped()
                    .transition(.opacity)
            } else {
                Image(systemName: "photo")
                    .font(.system(size: placeholderSymbolSize, weight: .light))
                    .foregroundStyle(Theme.Colors.subtleText)
                    .opacity(didFinishLoading ? 1 : 0.55)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .animation(Theme.Animation.content, value: image != nil)
        .task(id: taskIdentity) {
            await loadThumbnail()
        }
    }

    private var taskIdentity: String {
        "\(artworkID?.uuidString ?? "nil")-\(maxPixelSize.rawValue)"
    }

    @MainActor
    private func loadThumbnail() async {
        image = nil
        didFinishLoading = false

        guard let artworkID else {
            didFinishLoading = true
            return
        }

        let loaded = await ThumbnailProvider.shared.thumbnail(
            for: artworkID,
            maxPixelSize: maxPixelSize
        )

        guard !Task.isCancelled else { return }
        withAnimation(Theme.Animation.content) {
            image = loaded
            didFinishLoading = true
        }
    }
}

#Preview {
    ArtworkThumbnailView(artworkID: nil)
        .aspectRatio(4 / 3, contentMode: .fit)
        .frame(width: 220)
        .padding()
}
