//
//  jeska_ge3_cbrt_mpfr_ref.c
//  Jeska StudioTests
//
//  Test-only MPFR correctly rounded binary64 cube-root reference.
//

#include "jeska_ge3_cbrt_refs.h"

#include <mpfr.h>
#include <stdint.h>

int jeska_ge3_cbrt_mpfr_ref(double x, double *result)
{
    mpfr_t value;
    union {
        double f;
        uint64_t u;
    } input = {.f = x};

    if (result == 0) {
        return 1;
    }
    if ((input.u & 0x7fffffffffffffffULL) == 0) {
        if (input.u != 0) {
            return 1;
        }
        *result = 0.0;
        return 0;
    }
    if (x < 0.0) {
        return 1;
    }

    mpfr_init2(value, 53);
    mpfr_set_d(value, x, MPFR_RNDN);
    mpfr_cbrt(value, value, MPFR_RNDN);
    *result = mpfr_get_d(value, MPFR_RNDN);
    mpfr_clear(value);
    return 0;
}
