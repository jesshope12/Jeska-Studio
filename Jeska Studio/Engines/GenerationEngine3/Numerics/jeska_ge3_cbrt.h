//
//  jeska_ge3_cbrt.h
//  Jeska Studio
//
//  Generation Engine 3 — provisional binary64 cube-root wrapper.
//  CORE-MATH cr_cbrt remains an internal C symbol.
//

#ifndef JESKA_GE3_CBRT_H
#define JESKA_GE3_CBRT_H

#ifdef __cplusplus
extern "C" {
#endif

enum {
    JESKA_GE3_CBRT_OK = 0,
    JESKA_GE3_CBRT_REJECTED_INPUT = 1,
    JESKA_GE3_CBRT_REJECTED_ROUNDING_MODE = 2,
    JESKA_GE3_CBRT_REJECTED_NONFINITE_RESULT = 3
};

/// Correctly rounded binary64 cube root for finite x > 0 and +0.
/// Returns a JESKA_GE3_CBRT_* status. On success, *result holds the
/// correctly rounded value, including +0 for +0.
int jeska_ge3_cbrt_nonnegative(double x, double *result);

#ifdef __cplusplus
}
#endif

#endif /* JESKA_GE3_CBRT_H */
