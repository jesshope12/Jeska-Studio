//
//  jeska_ge3_cbrt_integer_ref.c
//  Jeska StudioTests
//
//  Independent binary64 cube-root reference.
//  The real cube root is rounded by comparing x with the exact cube of
//  the candidate midpoint. Cube residuals are not used as the oracle.
//

#include "jeska_ge3_cbrt_refs.h"

#include <math.h>
#include <stdint.h>

enum { JESKA_GE3_BIGINT_LIMBS = 80 };

typedef struct {
    uint64_t limb[JESKA_GE3_BIGINT_LIMBS];
} bigint;

static void bigint_zero(bigint *value)
{
    for (int i = 0; i < JESKA_GE3_BIGINT_LIMBS; ++i) {
        value->limb[i] = 0;
    }
}

static void bigint_from_u64(bigint *value, uint64_t x)
{
    bigint_zero(value);
    value->limb[0] = x;
}

static int bigint_cmp(const bigint *lhs, const bigint *rhs)
{
    for (int i = JESKA_GE3_BIGINT_LIMBS - 1; i >= 0; --i) {
        if (lhs->limb[i] < rhs->limb[i]) {
            return -1;
        }
        if (lhs->limb[i] > rhs->limb[i]) {
            return 1;
        }
    }
    return 0;
}

static int bigint_high_bits_would_overflow(const bigint *value, unsigned shift)
{
    if (shift == 0) {
        return 0;
    }
    unsigned limb_shift = shift / 64;
    unsigned bit_shift = shift % 64;
    if (limb_shift >= (unsigned)JESKA_GE3_BIGINT_LIMBS) {
        for (int i = 0; i < JESKA_GE3_BIGINT_LIMBS; ++i) {
            if (value->limb[i] != 0) {
                return 1;
            }
        }
        return 0;
    }
    for (int i = JESKA_GE3_BIGINT_LIMBS - (int)limb_shift; i < JESKA_GE3_BIGINT_LIMBS; ++i) {
        if (value->limb[i] != 0) {
            return 1;
        }
    }
    if (bit_shift != 0) {
        int src = JESKA_GE3_BIGINT_LIMBS - 1 - (int)limb_shift;
        if (src >= 0 && (value->limb[src] >> (64 - bit_shift)) != 0) {
            return 1;
        }
    }
    return 0;
}

static int bigint_shl(bigint *value, unsigned shift)
{
    if (shift == 0) {
        return 0;
    }
    if (bigint_high_bits_would_overflow(value, shift)) {
        return 1;
    }
    if (shift >= (unsigned)(64 * JESKA_GE3_BIGINT_LIMBS)) {
        bigint_zero(value);
        return 0;
    }

    unsigned limb_shift = shift / 64;
    unsigned bit_shift = shift % 64;
    uint64_t next[JESKA_GE3_BIGINT_LIMBS];
    for (int i = 0; i < JESKA_GE3_BIGINT_LIMBS; ++i) {
        next[i] = 0;
    }

    for (int i = JESKA_GE3_BIGINT_LIMBS - 1; i >= 0; --i) {
        int src = i - (int)limb_shift;
        if (src < 0) {
            continue;
        }
        next[i] |= value->limb[src] << bit_shift;
        if (bit_shift != 0 && src > 0) {
            next[i] |= value->limb[src - 1] >> (64 - bit_shift);
        }
    }

    for (int i = 0; i < JESKA_GE3_BIGINT_LIMBS; ++i) {
        value->limb[i] = next[i];
    }
    return 0;
}

static void bigint_mul_u64(bigint *value, uint64_t factor)
{
    __uint128_t carry = 0;
    for (int i = 0; i < JESKA_GE3_BIGINT_LIMBS; ++i) {
        __uint128_t product = (__uint128_t)value->limb[i] * factor + carry;
        value->limb[i] = (uint64_t)product;
        carry = product >> 64;
    }
}

static void cube_significand(uint64_t significand, bigint *out)
{
    bigint_from_u64(out, significand);
    bigint_mul_u64(out, significand);
    bigint_mul_u64(out, significand);
}

static void decompose_positive(double x, uint64_t *significand, int *exponent)
{
    union {
        double f;
        uint64_t u;
    } value = {.f = x};
    uint64_t bits = value.u;
    uint64_t fraction = bits & 0x000fffffffffffffULL;
    int biased = (int)((bits >> 52) & 0x7ff);

    if (biased == 0) {
        *significand = fraction;
        *exponent = -1074;
        return;
    }

    *significand = fraction | 0x0010000000000000ULL;
    *exponent = biased - 1075;
}

static double bits_to_double(uint64_t bits)
{
    union {
        uint64_t u;
        double f;
    } value = {.u = bits};
    return value.f;
}

/// Compare c^3 with x for finite c >= 0 and finite x > 0.
static int cmp_cube_with_x(double c, double x)
{
    uint64_t cx, xx;
    int ce, xe;
    bigint cube;
    bigint rhs;

    if (c == 0.0) {
        return -1;
    }

    decompose_positive(c, &cx, &ce);
    decompose_positive(x, &xx, &xe);
    cube_significand(cx, &cube);
    bigint_from_u64(&rhs, xx);

    /* cube = cx^3 * 2^(3*ce); x = xx * 2^xe */
    int cube_exp = 3 * ce;
    if (cube_exp >= xe) {
        if (bigint_shl(&cube, (unsigned)(cube_exp - xe)) != 0) {
            return 1;
        }
        return bigint_cmp(&cube, &rhs);
    }

    if (bigint_shl(&rhs, (unsigned)(xe - cube_exp)) != 0) {
        return -1;
    }
    return bigint_cmp(&cube, &rhs);
}

/// Compare x with midpoint(lo, hi)^3. lo and hi are adjacent binary64 values.
static int cmp_x_with_midpoint_cube(double x, double lo, double hi)
{
    uint64_t lo_sig, hi_sig, x_sig;
    int lo_exp, hi_exp, x_exp;
    uint64_t mid_sig;
    int mid_exp;
    bigint mid_cube, x_scaled;

    decompose_positive(lo, &lo_sig, &lo_exp);
    decompose_positive(hi, &hi_sig, &hi_exp);
    decompose_positive(x, &x_sig, &x_exp);

    if (lo_exp == hi_exp) {
        mid_sig = lo_sig + hi_sig; /* even sum; midpoint has one extra bit */
        mid_exp = lo_exp - 1;
    } else {
        /* Power-of-two boundary: lo = 2^k - ulp, hi = 2^k. */
        mid_sig = (lo_sig << 1) + 1;
        mid_exp = lo_exp - 1;
        (void)hi_sig;
        (void)hi_exp;
    }

    cube_significand(mid_sig, &mid_cube);
    bigint_from_u64(&x_scaled, x_sig);

    int mid_cube_exp = 3 * mid_exp;
    if (x_exp >= mid_cube_exp) {
        if (bigint_shl(&x_scaled, (unsigned)(x_exp - mid_cube_exp)) != 0) {
            return 1;
        }
        return bigint_cmp(&x_scaled, &mid_cube);
    }

    if (bigint_shl(&mid_cube, (unsigned)(mid_cube_exp - x_exp)) != 0) {
        return -1;
    }
    return bigint_cmp(&x_scaled, &mid_cube);
}

int jeska_ge3_cbrt_integer_ref(double x, double *result)
{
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
    if (!isfinite(x) || x < 0.0) {
        return 1;
    }

    /* Binary search the unique floor binary64 value whose cube is <= x. */
    uint64_t low = 0;
    uint64_t high = 0x7fefffffffffffffULL;
    while (low < high) {
        uint64_t mid = low + (high - low + 1) / 2;
        if (cmp_cube_with_x(bits_to_double(mid), x) <= 0) {
            low = mid;
        } else {
            high = mid - 1;
        }
    }

    double candidate = bits_to_double(low);
    if (cmp_cube_with_x(candidate, x) == 0) {
        *result = candidate;
        return 0;
    }

    uint64_t upper_bits = low + 1;
    if (upper_bits > 0x7fefffffffffffffULL) {
        *result = candidate;
        return 0;
    }
    double upper = bits_to_double(upper_bits);
    int midpoint = cmp_x_with_midpoint_cube(x, candidate, upper);
    if (midpoint < 0) {
        *result = candidate;
        return 0;
    }
    if (midpoint > 0) {
        *result = upper;
        return 0;
    }

    /* Exact halfway: ties to even. Binary64 cube root has no known halfway cases. */
    *result = ((low & 1ULL) == 0) ? candidate : upper;
    return 0;
}
