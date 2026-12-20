# CORE-MATH binary64 cube-root provenance

This directory vendors the unmodified CORE-MATH binary64 cube-root
implementation used by the provisional JESKA cube-root authority.

## Pin

| Item | Value |
|---|---|
| Upstream repository | `https://gitlab.inria.fr/core-math/core-math` |
| Upstream path | `src/binary64/cbrt/cbrt.c` |
| Upstream function | `cr_cbrt` |
| Repository commit | `4499578fd912c00ea5ccaeca6b793e2c5ee41bc5` |
| File SHA-256 | `22db8d53cf794d7a9696ae48ad0e50a726d8203b78a2521c9dd7c7e0b62a6f6b` |
| File size | 9680 bytes |
| Licence | MIT |

The vendored `cbrt.c` is byte-identical to that pin. JESKA does not edit
the upstream source.

## Authors and publication

- Source copyright: Alexei Sibidanov, 2021–2022.
- Algorithm and proof: Alexei Sibidanov and Paul Zimmermann,
  *Correctly Rounded Cubic Root Evaluation in Double Precision*,
  22 November 2021,
  `https://core-math.gitlabpages.inria.fr/cbrt64.pdf`.
- Project paper: Alexei Sibidanov, Paul Zimmermann and Stéphane Glondu,
  *The CORE-MATH Project*, IEEE ARITH 2022,
  DOI `10.1109/arith54963.2022.00014`.

## Redistribution

The original copyright notice and MIT permission notice are retained in
`cbrt.c` and in `LICENSE`. Those notices must remain with every copy or
substantial portion of this software.

## JESKA boundary

`cr_cbrt` is an internal C symbol. Production callers use only the
separate JESKA wrapper. Platform `cbrt` and `pow(x, 1/3)` are not
authorities for this kernel.

The cube-root authority remains provisional until the independent
extended numerical audit passes.
