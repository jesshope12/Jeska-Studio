//
//  jeska_ge3_cbrt_refs.h
//  Jeska StudioTests
//
//  Test-only independent cube-root references. Not part of the Studio app.
//

#ifndef JESKA_GE3_CBRT_REFS_H
#define JESKA_GE3_CBRT_REFS_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Independent integer reference. Rounds the real cube root by exact
/// midpoint comparison of cubes. Returns 0 on success.
int jeska_ge3_cbrt_integer_ref(double x, double *result);

/// MPFR mpfr_cbrt, precision 53, MPFR_RNDN. Returns 0 on success.
int jeska_ge3_cbrt_mpfr_ref(double x, double *result);

int jeska_ge3_test_fegetround(void);
int jeska_ge3_test_fesetround(int mode);
int jeska_ge3_test_fe_tonearest(void);
int jeska_ge3_test_fe_upward(void);
int jeska_ge3_test_fe_downward(void);
int jeska_ge3_test_fe_towardzero(void);

#ifdef __cplusplus
}
#endif

#endif /* JESKA_GE3_CBRT_REFS_H */
