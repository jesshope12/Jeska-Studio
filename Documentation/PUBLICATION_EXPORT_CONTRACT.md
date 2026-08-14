# Publication → Export Contract

**Status:** E3.59 R4  
**Scope:** Boundary contract only — not Export implementation

---

## Relationship

```text
planningReady
    → Publication Assembly
    → publicationReady
    → Publication → Export contract (this document)
        optionally + physical payload (E3.70)
    → Export projection (later)
    → .jeska package
```

Publication remains authoritative. Export is a downstream projection. The `.jeska` package is never a second source of truth.

## Admission

Export eligibility requires:

`GenerationEngine3PublicationState.publicationReady`

Rejected: `incomplete`, `coherent`, `invalidated`, empty Publication representation (by default), identity/lineage mismatches.

Physical Export eligibility, when a physical artwork is being published, additionally requires a complete physical payload whose E3.69 result is `valid` and bound to those exact authorities (`Documentation/ENGINE3_PHYSICAL_PUBLICATION.md`). Semantic `publicationReady` is not a substitute for physical validation. Existing semantic-only admission remains available and does not invent physical data.

## Types

| Type | Role |
|------|------|
| `GenerationEngine3PublicationExportSource` | Immutable Publication reference surface |
| `GenerationEngine3PublicationExportAdmissionPolicy` | Fail-closed admission |
| `GenerationEngine3PublicationExportContract` | Admitted Export-eligible contract |
| `GenerationEngine3PhysicalPublicationRequest` | Optional complete physical artwork offered for admission |
| `GenerationEngine3PhysicalPublicationPayload` | Immutable binding of admitted physical authorities |
| `GenerationEngine3PublicationExportProjectionSource` | Read-only projection boundary protocol |
| `GenerationEngine3PublicationExportProjectionComponent` | Declared `.jeska` component catalogue |

## Non-goals

These types must not:

- execute `ExportEngine`
- write package files / `.jeska`
- generate preview or lineart
- mutate Publication, CAM, or lifecycle
- mark lifecycle `.published`
- treat package bytes as authorship truth
- generate physical raster, palette, regions, geometry, or annotations
- repair invalid physical quality results
- fill missing physical layers from legacy Export, preview, or lineart

Lifecycle `.published` remains the Export-projection completion marker (E3.59 R3), distinct from domain `publicationReady`.

Physical publication admission is documented in `Documentation/ENGINE3_PHYSICAL_PUBLICATION.md`. Physical correctness remains owned by `Documentation/ENGINE3_PHYSICAL_QUALITY.md`. Export Integration remains a later milestone.

## Legacy Export

Existing `ExportInput` / `PaletteAssignmentResult` remain outside this contract until a later Export implementation milestone bridges or replaces them. See the E3.59 R4 report for classification.
