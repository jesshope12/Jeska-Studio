# Jeska Studio — Maintenance

## Status

This document tracks bugs, technical debt, compiler warnings, and non-feature improvements.

Maintenance tasks should preserve existing behaviour and should not introduce new functionality.

---

# Maintenance 1.1 — Swift 6 Concurrency Cleanup

Status: ⬜ Planned

Objective

Resolve Swift concurrency warnings to ensure compatibility with Swift 6 language mode.

---

# Maintenance 1.2 — Paint-by-Number Preview Orientation

Status: ✅ Complete

Objective

Fix the paint-by-number preview orientation so it matches the Original and Quantised previews.

Requirements

- Preview orientation matches imported artwork.

- Number positions remain correct.

- Export orientation remains correct.

- No engine behaviour changes.

Resolution

Root cause: `PaintByNumberPreviewRenderer.drawNumbers` flipped the CGContext CTM
(`translateBy` + `scaleBy(y: -1)`) before drawing the outline image and calling
`makeImage()`. Bitmap buffer row 0 is already the top of the CGImage (same
convention as `PixelBuffer` and the Original / Quantised previews), so the flip
vertically inverted the Studio preview only.

Fix: draw the base image without a Y-flip; convert top-left `labelX` / `labelY`
into default bottom-left CGContext coordinates when placing Core Text glyphs.
Export JSON and engines are unchanged — exports never rendered this bitmap.

---

# Maintenance 1.3 — Region Inspector Polish

Status: ⬜ Planned

Objective

Review the Region Inspector developer tools.

Consider:

- clearer highlight colours

- optional inspector toggle

- improved selection feedback

- better debug UX

This is a developer-only improvement and should not affect exported puzzles.