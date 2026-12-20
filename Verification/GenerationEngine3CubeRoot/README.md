# Generation Engine 3 cube-root verification

Test-only audit for the provisional CORE-MATH cube-root authority.

MPFR and GMP are required for this audit. They must not be linked into
`Jeska Studio.app`.

## Production decode authority

The extended audit does not implement `decodeTransfer`. It consumes
binary64 values returned by the production Swift function
`GenerationEngine3PhysicalRasterMath.decodeTransfer`.

`dump_production_decode.swift` is a test-only harness. It compiles the
unmodified production math source and writes the decode tables used by
`lms_audit.c` and `channel_decode_audit.c`.

Two production 8-bit representations exist and must not be conflated:

- Import normalisation: `Double(sample) / 255.0`
- Canonical raster storage: Float32, whose binary64 promotion for opaque
  8-bit sRGB is `Double(Float(sample) / 255.0)`

## Build

Build the test-only libraries into `$HOME/.jeska-studio-numerics-deps`,
then compile the production wrapper, unmodified `cbrt.c`, and the
independent references. Link `-lmpfr -lgmp -lm`.

The cube-root authority remains provisional until this audit and the
focused verification tests pass.
