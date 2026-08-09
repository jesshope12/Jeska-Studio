//
//  GenerationEngine3AnnotationAndLabelPlanningLabelAssociation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Representation Framework
//  planned label association record.
//
//  Passive result representation for a planned Region → Label association.
//  Does not invent associations, resolve numbering, or mutate upstream identities.
//

import Foundation

/// Passive planned label association result.
///
/// Stores authoritative association material produced later by planning subsystems.
/// Callers supply opaque identity descriptors; this type does not resolve regions,
/// palette identities, or numbers.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningLabelAssociation: Sendable, Hashable, Codable {
    /// Domain that owns Annotation & Label Planning association records.
    static let owningDomain: GenerationEngine3Domain = .labelPlanning

    /// Opaque region identity descriptor this association binds to.
    let regionIdentityDescriptor: String

    /// Opaque planned label / number identity descriptor.
    let labelIdentityDescriptor: String

    /// Optional opaque colour / palette identity descriptor when association retains it.
    let colourIdentityDescriptor: String?

    /// Creates a passive planned label association record.
    init(
        regionIdentityDescriptor: String,
        labelIdentityDescriptor: String,
        colourIdentityDescriptor: String? = nil
    ) {
        self.regionIdentityDescriptor = regionIdentityDescriptor
        self.labelIdentityDescriptor = labelIdentityDescriptor
        self.colourIdentityDescriptor = colourIdentityDescriptor
    }
}
