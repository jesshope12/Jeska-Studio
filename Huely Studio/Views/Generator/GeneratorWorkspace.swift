//
//  GeneratorWorkspace.swift
//  Huely Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import SwiftUI
import UniformTypeIdentifiers

/// The primary generator workspace for Huely Studio.
struct GeneratorWorkspace: View {
    @State private var viewModel = GeneratorViewModel()
    @State private var isShowingImporter = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            header

            HStack(spacing: Theme.Spacing.md) {
                Button("Import Artwork") {
                    isShowingImporter = true
                }

                if viewModel.isQuantising || viewModel.isSegmenting {
                    ProgressView()
                        .controlSize(.small)
                }
            }

            colourCountControls

            ArtworkPreviewPair(
                original: viewModel.artwork?.cgImage,
                quantised: viewModel.quantisationResult?.quantisedImage,
                segmented: viewModel.regionPreviewImage,
                isQuantising: viewModel.isQuantising,
                isSegmenting: viewModel.isSegmenting,
                regionCount: viewModel.segmentationResult?.regionCount
            )
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.Colors.workspaceBackground)
        .fileImporter(
            isPresented: $isShowingImporter,
            allowedContentTypes: ImageImportService.supportedContentTypes,
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                viewModel.importArtwork(from: url)
            }
        }
        .alert(
            "Unable to Import Image",
            isPresented: importErrorIsPresented
        ) {
            Button("OK", role: .cancel) {
                viewModel.dismissImportError()
            }
        } message: {
            Text(viewModel.importErrorMessage ?? "")
        }
        .alert(
            "Quantisation Failed",
            isPresented: quantisationErrorIsPresented
        ) {
            Button("OK", role: .cancel) {
                viewModel.dismissQuantisationError()
            }
        } message: {
            Text(viewModel.quantisationErrorMessage ?? "")
        }
        .alert(
            "Segmentation Failed",
            isPresented: segmentationErrorIsPresented
        ) {
            Button("OK", role: .cancel) {
                viewModel.dismissSegmentationError()
            }
        } message: {
            Text(viewModel.segmentationErrorMessage ?? "")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Huely Studio")
                .font(Typography.heroTitle)

            Text("Engines 1–2 — Colour Quantisation & Smart Segmentation")
                .font(Typography.heroSubtitle)
                .foregroundStyle(Theme.Colors.subtleText)
        }
    }

    private var colourCountControls: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Colours: \(viewModel.colourCount)")
                .font(Typography.body)

            Slider(
                value: Binding(
                    get: {
                        Double(viewModel.colourCount)
                    },
                    set: { newValue in
                        viewModel.colourCount = Int(newValue.rounded())
                    }
                ),
                in: Double(ColourQuantisationInput.minimumColourCount)...Double(ColourQuantisationInput.maximumColourCount),
                step: 1
            )
            .disabled(viewModel.artwork == nil)
        }
        .frame(maxWidth: 360, alignment: .leading)
    }

    private var importErrorIsPresented: Binding<Bool> {
        Binding(
            get: { viewModel.importErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissImportError()
                }
            }
        )
    }

    private var quantisationErrorIsPresented: Binding<Bool> {
        Binding(
            get: { viewModel.quantisationErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissQuantisationError()
                }
            }
        )
    }

    private var segmentationErrorIsPresented: Binding<Bool> {
        Binding(
            get: { viewModel.segmentationErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissSegmentationError()
                }
            }
        )
    }
}

#Preview {
    GeneratorWorkspace()
        .frame(
            width: Theme.Window.defaultWidth,
            height: Theme.Window.defaultHeight
        )
}
