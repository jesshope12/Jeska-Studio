# Huely Studio Decisions

## Purpose

This document records significant decisions made during development.

Each decision should include:
- Date
- Decision
- Reason
- Alternatives Considered
- Status

---

## Decision Log

### 9 July 2026

**Decision:**
Huely Studio will generate paint-by-number artwork from a single finished coloured illustration.

**Reason:**
This provides the simplest workflow for creating premium collections and removes the need to source or import separate line art.

**Alternatives Considered:**
- Separate line art and colour artwork inputs
- AI-generated line art workflow

**Status:**
Accepted

---

### 9 July 2026

**Decision:**
Huely Studio will use a modular engine pipeline.

**Reason:**
Each processing stage should have a single responsibility, making the generator easier to test, improve and maintain.

**Alternatives Considered:**
- One monolithic generator
- Mixed processing pipeline

**Status:**
Accepted

---

### 9 July 2026

**Decision:**
The generator will optimise for enjoyable colouring rather than mathematically perfect segmentation.

**Reason:**
The goal of Huely is to create relaxing, beautiful paint-by-number pages. Small improvements to the colouring experience are more valuable than perfect computer vision accuracy.

**Alternatives Considered:**
- Pure computer vision optimisation
- Mathematical segmentation only

**Status:**
Accepted

---

### 9 July 2026

**Decision:**
Huely Studio will be developed as a private macOS application.

**Reason:**
The software is an internal content creation tool and is not intended for public distribution.

**Alternatives Considered:**
- iPad Studio
- Web application

**Status:**
Accepted

---

### 9 July 2026

**Decision:**
The project will be developed incrementally using documented specifications before implementation.

**Reason:**
Planning architecture before coding reduces rework and produces a more maintainable application.

**Alternatives Considered:**
- Build features without documentation
- Large AI-generated implementations

**Status:**
Accepted
