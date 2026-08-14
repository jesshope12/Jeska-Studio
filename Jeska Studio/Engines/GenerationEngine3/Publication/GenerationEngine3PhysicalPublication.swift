//
//  GenerationEngine3PhysicalPublication.swift
//  Jeska Studio
//
//  Generation Engine 3 — physical publication payload and request (E3.70).
//
//  Publication assembles and admits already-authoritative physical layers.
//  It does not generate, repair, reinterpret, or own raster, palette, regions,
//  geometry, annotations, or physical quality. Export is not performed here.
//

import Foundation

/// Fail-closed request to admit a complete physical artwork into Publication.
///
/// Absent fields are missing authority. Publication does not fill them from
/// legacy palette, PaintableRegion, RegionLabelMap, preview, lineart, or Export
/// artefacts.
nonisolated struct GenerationEngine3PhysicalPublicationRequest: Sendable {
    let decodedSource: GenerationEngine3DecodedSourceAuthority?
    let physicalPalette: GenerationEngine3PhysicalPalette?
    let physicalRegions: GenerationEngine3PhysicalRegions?
    let physicalGeometries: GenerationEngine3PhysicalGeometries?
    let physicalAnnotations: GenerationEngine3PhysicalAnnotations?
    let physicalQuality: GenerationEngine3PhysicalQualityValidationResult?
    let publicationPassIdentity: GenerationEngine3PublicationPassIdentity?

    init(
        decodedSource: GenerationEngine3DecodedSourceAuthority?,
        physicalPalette: GenerationEngine3PhysicalPalette?,
        physicalRegions: GenerationEngine3PhysicalRegions?,
        physicalGeometries: GenerationEngine3PhysicalGeometries?,
        physicalAnnotations: GenerationEngine3PhysicalAnnotations?,
        physicalQuality: GenerationEngine3PhysicalQualityValidationResult?,
        publicationPassIdentity: GenerationEngine3PublicationPassIdentity?
    ) {
        self.decodedSource = decodedSource
        self.physicalPalette = physicalPalette
        self.physicalRegions = physicalRegions
        self.physicalGeometries = physicalGeometries
        self.physicalAnnotations = physicalAnnotations
        self.physicalQuality = physicalQuality
        self.publicationPassIdentity = publicationPassIdentity
    }
}

/// Immutable Publication binding of already-authoritative physical layers.
///
/// Publication owns only this assembled admission record. Each bound value
/// remains owned by its physical layer. The payload does not copy raster
/// storage into a second raster authority and does not mutate inputs.
nonisolated struct GenerationEngine3PhysicalPublicationPayload: Sendable, Hashable {
    let decodedSource: GenerationEngine3DecodedSourceAuthority
    let physicalPalette: GenerationEngine3PhysicalPalette
    let physicalRegions: GenerationEngine3PhysicalRegions
    let physicalGeometries: GenerationEngine3PhysicalGeometries
    let physicalAnnotations: GenerationEngine3PhysicalAnnotations
    let physicalQuality: GenerationEngine3PhysicalQualityValidationResult
    let publicationPassIdentity: GenerationEngine3PublicationPassIdentity

    var sourceIdentity: GenerationEngine3SourceIdentity {
        decodedSource.sourceIdentity
    }

    var runIdentity: GenerationEngine3RunIdentity {
        physicalRegions.runIdentity
    }

    var configurationIdentity: GenerationEngine3ConfigurationIdentity {
        physicalRegions.configurationIdentity
    }

    var rasterPolicy: GenerationEngine3RasterInterpretationPolicy {
        decodedSource.interpretationPolicy
    }

    var palettePolicy: GenerationEngine3PhysicalPalettePolicy {
        physicalPalette.policy
    }

    var regionPolicy: GenerationEngine3PhysicalRegionPolicy {
        physicalRegions.policy
    }

    var geometryPolicy: GenerationEngine3PhysicalGeometryPolicy {
        physicalGeometries.policy
    }

    var annotationPolicy: GenerationEngine3PhysicalAnnotationPolicy {
        physicalAnnotations.policy
    }

    var qualityPolicy: GenerationEngine3PhysicalQualityPolicy {
        physicalQuality.policy
    }
}
