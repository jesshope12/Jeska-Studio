/*
 * Test-only extended cube-root audit for canonical 8-bit sRGB LMS inputs.
 * Decode values must be supplied by the production Swift decoder.
 * This program does not implement decodeTransfer and does not implement
 * OKLab authority or write golden vectors.
 *
 * Compile with the production wrapper sources and the test-only references.
 *
 * Usage: lms_audit <production-decode-bits.txt> <label>
 */

#include "../../Jeska Studio/Engines/GenerationEngine3/Numerics/jeska_ge3_cbrt.h"
#include "../../Jeska StudioTests/GenerationEngine3/Numerics/jeska_ge3_cbrt_refs.h"

#include <math.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static double rounded_multiply(double lhs, double rhs) { return lhs * rhs; }
static double rounded_add(double lhs, double rhs) { return lhs + rhs; }

static double matrix_row(
    double m0, double m1, double m2,
    double x, double y, double z)
{
    double term0 = rounded_multiply(m0, x);
    double term1 = rounded_multiply(m1, y);
    double term2 = rounded_multiply(m2, z);
    double sum01 = rounded_add(term0, term1);
    return rounded_add(sum01, term2);
}

static void linear_srgb_to_lms(double r, double g, double b, double lms[3])
{
    double x = matrix_row(
        0x1.a649c610130b1p-2, 0x1.6e2a96ccdcb17p-2, 0x1.719fe95deff92p-3,
        r, g, b);
    double y = matrix_row(
        0x1.b37c144093a36p-3, 0x1.6e2a96ccdcb17p-1, 0x1.27b32117f32dbp-4,
        r, g, b);
    double z = matrix_row(
        0x1.3cb7548c0e484p-6, 0x1.e838c9112641fp-4, 0x1.e6ac26776ae5ep-1,
        r, g, b);

    lms[0] = matrix_row(
        0x1.a356e8b3c5a56p-1, 0x1.72978dfc944fcp-2, -0x1.07eefa278e51fp-3,
        x, y, z);
    lms[1] = matrix_row(
        0x1.0e33bc5e266c8p-5, 0x1.dbcb7cce3b4d4p-1, 0x1.2818dbfcd3b01p-5,
        x, y, z);
    lms[2] = matrix_row(
        0x1.8aaae396cf22cp-5, 0x1.0e94ceccc0da3p-2, 0x1.4460618774bf8p-1,
        x, y, z);
}

static uint64_t bits_of(double value)
{
    union { double f; uint64_t u; } bits = {.f = value};
    return bits.u;
}

static double double_from_bits(uint64_t bits)
{
    union { double f; uint64_t u; } value = {.u = bits};
    return value.f;
}

enum {
    KIND_POSITIVE = 0,
    KIND_ZERO = 1,
    KIND_INVALID = 2
};

static int classify(double x)
{
    uint64_t bits = bits_of(x);
    if (bits == 0) {
        return KIND_ZERO;
    }
    if (!(x > 0.0) || !isfinite(x)) {
        return KIND_INVALID;
    }
    return KIND_POSITIVE;
}

static int verify_zero(double x, const char *label)
{
    double production = 1.0;
    double mpfr = 1.0;
    double integer = 1.0;
    if (bits_of(x) != 0) {
        fprintf(stderr, "FAIL %s expected +0 input, got 0x%016llx\n",
                label, (unsigned long long)bits_of(x));
        return 1;
    }
    if (jeska_ge3_cbrt_mpfr_ref(x, &mpfr) != 0 ||
        jeska_ge3_cbrt_integer_ref(x, &integer) != 0) {
        fprintf(stderr, "FAIL %s +0 reference error\n", label);
        return 1;
    }
    int status = jeska_ge3_cbrt_nonnegative(x, &production);
    if (status != JESKA_GE3_CBRT_OK ||
        bits_of(production) != 0 ||
        bits_of(mpfr) != 0 ||
        bits_of(integer) != 0) {
        fprintf(stderr,
                "FAIL %s +0 handling prod=0x%016llx mpfr=0x%016llx int=0x%016llx status=%d\n",
                label,
                (unsigned long long)bits_of(production),
                (unsigned long long)bits_of(mpfr),
                (unsigned long long)bits_of(integer),
                status);
        return 1;
    }
    return 0;
}

static int verify_positive(double x, const char *label)
{
    double production = 0.0;
    double mpfr = 0.0;
    double integer = 0.0;

    if (jeska_ge3_cbrt_mpfr_ref(x, &mpfr) != 0 ||
        jeska_ge3_cbrt_integer_ref(x, &integer) != 0) {
        fprintf(stderr, "FAIL %s reference error x=0x%016llx\n",
                label, (unsigned long long)bits_of(x));
        return 1;
    }
    if (bits_of(mpfr) != bits_of(integer)) {
        fprintf(stderr,
                "FAIL %s references disagree x=0x%016llx mpfr=0x%016llx int=0x%016llx\n",
                label,
                (unsigned long long)bits_of(x),
                (unsigned long long)bits_of(mpfr),
                (unsigned long long)bits_of(integer));
        return 1;
    }

    int status = jeska_ge3_cbrt_nonnegative(x, &production);
    if (status != JESKA_GE3_CBRT_OK || bits_of(production) != bits_of(mpfr)) {
        fprintf(stderr,
                "FAIL %s production mismatch x=0x%016llx prod=0x%016llx ref=0x%016llx status=%d\n",
                label,
                (unsigned long long)bits_of(x),
                (unsigned long long)bits_of(production),
                (unsigned long long)bits_of(mpfr),
                status);
        return 1;
    }
    return 0;
}

enum { AUDIT_THREADS = 8 };

static double g_decoded[256];
static atomic_int g_failed;
static atomic_ulong g_colours;
static atomic_ulong g_positive;
static atomic_ulong g_zero;
static atomic_ulong g_invalid;
static atomic_ulong g_mpfr_compared;
static atomic_ulong g_integer_compared;
static atomic_ulong g_mpfr_mismatch;
static atomic_ulong g_integer_mismatch;
static atomic_ulong g_production_mismatch;

static void *audit_slice(void *arg)
{
    int tid = *(int *)arg;
    unsigned long colours = 0;
    unsigned long positive = 0;
    unsigned long zero = 0;
    unsigned long invalid = 0;
    unsigned long mpfr_compared = 0;
    unsigned long integer_compared = 0;

    for (int r = tid; r < 256; r += AUDIT_THREADS) {
        if (atomic_load(&g_failed) != 0) {
            break;
        }
        for (int g = 0; g < 256; ++g) {
            for (int b = 0; b < 256; ++b) {
                double lms[3];
                linear_srgb_to_lms(g_decoded[r], g_decoded[g], g_decoded[b], lms);
                for (int i = 0; i < 3; ++i) {
                    int kind = classify(lms[i]);
                    if (kind == KIND_ZERO) {
                        if (verify_zero(lms[i], "lms-zero") != 0) {
                            fprintf(stderr, "colour r=%d g=%d b=%d component=%d\n", r, g, b, i);
                            atomic_store(&g_failed, 1);
                            return 0;
                        }
                        zero += 1;
                    } else if (kind == KIND_POSITIVE) {
                        if (verify_positive(lms[i], "lms") != 0) {
                            fprintf(stderr, "colour r=%d g=%d b=%d component=%d\n", r, g, b, i);
                            atomic_store(&g_failed, 1);
                            return 0;
                        }
                        positive += 1;
                        mpfr_compared += 1;
                        integer_compared += 1;
                    } else {
                        fprintf(stderr,
                                "FAIL lms invalid x=0x%016llx colour r=%d g=%d b=%d component=%d\n",
                                (unsigned long long)bits_of(lms[i]), r, g, b, i);
                        atomic_store(&g_failed, 1);
                        return 0;
                    }
                }
                colours += 1;
            }
        }
        fprintf(stderr, "progress r=%d thread=%d\n", r, tid);
    }

    atomic_fetch_add(&g_colours, colours);
    atomic_fetch_add(&g_positive, positive);
    atomic_fetch_add(&g_zero, zero);
    atomic_fetch_add(&g_invalid, invalid);
    atomic_fetch_add(&g_mpfr_compared, mpfr_compared);
    atomic_fetch_add(&g_integer_compared, integer_compared);
    return 0;
}

static int load_decode_table(const char *path)
{
    FILE *fp = fopen(path, "r");
    if (!fp) {
        fprintf(stderr, "FAIL unable to open decode table %s\n", path);
        return 1;
    }
    for (int channel = 0; channel < 256; ++channel) {
        unsigned long long bits = 0;
        if (fscanf(fp, "%llx", &bits) != 1) {
            fprintf(stderr, "FAIL decode table missing channel %d\n", channel);
            fclose(fp);
            return 1;
        }
        g_decoded[channel] = double_from_bits((uint64_t)bits);
        if (!isfinite(g_decoded[channel]) || g_decoded[channel] < 0.0) {
            fprintf(stderr, "FAIL decode table channel %d is not finite nonnegative\n", channel);
            fclose(fp);
            return 1;
        }
    }
    fclose(fp);
    if (bits_of(g_decoded[0]) != 0) {
        fprintf(stderr, "FAIL production decode(0) is not +0\n");
        return 1;
    }
    return 0;
}

int main(int argc, char **argv)
{
    pthread_t threads[AUDIT_THREADS];
    int ids[AUDIT_THREADS];
    const char *label = argc > 2 ? argv[2] : "unlabelled";

    if (argc < 2) {
        fprintf(stderr, "usage: lms_audit <production-decode-bits.txt> [label]\n");
        return 1;
    }
    if (load_decode_table(argv[1]) != 0) {
        return 1;
    }

    /* Explicit black +0 LMS verification before the cube walk. */
    {
        double black[3];
        linear_srgb_to_lms(g_decoded[0], g_decoded[0], g_decoded[0], black);
        for (int i = 0; i < 3; ++i) {
            if (verify_zero(black[i], i == 0 ? "black-L" : (i == 1 ? "black-M" : "black-S")) != 0) {
                return 1;
            }
        }
        printf("label=%s black_lms_zero_verified=3 black_l=0x%016llx black_m=0x%016llx black_s=0x%016llx\n",
               label,
               (unsigned long long)bits_of(black[0]),
               (unsigned long long)bits_of(black[1]),
               (unsigned long long)bits_of(black[2]));
    }

    atomic_store(&g_failed, 0);
    atomic_store(&g_colours, 0);
    atomic_store(&g_positive, 0);
    atomic_store(&g_zero, 0);
    atomic_store(&g_invalid, 0);
    atomic_store(&g_mpfr_compared, 0);
    atomic_store(&g_integer_compared, 0);
    atomic_store(&g_mpfr_mismatch, 0);
    atomic_store(&g_integer_mismatch, 0);
    atomic_store(&g_production_mismatch, 0);

    for (int i = 0; i < AUDIT_THREADS; ++i) {
        ids[i] = i;
        if (pthread_create(&threads[i], 0, audit_slice, &ids[i]) != 0) {
            fprintf(stderr, "FAIL unable to start audit thread %d\n", i);
            return 1;
        }
    }
    for (int i = 0; i < AUDIT_THREADS; ++i) {
        pthread_join(threads[i], 0);
    }

    if (atomic_load(&g_failed) != 0) {
        return 1;
    }

    unsigned long colours = atomic_load(&g_colours);
    unsigned long positive = atomic_load(&g_positive);
    unsigned long zero = atomic_load(&g_zero);
    unsigned long invalid = atomic_load(&g_invalid);
    unsigned long total = positive + zero + invalid;

    printf("label=%s colours=%lu lms_positive=%lu lms_zero=%lu lms_invalid=%lu lms_total=%lu\n",
           label, colours, positive, zero, invalid, total);
    printf("label=%s mpfr_compared_positive=%lu integer_compared_positive=%lu mpfr_mismatch=%lu integer_mismatch=%lu production_mismatch=%lu\n",
           label,
           atomic_load(&g_mpfr_compared),
           atomic_load(&g_integer_compared),
           atomic_load(&g_mpfr_mismatch),
           atomic_load(&g_integer_mismatch),
           atomic_load(&g_production_mismatch));

    if (colours != 16777216UL || total != 50331648UL) {
        fprintf(stderr, "FAIL coverage colours=%lu lms_total=%lu\n", colours, total);
        return 1;
    }
    return 0;
}
