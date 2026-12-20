//
//  jeska_ge3_cbrt.c
//  Jeska Studio
//
//  Generation Engine 3 — provisional binary64 cube-root wrapper.
//  Domain checks stay outside the unmodified CORE-MATH implementation.
//

#include "jeska_ge3_cbrt.h"

#include <fenv.h>
#include <math.h>
#include <stdint.h>

extern double cr_cbrt(double);

int jeska_ge3_cbrt_nonnegative(double x, double *result)
{
    union {
        double f;
        uint64_t u;
    } input, output;

    if (result == 0) {
        return JESKA_GE3_CBRT_REJECTED_INPUT;
    }

    if (fegetround() != FE_TONEAREST) {
        return JESKA_GE3_CBRT_REJECTED_ROUNDING_MODE;
    }

    input.f = x;

    /* Reject NaN, infinities, negatives and negative zero by bit pattern. */
    if ((input.u & 0x7fffffffffffffffULL) == 0) {
        if (input.u != 0) {
            return JESKA_GE3_CBRT_REJECTED_INPUT;
        }
        *result = 0.0;
        return JESKA_GE3_CBRT_OK;
    }

    if (!isfinite(x) || (input.u >> 63) != 0) {
        return JESKA_GE3_CBRT_REJECTED_INPUT;
    }

    output.f = cr_cbrt(x);
    if (!isfinite(output.f) || (output.u >> 63) != 0 ||
        (output.u & 0x7fffffffffffffffULL) == 0) {
        return JESKA_GE3_CBRT_REJECTED_NONFINITE_RESULT;
    }

    *result = output.f;
    return JESKA_GE3_CBRT_OK;
}
