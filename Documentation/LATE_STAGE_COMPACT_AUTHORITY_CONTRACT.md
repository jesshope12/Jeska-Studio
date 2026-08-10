# Late-Stage Compact Authority Contract

**Status:** E3.59 R5-Q — DESIGN / SPECIFICATION ONLY  
**Date:** 2026-08-10  

**Non-goals for this milestone:** no Swift types, no production code changes, no domain redesign, no R5 Runtime Composition, no Export implementation, no R6, no collection-performance work.

Upstream full Assembly products remain the authoritative records. This document specifies the **downstream consumption surface** each late-stage domain is allowed and required to consume.

---

## 1. Executive summary

R5-P proved late-stage Assembly growth of approximately **9× per domain**, caused by downstream Strategy iterating the full upstream `orderedDecisions` when the upstream product is flat (`groups = 0`):

```text
Strategy = 3N + 2   (sequencing + priority + order + readiness + confidence)
Assembly ≈ 9N + C   (Strategy + Primary/Secondary orchestration mirrors)
```

Code inspection across PE → QV → Annotation → Publication → Export shows:

1. **Substantive dimension / relationship evaluation almost never re-interprets upstream decision bodies.** Downstream policies gate on aggregate state/confidence, identity/lineage, emptiness, and category/presence evidence — not on replaying upstream sequencing/priority/order markers as semantic evidence.
2. **The 3N fan-out is orchestration over-consumption**, not required semantic authority.
3. **A Compact Late-Stage Authority Contract is therefore legitimate**: a deterministic, immutable projection of upstream authority that carries identity, pass, provenance, lineage, aggregate state/confidence, anchors, and resolvable source decision references — **without** shipping full upstream orchestration marker sets.
4. **Publication → Export (R4)** already behaves as a compact admission surface (`publicationReady` + non-empty + context identities). R4 is unchanged.

The compact contract **must not** become a competing authority. Every source identifier remains resolvable to the retained upstream product.

---

## 2. Current late-stage architecture

```text
Geometry Refinement
  → Paintability Evaluation   (Assembly.evaluation)
  → Quality Validation        (Assembly.validation)
  → Annotation & Label Planning (Assembly.planning)
  → Publication               (Assembly.publication)
  → PublicationExportContract (R4)
  → later Export projection
```

Each domain: Strategy → Primary → Secondary → Assembly.  
Assembly consolidates decisions into a domain product; readiness is Assembly-owned.

**R5-P measured fixture (PE-domain geometry N=5):**

| Stage | Strategy | Primary | Secondary | Assembly |
|-------|----------|---------|-----------|----------|
| PE | 17 | 59 | 29 | 105 |
| QV | 317 | 326 | 326 | 969 |
| Annotation | 2909 | 2919 | 2919 | 8747 |
| Publication | 26243 | ~26249* | ~26254* | ~78746* |

\*Publication Primary/Secondary/Assembly projected; Strategy measured.

Late-stage products are typically **flat** because Strategy/orchestration decisions use categories that do not classify into domain groups; Assembly therefore stores `groups = []`, and the next Strategy falls back to one sequencing/order unit per decision.

---

## 3. PE → QV boundary analysis

**Sources inspected:**  
`GenerationEngine3QualityValidationStrategyPolicy`, `PrimaryQualityValidationPolicy`, `SecondaryQualityValidationPolicy`, `QualityValidationAssemblyPolicy`, and corresponding subsystem entry points.

### What QV actually consumes from PE

| Consumption | Pattern |
|-------------|---------|
| `evaluationConfidence`, `evaluationState` | Aggregate gates + readiness/confidence tokens + dimension grounding |
| `context` identities + pass lineage helpers | Identity / lineage reconciliation |
| `isEmpty` | Non-empty gate |
| `orderedDecisions` full scan | Strategy `validationPriority`; Primary paintability-result integrity (classifiability); Secondary ID-set integrity |
| `orderedDecisions.first` | Lineage anchor for readiness/confidence proposals |
| `groups` | Strategy sequencing/order units only (when non-empty) |
| Per-decision `identifier`, `category`, `confidence`, `descriptor`, `ordinal`, optional RG source ID | Lineage stamping, tokens, integrity — **not** paintability outcome reinterpretation |

### Semantic finding

QV **does not re-evaluate PE paintability judgements** (usability/accessibility/etc.). Primary dimensions use PE emptiness, state, lineage preservation, and classifiability-as-integrity. Secondary relationships check ID-set lineage against PE/geometry.

### Hypothesis vs code

A compact PE→QV surface of aggregates + identity + anchors + resolvable PE decision references is **sufficient for QV semantic authority**.  
Current Strategy still **over-consumes** full PE `orderedDecisions` for sequencing/priority/order (`3N+2` when flat). That fan-out is **E (orchestration)**, not required PE semantic authority.

---

## 4. QV → Annotation boundary analysis

**Sources inspected:**  
`AnnotationAndLabelPlanningStrategyPolicy`, `PrimaryAnnotationAndLabelPlanningPolicy`, `SecondaryAnnotationAndLabelPlanningPolicy`, `AnnotationAndLabelPlanningAssemblyPolicy`.

### R5-P claim verification

**CONFIRMED** for required semantic / eligibility / assembly needs.

| R5-P claim | Result |
|------------|--------|
| Requires identity, pass, provenance, lineage | **Confirm** |
| Requires `validationConfidence`, `validationState` | **Confirm** (gates + dimension grounding) |
| Requires lineage anchor(s) | **Confirm** (`orderedDecisions.first` / resolved source IDs) |
| Requires resolvable source QV decision IDs | **Confirm** (Assembly `validationIDs`) |
| Requires assembly integrity | **Confirm** |
| Does **not** need full QV sequencing/priority/order sets | **Confirm as necessity** |

**Caveat:** Strategy `proposals(from:)` still fans out over every QV decision for `planningSequencing` / `planningPriority` / `planningOrder`. That is current over-consumption, not a semantic requirement.

### Dimension / relationship evaluation

`evaluateAnnotationDimension`, `evaluateLabelDimension`, and `evaluateRelationship` read QV **emptiness, aggregate confidence/state, and lineage helpers only**. They do **not** read QV decision categories/descriptors as annotation authority. Label evidence comes from Region Model (and related admitted authorities), not from replaying QV bodies.

### Conceptual compact QV → Annotation surface (confirmed)

```text
QV authoritative product (retained)
        │
        ▼
Compact QV Authority
        ├── validation state
        ├── validation confidence
        ├── identity / pass / provenance / lineage
        ├── authoritative anchors (explicit)
        └── resolvable source QV decision IDs (+ integrity set)
        │
        ▼
Annotation Strategy (future consumer of compact surface)
```

Hypothesis from the milestone brief: **accepted**.

---

## 5. Annotation → Publication boundary analysis

**Sources inspected:**  
`PublicationStrategyPolicy`, `PrimaryPublicationPolicy`, `SecondaryPublicationPolicy`, `PublicationAssemblyPolicy`.

### What Publication consumes from Annotation

| Consumption | Pattern |
|-------------|---------|
| `planningState`, `planningConfidence`, `isEmpty` | Aggregate gates |
| `context` identities + full pass chain | Identity / lineage |
| Full `orderedDecisions` | Strategy `publicationPriority`; flat sequencing/order; Primary category/presence scans |
| `orderedDecisions.first` | Aggregate lineage anchor |
| `groups` | Sequencing/order when non-empty |
| Per-decision `identifier`, `category`, `confidence`, `descriptor`, `ordinal`, QV source ID | Lineage, tokens, integrity |
| `labelAssociation` / `labelPlacement` | **Presence only** (`!= nil`) — bodies never read |

### Semantic finding

Primary completeness / projection readiness require **category/presence evidence** of annotation and label planning content (eligibility/association/placement categories or non-nil association/placement flags). That is **presence authority**, not orchestration markers and not association/placement payload bodies.

Publication therefore needs a slightly richer compact surface than Annotation needs from QV: **finding-presence evidence** (category flags / presence booleans), not full planning orchestration sets.

### Does Publication require the entire Annotation Assembly `orderedDecisions`?

**As current Strategy is written: yes (for 3N).**  
**As semantic necessity: no.** Required are aggregates, identity/lineage, resolvable planning IDs, and compact finding-presence evidence.

---

## 6. Publication → Export boundary analysis

**Sources inspected:**  
`GenerationEngine3PublicationExportContract`, `PublicationExportSource`, `PublicationExportAdmissionPolicy`, R4 doc `PUBLICATION_EXPORT_CONTRACT.md`.

### R4 admission (unchanged)

| Check | Class |
|-------|-------|
| `publicationState == .publicationReady` | Aggregate state (hard gate) |
| `!publication.isEmpty` | Aggregate non-empty |
| Optional context / assembly identity expectations | Identity / lineage |

**Not admission gates:** full decision collection iteration, `publicationConfidence`, groups, decision bodies.

Full Publication remains the authoritative carrier inside `PublicationExportSource`. R4 does not walk decisions. Future Export *projection* may need structured component references; that is outside R4 admission and outside R5-Q implementation.

**R4 remains the Publication → Export contract. R5-Q does not modify it.**

---

## 7. Full authority classification matrix

Legend: **A** semantic · **B** identity/lineage · **C** integrity · **D** aggregate · **E** orchestration · **F** not required

| Upstream input | PE→QV | QV→Ann | Ann→Pub | Pub→Export |
|----------------|-------|--------|---------|------------|
| Run / artwork / source / config identity | B | B | B | B |
| Pass identities + preserves\*Lineage | B | B | B | B |
| Aggregate confidence | D/A† | A | A | F (admission) |
| Aggregate state / readiness | D/A† | A | A | D |
| Product non-empty | D | D | D | D |
| `orderedDecisions.first` anchor | B | B | B | F |
| Full `orderedDecisions` enumeration | E (+C subsets) | E | E (+A presence) | F |
| Groups | E | E | E | F |
| Per-decision identifier | B/C | C | B/C | F |
| Per-decision category | E / C | E | A (presence) / E | F |
| Per-decision confidence | D | B/C | A (map) | F |
| Descriptor / ordinal | E/B | E | E | F |
| Label association/placement **bodies** | — | — | F | — |
| Label association/placement **presence** | — | — | A | — |
| Upstream orchestration markers as evidence | E | E | E | F |
| Upstream decision semantic reinterpretation | F | F | F | F |

† QV maps PE confidence/state into QV gates and dimension grounding; treated as aggregate authority inputs, not PE orchestration.

---

## 8. Required semantic authority

Across late-stage boundaries, genuine semantic inputs are:

1. **Aggregate readiness / confidence** of the upstream product (gates and mapped grounding).
2. **Presence / classifiability evidence** that required finding families exist (e.g. classifiable PE content for QV integrity; annotation/label category or presence evidence for Publication completeness).
3. **Cross-authority lineage consistency** with Region / Geometry / PE / QV / Planning as already admitted parallel inputs (not replay of upstream Strategy markers).
4. **For Annotation labels:** Region Model identity/palette evidence (and related PE readability support) — **not** QV decision bodies.

Upstream sequencing / priority / order markers are **not** semantic authority for the next domain.

---

## 9. Identity / lineage references

Every compact hand-off must carry:

- `artworkIdentity`
- `runIdentity`
- `sourceIdentity`
- `configurationIdentity`
- upstream domain pass identity
- preserved upstream pass chain (construction → refinement → evaluation → validation → planning → publication as applicable)
- lineage-preservation predicates equivalent to current `preserves*Lineage` checks

Downstream domains continue to receive other admitted authorities directly (Region, Geometry, etc.) as today; the compact contract does not replace those parallel admissions.

---

## 10. Integrity references

Compact hand-offs must support:

1. **Resolvable source decision ID set** — every downstream decision’s `source*DecisionIdentifier` must resolve into the upstream authoritative product (Assembly `validationIDs` / planning ID / PE ID patterns).
2. **Subset / lineage integrity** where Secondary policies require Primary source IDs ⊆ upstream ID sets.
3. **Non-empty product** and context equality of decision contexts vs product context where currently enforced.
4. **Non-nil required lineage fields** (e.g. planning decisions’ QV source IDs for Publication integrity).

Integrity references prefer **opaque IDs** over copied decision bodies.

---

## 11. Aggregate state requirements

| Boundary | Required aggregates |
|----------|---------------------|
| PE → QV | `evaluationState == .validationReady`; PE confidence strong/moderate |
| QV → Annotation | `validationState == .validationReady`; QV confidence strong/moderate |
| Annotation → Publication | `planningState == .planningReady`; planning confidence strong/moderate |
| Publication → Export | `publicationState == .publicationReady`; non-empty |

Confidence/state are **domain authority aggregates**, not orchestration markers, when used as gates or mapped grounding.

---

## 12. Orchestration markers

Belong to **downstream orchestration**, not upstream semantic evidence:

| Marker | Role today | Compact contract stance |
|--------|------------|-------------------------|
| sequencing | One proposal per upstream unit | **Do not import** as upstream authority |
| priority | One proposal per upstream decision | **Do not import** as upstream authority |
| order | One proposal per upstream unit | **Do not import** as upstream authority |
| mirrored Primary/Secondary ordering/priority | Mirror Strategy | Generated locally after Strategy; not upstream evidence |

**Readiness / confidence Strategy kinds** (+2 in `3N+2`) are aggregate-scoped markers using a lineage anchor. They belong on the compact surface as **aggregate state + explicit anchor**, not as N-scaled imports.

---

## 13. Anchor requirements

`orderedDecisions.first` is used as a **lineage convenience anchor** for aggregate-scoped readiness/confidence proposals and as fallback when ID resolution fails. It is **not** semantic selection of “the most important finding.”

**Compact contract should carry:**

1. **Explicit authoritative lineage anchor ID** (deterministically selected).
2. **Deterministic selection rule** documented as part of the contract (e.g. first in authoritative ordered finding set, or first in declared finding family) — same observable result as today’s `.first` on the full product **only if** the ordered finding set is defined consistently.
3. Optional **anchor set** if multiple families must be stamped (not required by current Annotation evaluate\* paths).

Do **not** leave anchors implicit as “first of entire flat collection including orchestration categories.”

---

## 14. Group requirements

| Question | Finding |
|----------|---------|
| Are groups genuine domain structures? | Yes for **finding families** (classifiable categories). |
| Why often empty? | Assembly products include Strategy/orchestration decisions whose categories do not classify; `allClassifiable` fails → flat storage. |
| Used by downstream? | Strategy sequencing/order **only**. |
| Should compact hand-off depend on groups? | **No requirement.** Prefer explicit finding-presence / ID sets. Groups remain an optional organisational view of the full product, not the compact surface. |

---

## 15. Current full-collection dependency map

```text
PE.orderedDecisions (N)
  └─ QV Strategy: seq/pri/order → 3N+2
       └─ QV Primary/Secondary orchestration mirrors → ~3N each
            └─ QV Assembly ≈ 9N
                 └─ Annotation Strategy: 3N'+2
                      └─ Annotation Primary/Secondary mirrors → ~3N' each
                           └─ Annotation Assembly ≈ 9N'
                                └─ Publication Strategy: 3N''+2
                                     └─ Publication mirrors → ~9N''
```

Parallel non-cascade reads (do not create 3N by themselves):

- ID lookup by source identifier
- `.first` anchor
- category/presence scans (Publication Primary)
- classifiability / ID-set integrity (QV Primary/Secondary)
- Assembly ID-set integrity

---

## 16. Proposed compact hand-off model

```text
upstream Assembly (full authoritative product; retained)
        │
        │ deterministic projection (read-only)
        ▼
LateStageCompactAuthority   ← consumption surface only
        │
        ▼
downstream Strategy / Primary / Secondary / Assembly
```

**Principles:**

1. Compact authority ≠ new domain authority.
2. Prefer **source decision IDs** over copied bodies.
3. Carry aggregates, identity, lineage, anchors, integrity sets, and (where code requires) **finding-presence evidence**.
4. **Exclude** upstream sequencing/priority/order marker sets from the compact surface.
5. Downstream Strategy orchestration, if still required, must be generated from **local policy over the compact surface** (bounded), not by enumerating upstream orchestration markers — that Strategy adaptation is a **later implementation milestone**, not R5-Q.

---

## 17. Contract field catalogue

Conceptual fields derived from code (not a Swift type):

| Field | Purpose | Boundaries |
|-------|---------|------------|
| `sourceDomain` | Domain tag | all |
| `sourcePassIdentity` | Upstream pass | all |
| `artworkIdentity` / `runIdentity` / `sourceIdentity` / `configurationIdentity` | Identity | all |
| `passLineage` | Preserved pass chain | all |
| `confidence` | Aggregate upstream confidence | PE→QV, QV→Ann, Ann→Pub |
| `state` | Aggregate upstream readiness state | all (+ Export) |
| `nonEmpty` | Explicit non-empty flag | all |
| `lineageAnchorDecisionIdentifier` | Explicit anchor | PE→QV, QV→Ann, Ann→Pub |
| `authoritativeDecisionReferences[]` | `{ identifier, optional category, optional presenceFlags }` | as needed |
| `integrityDecisionIdentifierSet` | Resolvable ID set for Assembly checks | all late-stage |
| `findingPresence` | Compact category/presence evidence | Ann→Pub (required); PE→QV (classifiability/integrity) |
| `provenanceDigest` | Deterministic provenance binding | all |

**Excluded from compact surface:**

- Full upstream Strategy/Primary/Secondary products
- Upstream sequencing/priority/order decision sets
- Copied association/placement bodies
- Groups-as-required-structure
- Any field that would make the compact envelope independently authoritative

---

## 18. Decision-reference model

Each reference:

| Attribute | Rule |
|-----------|------|
| `sourceDomain` | Upstream domain enum |
| `sourcePass` | Upstream pass identity |
| `sourceDecisionIdentifier` | Opaque ID |
| Why it exists | Lineage stamp, integrity membership, or finding-presence key |
| Full body needed? | **No** by default; resolve against retained product if ever required |
| Resolution required? | Yes for Assembly integrity and for stamping downstream source IDs |
| Integrity only? | Often yes (Annotation Assembly `validationIDs`) |

No duplicated decision body may become independently authoritative.

---

## 19. Authority preservation rules

1. Upstream Assembly remains the sole authoritative product for its domain.
2. Compact envelope is a **projection**, always derivable deterministically from that product + fixed policy.
3. Downstream may not mutate upstream through the envelope.
4. Every compact reference must resolve into the upstream product of the same run/pass.
5. Confidence mapping remains non-upgrading (existing domain rules).
6. State gates remain fail-closed (existing readiness enums).
7. Parallel admitted authorities (Region, Geometry, etc.) remain separately admitted; compact hand-off does not swallow them.

---

## 20. Immutability rules

The conceptual contract is:

- immutable after construction
- deterministic for the same upstream product + projection policy
- pass-bound and identity-bound
- lineage-preserving
- fail-closed
- read-only for all consumers

---

## 21. Fail-closed rules

Reject (do not silently degrade) when:

| Condition | Response |
|-----------|----------|
| Source product missing / empty when required | reject |
| Source pass missing / mismatch | reject |
| Artwork / run / source / configuration identity mismatch | reject |
| Source decision ID cannot resolve into upstream product | reject |
| Source state insufficient for downstream gate | reject |
| Confidence insufficient for downstream gate | reject |
| Provenance incomplete | reject |
| Lineage incomplete / preserve\* failure | reject |
| Required anchor missing | reject |
| Required finding-presence evidence missing | reject |
| Contract from wrong domain | reject |
| Contract from wrong run / configuration / pass | reject |

---

## 22. Cardinality implications

**Current:**

```text
N upstream decisions → Strategy 3N+2 → Assembly ~9N
```

**Desired conceptual behaviour:**

```text
N authoritative upstream decisions (retained)
  → compact surface of O(1) aggregates + O(K) references
     where K = required finding IDs / presence keys (≪ N when N is orchestration-inflated)
  → downstream Strategy no longer auto-propagates upstream orchestration markers as 3N
  → downstream Assembly growth decoupled from upstream orchestration cardinality
```

Exact K depends on finding-presence needs (especially Annotation → Publication) and integrity ID-set policy. **No numeric guarantee is claimed in R5-Q.**

---

## 23. Performance implications (architecture only)

Removing 3N orchestration import is the architectural lever against the R5-P cascade.

Separate (out of scope here):

- O(n²) DecisionCollection append/sort
- linear ID lookup / repeated `orderedDecisions` rebuilds

Those may still need later work even after a compact hand-off. R5-Q does not schedule them.

---

## 24. Risks

1. **Mistaking compact envelope for new authority** — must remain a projection.
2. **Under-specifying Publication finding-presence** — Publication completeness really does scan categories/presence.
3. **Anchor rule drift** — replacing `.first` without an explicit deterministic rule could change lineage stamps.
4. **Integrity set too small** — Assembly requires all stamped source IDs to resolve; the ID set must cover every ID the downstream will stamp.
5. **Premature Strategy rewrite** — compact surface without a later Strategy adaptation would be unused or break current proposers.
6. **Export creep** — expanding Export admission beyond R4 under the guise of compact authority.

---

## 25. Open questions

1. Should integrity ID sets include **all** upstream decision IDs, or only **finding-family** IDs (excluding upstream orchestration categories)?
2. For PE→QV, is classifiability evidence expressible as a boolean/`findingPresence` without retaining full PE ID enumeration?
3. Should downstream Strategy retain local sequencing/priority/order kinds at all, and if so over what bounded substrate?
4. Is a single generic envelope preferable to four boundary-specific projections with a shared core?
5. How should future Export *projection* (beyond R4 admission) declare structured component references without reintroducing full decision walks at admission time?
6. Should R5 Runtime Composition consume compact envelopes exclusively, while Domain Validation continues to exercise full products?

---

## 26. Production changes required later (not now)

1. Define projection construction from upstream Assembly → compact envelope (still not competing authority).
2. Adapt downstream Strategy policies to consume the compact surface instead of full `orderedDecisions` for sequencing/priority/order.
3. Keep Primary/Secondary/Assembly semantic gates on aggregates, lineage, and finding-presence.
4. Preserve full products for retention, diagnostics, and integrity resolution.
5. Leave R4 Export admission unchanged unless a later Export milestone extends projection needs.

---

## 27. Tests required later (not now)

1. Projection determinism: same Assembly → same compact envelope.
2. Fail-closed matrix for every rejection rule in §21.
3. Integrity: every stamped downstream source ID resolves.
4. Cardinality: Strategy no longer scales as `3N+2` against orchestration-inflated N.
5. Semantic equivalence: dimension/relationship outcomes unchanged vs full-product path for fixtures.
6. R1–R4 regression: progression, CAM ownership, lifecycle separation, Export contract unchanged.
7. R5-P diagnostic re-run as comparison baseline (investigation test remains removable).

---

## 28. Explicit statement — no production code changed

R5-Q produced this design document only. No Swift production types, policies, assemblies, CAM, Export, lifecycle, or domain semantics were modified.

*(Repository may contain prior R5-P diagnostic test artifacts; those are investigation-only and do not implement this contract.)*

---

## 29. Explicit statement — R1–R4 unchanged

| Milestone | Status under R5-Q |
|-----------|-------------------|
| R1 Domain Progression & Lifecycle Ordering | Unchanged |
| R2 CAM Ownership | Unchanged |
| R3 Lifecycle Publication / Export Separation | Unchanged |
| R4 Publication → Export Contract | Unchanged and authoritative for Export admission |

---

## 30. Recommended next milestone

**E3.59 R5-R — Compact Authority Contract Review & Acceptance** (architectural review only), then either:

- **R5-S** — specify Strategy consumption adaptation against the accepted compact surface (still design-first), or  
- **R5 Runtime Composition** — only after the compact hand-off is accepted and the Strategy consumption rule is decided,

whichever the architectural review selects.

**Do not** implement the compact contract, Runtime Composition, collection optimisations, Export, or R6 until that review completes.

---

## Appendix A — Boundary compact surfaces (summary)

### PE → QV

```text
evaluationState, evaluationConfidence, nonEmpty
identity + pass lineage
lineageAnchorDecisionIdentifier
integrityDecisionIdentifierSet (resolvable PE IDs)
findingPresence: hasClassifiablePaintabilityContent
```

### QV → Annotation

```text
validationState, validationConfidence, nonEmpty
identity + pass lineage
lineageAnchorDecisionIdentifier
integrityDecisionIdentifierSet (resolvable QV IDs)
```

### Annotation → Publication

```text
planningState, planningConfidence, nonEmpty
identity + pass lineage
lineageAnchorDecisionIdentifier
integrityDecisionIdentifierSet (resolvable planning IDs)
findingPresence: hasAnnotationEvidence, hasLabelEvidence,
                 hasLabelAssociationPresence, hasLabelPlacementPresence
```

### Publication → Export (R4)

```text
publicationState == publicationReady
nonEmpty
identity + pass lineage (when expectations supplied)
```

Full Publication remains the carrier; R4 does not require compact redesign.

---

## Appendix B — Domain authority vs downstream orchestration

| Kind | Class |
|------|-------|
| Upstream finding categories / presence | Domain authority (when evaluated as evidence) |
| Upstream aggregate state / confidence | Domain authority |
| Upstream identity / pass / provenance / lineage | Domain authority references |
| Upstream sequencing / priority / order decisions | Downstream orchestration markers (do not re-import) |
| Downstream Strategy sequencing / priority / order | Local orchestration (future: over compact surface) |
| Downstream readiness/confidence Strategy kinds | Aggregate-scoped local markers + explicit anchor |
