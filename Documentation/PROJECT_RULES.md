# Huely Studio — Project Rules

This document guides every future development task for Huely Studio. Read it before writing code, proposing architecture, or reviewing changes.

---

## What Huely Studio Is

Huely Studio is a **private, internal macOS application**. It is not a public product. It exists to help create **premium paint-by-number artwork** for the **Huely iPad app**.

Every decision — technical, visual, and algorithmic — should serve that goal: producing artwork that is a joy to colour on iPad.

---

## Product Philosophy

### Optimise for enjoyable colouring, not mathematical perfection

The generator should produce results that **feel good to paint**, not results that satisfy abstract metrics. Prefer:

- Clear, readable regions
- A palette that looks harmonious when filled
- Numbers that are easy to find and follow
- Artwork that matches the calm, premium tone of Huely

Avoid over-optimising for pixel-perfect accuracy, theoretical colour science, or algorithmic elegance at the expense of the colouring experience.

### Quality over speed

Ship thoughtful, production-ready work. Performance matters, but not at the cost of correctness, maintainability, or output quality. Prefer a reliable pipeline that produces excellent artwork over a fast one that produces mediocre results.

---

## Technical Standards

### SwiftUI only

All user interface must be built with **SwiftUI**. Do not introduce AppKit views, UIKit bridges, or alternative UI frameworks unless there is no reasonable SwiftUI alternative — and that exception must be explained before implementation.

### Native Apple frameworks preferred

Use Apple's first-party tools wherever they fit:

- **SwiftUI** for interface
- **vImage / Accelerate** for image processing
- **Core Graphics / ImageIO** for image I/O
- **Observation** (`@Observable`) for state management
- **Swift Concurrency** for background work

Third-party dependencies are discouraged. Add one only when Apple provides no suitable native option, and document why.

### Modular architecture

Code is organised by responsibility:

```
App/           — Application entry, scenes, commands
Design/        — Theme, typography, reusable components
Models/        — Domain types and value objects
Engines/       — Generator pipeline steps
Services/      — Shared infrastructure (import, persistence, export)
ViewModels/    — UI state and orchestration
Views/         — SwiftUI views, grouped by feature
```

Keep modules small, focused, and independently understandable. New code should land in the correct folder — not wherever is convenient.

### Production-ready code

All code should be:

- **Readable** — clear naming, minimal cleverness
- **Typed** — explicit input/output types for engines and services
- **Sendable-safe** — respect Swift concurrency and MainActor boundaries
- **Error-aware** — typed errors with user-facing messages where appropriate
- **Preview-friendly** — SwiftUI previews for views where practical

Comments explain *why*, not *what*. Good code should mostly speak for itself.

---

## Pipeline Architecture

Huely Studio transforms a single finished coloured illustration into a paint-by-number page through a **pipeline of independent engines**.

### Primary workflow

```
Import Artwork
  → Colour Quantisation
  → Smart Segmentation
  → Simplification (analysis only)
  → Difficulty Profile
  → Colouring Optimiser
  → Number Placement
  → Palette Assignment
  → Export
  → Preview
```

### Engine rules

Each engine has **one responsibility**. Engines do not share logic with siblings. They communicate through **typed input and output models**.

| Engine | Responsibility |
|--------|----------------|
| **1 — Colour Quantisation** | Reduce the illustration to a fixed palette |
| **2 — Smart Segmentation** | Segment the quantised image into paintable regions |
| **3 — Colouring Optimiser** | Refine regions for enjoyable colouring |
| **4 — Number Placement** | Position readable labels within regions |
| **5 — Palette Assignment** | Assign consecutive paint numbers to the final palette |
| **6 — Export** | Validate and package the paint-by-number result |

Cross-cutting systems (Simplification, Difficulty, diagnostics) support this pipeline and are not numbered engines.

Every engine conforms to the shared `GeneratorEngine` protocol:

```swift
protocol GeneratorEngine: Sendable {
    associatedtype Input: Sendable
    associatedtype Output: Sendable
    func process(_ input: Input) throws -> Output
}
```

### Pipeline principles

- **Independent** — Each engine can be developed, tested, and replaced without rewriting others.
- **Composable** — Output from one engine is input to the next.
- **Background-safe** — Heavy processing runs off the main thread; UI updates on `@MainActor`.
- **Cancellable** — Long-running tasks support cancellation (e.g. slider debounce, window close).

### Manual editing

Manual tools exist **only to refine automatically generated results**. The generator is the heart of Huely Studio. Never design workflows that require manual work as the primary path.

### Difficulty levels

Relax, Classic, and Masterpiece are difficulty variants applied to the **same artwork** through `DifficultyEngine`. They adjust engine parameters (e.g. region size thresholds, merge aggressiveness, placement weights) — not separate workflows.

---

## Development Process

### Never rewrite large parts of the application

Improve incrementally. Do not refactor entire modules, replace the architecture, or rebuild features from scratch unless explicitly agreed. Small, safe diffs are always preferred.

### Build one feature at a time

Each task should deliver **one coherent capability**:

- One engine
- One UI surface
- One persistence layer
- One export format

Do not combine unrelated work in a single change. Finish, verify, and explain before moving on.

### Explain architectural decisions

When introducing a new pattern, engine, model, or dependency:

1. State **what** is being added
2. Explain **why** this approach was chosen
3. Describe **how** it connects to the existing pipeline
4. Note **what** it enables next

Architecture is a conversation, not a surprise.

### Do not begin coding without approval

For significant new phases or features, present the plan first. Wait for approval before implementation — unless the task is an explicit continuation of an approved phase.

---

## Platform & Scope

| Rule | Detail |
|------|--------|
| **Platform** | macOS only |
| **Distribution** | Private / internal — no App Store considerations |
| **Sandbox** | App Sandbox enabled; request entitlements only when needed |
| **Target** | macOS 26.5+ (as configured in the Xcode project) |

Do not re-introduce iOS, iPadOS, or visionOS targets.

---

## Design Guidelines

Huely Studio should feel **calm, premium, and Apple-native**:

- Generous spacing and clear hierarchy
- System fonts (SF Pro) and semantic colours from `Theme.swift`
- Native controls and materials
- Progressive disclosure — show complexity only when needed
- Elegant empty states with SF Symbols

Functional UI is acceptable during engine development. Polish the interface after the pipeline produces correct output.

---

## What Not to Build (Unless Explicitly Requested)

- Collections and library (Phase 3)
- Export pipeline (Phase 4)
- Third-party packages
- Automated tests for trivial behaviour
- Documentation files beyond what is requested
- Features that bypass the engine pipeline

---

## Checklist Before Every Change

- [ ] Does this serve the Huely iPad colouring experience?
- [ ] Does it follow the pipeline / engine architecture?
- [ ] Is only one feature or engine being added or changed?
- [ ] Are native Apple frameworks used where possible?
- [ ] Is the diff small and safe — no large rewrites?
- [ ] Does the project build successfully?
- [ ] Have architectural decisions been explained?

---

*Huely Studio — generator-first, engine-driven, built for beautiful colouring.*
