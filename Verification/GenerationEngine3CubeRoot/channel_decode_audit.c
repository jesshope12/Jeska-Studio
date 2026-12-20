/*
 * Test-only channel-decode cube-root audit.
 * Inputs are production Swift decodeTransfer results. This program does
 * not implement decodeTransfer. Counts stay separate from the LMS cube.
 */

#include "../../Jeska Studio/Engines/GenerationEngine3/Numerics/jeska_ge3_cbrt.h"
#include "../../Jeska StudioTests/GenerationEngine3/Numerics/jeska_ge3_cbrt_refs.h"

#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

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

int main(int argc, char **argv)
{
    if (argc < 2) {
        fprintf(stderr, "usage: channel_decode_audit <channel encoded_bits decode_bits>\n");
        return 1;
    }

    FILE *fp = fopen(argv[1], "r");
    if (!fp) {
        fprintf(stderr, "FAIL unable to open %s\n", argv[1]);
        return 1;
    }

    unsigned long positive = 0;
    unsigned long zero = 0;
    unsigned long invalid = 0;
    unsigned long mpfr_mismatch = 0;
    unsigned long integer_mismatch = 0;
    unsigned long production_mismatch = 0;

    printf("channel encoded_bits decode_bits production_cbrt_bits mpfr_cbrt_bits integer_cbrt_bits class\n");

    for (int channel = 0; channel < 256; ++channel) {
        int parsed_channel = -1;
        unsigned long long encoded_bits = 0;
        unsigned long long decode_bits = 0;
        if (fscanf(fp, "%d %llx %llx", &parsed_channel, &encoded_bits, &decode_bits) != 3 ||
            parsed_channel != channel) {
            fprintf(stderr, "FAIL channel table row %d\n", channel);
            fclose(fp);
            return 1;
        }

        double linear = double_from_bits((uint64_t)decode_bits);
        double production = 0.0;
        double mpfr = 0.0;
        double integer = 0.0;
        const char *kind = "invalid";

        if (decode_bits == 0) {
            kind = "zero";
            zero += 1;
            if (jeska_ge3_cbrt_mpfr_ref(linear, &mpfr) != 0 ||
                jeska_ge3_cbrt_integer_ref(linear, &integer) != 0 ||
                jeska_ge3_cbrt_nonnegative(linear, &production) != JESKA_GE3_CBRT_OK ||
                bits_of(production) != 0 || bits_of(mpfr) != 0 || bits_of(integer) != 0) {
                fprintf(stderr, "FAIL channel %d +0 decode/cbrt\n", channel);
                fclose(fp);
                return 1;
            }
        } else if (linear > 0.0 && isfinite(linear)) {
            kind = "positive";
            positive += 1;
            if (jeska_ge3_cbrt_mpfr_ref(linear, &mpfr) != 0 ||
                jeska_ge3_cbrt_integer_ref(linear, &integer) != 0) {
                fprintf(stderr, "FAIL channel %d reference error\n", channel);
                fclose(fp);
                return 1;
            }
            if (bits_of(mpfr) != bits_of(integer)) {
                integer_mismatch += 1;
            }
            int status = jeska_ge3_cbrt_nonnegative(linear, &production);
            if (status != JESKA_GE3_CBRT_OK || bits_of(production) != bits_of(mpfr)) {
                production_mismatch += 1;
            }
            if (integer_mismatch != 0 || production_mismatch != 0) {
                fprintf(stderr, "FAIL channel %d mismatch\n", channel);
                fclose(fp);
                return 1;
            }
        } else {
            invalid += 1;
            fprintf(stderr, "FAIL channel %d invalid decode 0x%016llx\n",
                    channel, decode_bits);
            fclose(fp);
            return 1;
        }

        printf("%d %016llx %016llx %016llx %016llx %016llx %s\n",
               channel,
               encoded_bits,
               decode_bits,
               (unsigned long long)bits_of(production),
               (unsigned long long)bits_of(mpfr),
               (unsigned long long)bits_of(integer),
               kind);
    }

    fclose(fp);
    printf("channel_decode_positive=%lu channel_decode_zero=%lu channel_decode_invalid=%lu mpfr_mismatch=%lu integer_mismatch=%lu production_mismatch=%lu\n",
           positive, zero, invalid, mpfr_mismatch, integer_mismatch, production_mismatch);
    return 0;
}
