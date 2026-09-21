# Jeska Studio — Known Limitations

This document records every **technical limitation** or **quality issue** discovered during development. It is a living log — not a backlog of hypothetical problems.

---

## How to Use This Document

**Only add entries after testing with real artwork.**

Do not log suspected issues, theoretical edge cases, or code review observations here. An entry belongs in this document only when it has been **observed on actual illustration files** used for Jeska.

When adding an entry, include:

- **Observed behaviour** — what happened
- **Artwork context** — file type, approximate dimensions, subject matter if relevant
- **Impact** — how it affects the colouring experience
- **Workaround** — if any exists
- **Date discovered**

---

## Colour Quantisation

*No entries yet. Test with real artwork before logging issues.*

---

## Smart Segmentation

*No entries yet. Test with real artwork before logging issues.*

---

## Colouring Optimiser

*No entries yet. Test with real artwork before logging issues.*

---

## Number Placement

*No entries yet. Test with real artwork before logging issues.*

---

## Generation Engine 3

- **Observed behaviour** — A single measured run of decode, physical palette materialization, Region materialization/validation, Geometry materialization, and assertions completed in 46.341 seconds on real production-scale artwork. A separate test independently re-materialized Region and Geometry twice from the same source and asserted structural equality (in-memory field-for-field comparison of the region and geometry collections — not a checksum, and not a claim of byte-for-byte serialized equality) between the two runs; both runs produced equal results, and the test's reported duration was 93.289 seconds. Isolated Region-only timing was not captured in either run; only these combined totals are measured. A prior estimate of ~89 minutes for real-artwork Region materialization (`GenerationEngine3StudioRegionPerformanceDiagnosisTests.swift`, S1.0E) was an extrapolation from a per-lookup microbenchmark, was never itself a measured runtime, and is superseded by the combined runtime observed above.
- **Artwork context** — Real Studio-imported PNG, 1448×1086 pixels (1,572,528 pixels), the same artwork referenced by the existing S1.0E/S1.0F/S1.0G diagnosis tests.
- **Impact** — None identified. This is not a production performance guarantee, SLA, or newly discovered defect — it is an evidence record establishing a measured baseline where previously only an unmeasured estimate existed, and confirming determinism on the tested case.
- **Workaround** — Not applicable.
- **Date discovered** — 2026-09-21

---

## Related Documents

- [`SPECIFICATION.md`](SPECIFICATION.md) — Product and pipeline specification
- [`ROADMAP.md`](ROADMAP.md) — Development phases
- [`PROJECT_RULES.md`](PROJECT_RULES.md) — Development rules

---

*Log what you see, not what you fear.*
